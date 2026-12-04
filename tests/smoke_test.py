#!/usr/bin/env python3
"""End-to-end smoke test on synthetic data.

Generates a tiny fake dataset in the expected directory layout, then runs
prepare -> train -> evaluate -> export -> benchmark. Catches wiring bugs in
minutes without needing the real 2.5GB download.

    python tests/smoke_test.py

Accuracy is meaningless here (the images are noise with a coloured tint); the
only thing being verified is that every stage runs and produces its artefacts.
"""

from __future__ import annotations

import shutil
import sys
from pathlib import Path

import numpy as np
from PIL import Image

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO))

SANDBOX = REPO / ".smoke"

# Folder names deliberately copied from the real datasets, including the ugly
# PlantVillage underscores -- this exercises the matcher for real.
LAYOUT = {
    "plantvillage": [
        "Potato___Early_blight", "Potato___Late_blight", "Potato___healthy",
        "Tomato___Early_blight", "Tomato___Late_blight", "Tomato___healthy",
        "Corn_(maize)___Common_rust_", "Corn_(maize)___healthy",
    ],
    "plantdoc/train": [
        "Potato leaf early blight", "Tomato leaf late blight", "Corn rust leaf",
    ],
    "riceleafbd": [
        "Bacterial Leaf Blight", "Brown Spot", "Tungro", "Healthy Rice Leaf",
    ],
    "negatives": ["negatives"],
    "other_plants": ["Apple___Apple_scab", "Strawberry___healthy"],
}

IMAGES_PER_CLASS = 40


def build_fake_dataset(root: Path) -> None:
    rng = np.random.default_rng(0)
    root.mkdir(parents=True, exist_ok=True)

    for source, folders in LAYOUT.items():
        for i, folder in enumerate(folders):
            directory = root / source / folder
            directory.mkdir(parents=True, exist_ok=True)
            # Give each class a distinct colour tint so the model can actually
            # learn something and accuracy metrics are not degenerate.
            tint = np.array([(i * 37) % 256, (i * 71) % 256, (i * 113) % 256])
            for n in range(IMAGES_PER_CLASS):
                noise = rng.integers(0, 90, (96, 96, 3), dtype=np.uint8)
                img = np.clip(noise + tint, 0, 255).astype(np.uint8)
                Image.fromarray(img).save(directory / f"img_{n:03d}.jpg",
                                          quality=92)

    total = sum(len(f) for f in LAYOUT.values()) * IMAGES_PER_CLASS
    print(f"  built {total} synthetic images under {root}")


def build_config(sandbox: Path) -> Path:
    import yaml

    cfg = yaml.safe_load((REPO / "configs" / "config.yaml").read_text())

    cfg["project"]["experiment_name"] = "smoke"
    cfg["project"]["runs_dir"] = str(sandbox / "runs")
    cfg["paths"]["raw_dir"] = str(sandbox / "raw")
    cfg["paths"]["processed_dir"] = str(sandbox / "processed")
    cfg["paths"]["manifest"] = str(sandbox / "processed" / "manifest.csv")

    cfg["hardware"]["mixed_precision"] = False      # CPU-only in CI
    cfg["hardware"]["cache_to_disk"] = False

    cfg["data"]["image_size"] = 96
    cfg["data"]["batch_size"] = 8
    cfg["data"]["val_batch_size"] = 16
    cfg["data"]["min_images_per_class"] = 5
    cfg["data"]["max_lab_images_per_class"] = 100
    cfg["data"]["dedupe"]["threshold"] = 0          # skip the O(k^2) pass

    # No network in CI -- skip the ImageNet weight download.
    cfg["model"]["weights"] = "none"

    cfg["training"]["stage1"]["epochs"] = 1
    cfg["training"]["stage2"]["epochs"] = 1
    cfg["training"]["stage2"]["unfreeze_layers"] = 10

    cfg["export"]["representative_samples"] = 20
    cfg["evaluation"]["gradcam_samples"] = 4

    path = sandbox / "config.yaml"
    path.write_text(yaml.safe_dump(cfg, sort_keys=False, allow_unicode=True))
    return path


def main() -> int:
    if SANDBOX.exists():
        shutil.rmtree(SANDBOX)
    SANDBOX.mkdir(parents=True)

    from src.config import Config, Taxonomy
    from src.utils.logging import setup_logging

    setup_logging()

    print("\n[1/6] building synthetic dataset")
    build_fake_dataset(SANDBOX / "raw")
    config_path = build_config(SANDBOX)

    cfg = Config.load(config_path)
    taxonomy = Taxonomy.load(REPO / "configs" / "taxonomy.yaml")

    print("\n[2/6] prepare_data")
    from src.data.prepare import prepare
    manifest = prepare(cfg, taxonomy, force=True)
    assert len(manifest) > 0
    for split in ("train", "val", "test_lab", "test_field"):
        n = int((manifest["split"] == split).sum())
        print(f"       {split:<12} {n}")
        assert n > 0, f"{split} empty"

    print("\n[3/6] train")
    from src.training.train import train
    model, summary = train(cfg, taxonomy, manifest)
    assert (cfg.run_dir / "model.keras").exists()
    assert (cfg.run_dir / "saved_model").exists()
    print(f"       best val accuracy: {summary['best_val_accuracy']:.4f}")

    print("\n[4/6] evaluate")
    class_names = (manifest[["class_index", "class_name"]]
                   .drop_duplicates().sort_values("class_index")
                   ["class_name"].tolist())
    from src.evaluation.evaluate import evaluate
    report = evaluate(cfg, model, manifest, class_names)
    assert "test_field" in report
    print(f"       field accuracy: "
          f"{report['test_field']['metrics']['accuracy']:.4f}")

    print("\n[5/6] grad-cam")
    from src.evaluation.gradcam import generate_samples
    generate_samples(cfg, model, manifest, class_names, n=4)

    print("\n[6/6] export + benchmark")
    from src.export.benchmark import run_benchmark
    from src.export.quantize import export_all, verify_tflite

    variants = export_all(cfg, manifest, cfg.run_dir / "saved_model")
    assert "int8" in variants, "INT8 export missing"

    for name, path in variants.items():
        info = verify_tflite(path, cfg.data.image_size)
        print(f"       {name:<8} {info['input_dtype']:>7} -> "
              f"{info['output_dtype']:<7} sums to {info['output_sums_to']:.3f}")

    from src.export.cam import export_gradcam, verify_cam_tflite
    cam_info = verify_cam_tflite(export_gradcam(cfg, model, manifest),
                                 len(class_names))
    print(f"       gradcam  cam {cam_info['cam_shape']} "
          f"probs sum to {cam_info['probs_sum']:.3f}")

    df = run_benchmark(cfg, manifest, variants, split="test_field", limit=40)
    print()
    print(df[["variant", "size_mb", "latency_mean_ms", "accuracy"]]
          .to_string(index=False))

    print("\n" + "=" * 60)
    print("SMOKE TEST PASSED -- every stage produced its artefacts.")
    print("=" * 60)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
