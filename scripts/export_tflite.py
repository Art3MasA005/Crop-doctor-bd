#!/usr/bin/env python3
"""Export TFLite variants and benchmark them.

    python scripts/export_tflite.py --config configs/config.yaml
    python scripts/export_tflite.py --limit 300      # faster benchmark pass
    python scripts/export_tflite.py --bundle app/assets
"""

from __future__ import annotations

import argparse
import shutil
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from src.config import Config                                # noqa: E402
from src.utils.logging import get_logger, setup_logging      # noqa: E402
from src.utils.runtime import set_seed                       # noqa: E402

log = get_logger("export_tflite")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--config", default="configs/config.yaml")
    parser.add_argument("--experiment", default=None)
    parser.add_argument("--limit", type=int, default=None,
                        help="Cap images used for the accuracy benchmark")
    parser.add_argument("--skip-benchmark", action="store_true")
    parser.add_argument("--bundle", default=None,
                        help="Copy the INT8 model + labels into this directory "
                             "(e.g. app/assets/models)")
    args = parser.parse_args()

    cfg = Config.load(args.config)
    if args.experiment:
        cfg.project.experiment_name = args.experiment

    setup_logging(log_file=cfg.run_dir / "run.log")
    set_seed(cfg.project.seed)

    manifest = pd.read_csv(cfg.paths.manifest)
    saved_model_dir = cfg.run_dir / "saved_model"

    from src.export.quantize import (ensure_float32_saved_model,  # noqa: PLC0415
                                     export_all, verify_tflite)

    # A GPU-trained SavedModel carries the mixed_float16 policy and cannot be
    # converted; rebuild it in float32 first. No-op when already float32.
    saved_model_dir = ensure_float32_saved_model(
        cfg, int(manifest["class_index"].nunique()), saved_model_dir,
        cfg.run_dir / "model.keras")

    variants = export_all(cfg, manifest, saved_model_dir)

    for name, path in variants.items():
        info = verify_tflite(path, cfg.data.image_size)
        log.info("%-8s verified: input %s %s -> output %s (sums to %.3f)",
                 name, info["input_shape"], info["input_dtype"],
                 info["output_dtype"], info["output_sums_to"])

    cam_path = _export_gradcam(cfg, manifest)

    if not args.skip_benchmark:
        from src.export.benchmark import run_benchmark  # noqa: PLC0415
        df = run_benchmark(cfg, manifest, variants,
                           split="test_field", limit=args.limit)
        print()
        print(df.to_string(index=False))
        print()

    if args.bundle:
        _bundle_for_app(cfg, variants, Path(args.bundle), cam_path)

    return 0


def _export_gradcam(cfg: Config, manifest: pd.DataFrame) -> Path | None:
    """The Grad-CAM model the app's overlay runs. Needs the Keras checkpoint."""
    model_path = cfg.run_dir / "model.keras"
    if not cfg.export.gradcam or not model_path.exists():
        return None

    from src.export.cam import export_gradcam, verify_cam_tflite  # noqa: PLC0415
    from src.export.quantize import load_float32_model  # noqa: PLC0415

    num_classes = int(manifest["class_index"].nunique())
    model = load_float32_model(cfg, num_classes, model_path)
    path = export_gradcam(cfg, model, manifest)
    info = verify_cam_tflite(path, num_classes)
    log.info("gradcam  verified: input %s -> cam %s (probs sum to %.3f)",
             info["input_dtype"], info["cam_shape"], info["probs_sum"])
    return path


def _bundle_for_app(cfg: Config, variants: dict, target: Path,
                    cam_path: Path | None = None) -> None:
    """Copy exactly what the Flutter app needs into its assets directory."""
    target.mkdir(parents=True, exist_ok=True)

    preferred = variants.get("int8") or variants.get("float16") \
        or next(iter(variants.values()), None)
    if preferred is None:
        log.warning("Nothing to bundle")
        return

    shutil.copy2(preferred, target / "model.tflite")
    if cam_path is not None:
        shutil.copy2(cam_path, target / "model_cam.tflite")

    labels = Path(cfg.paths.processed_dir) / "labels.json"
    if labels.exists():
        shutil.copy2(labels, target / "labels.json")

    metadata = cfg.run_dir / "export" / "model_metadata.json"
    if metadata.exists():
        shutil.copy2(metadata, target / "model_metadata.json")

    from src.export.report import write_model_report  # noqa: PLC0415
    variant = next(name for name, path in variants.items() if path == preferred)
    written = write_model_report(
        cfg.run_dir / "evaluation" / "report.json", target / "model_report.json",
        experiment=cfg.project.experiment_name, variant=variant,
        image_size=cfg.data.image_size)
    if written is None:
        log.warning("No evaluation report: the app will show every reliability "
                    "figure as 'Not measured yet'. Run `make evaluate` first.")

    log.info("Bundled %s -> %s", preferred.name, target / "model.tflite")
    log.info("Add to pubspec.yaml:")
    log.info("  assets:")
    log.info("    - %s/", target.as_posix())


if __name__ == "__main__":
    raise SystemExit(main())
