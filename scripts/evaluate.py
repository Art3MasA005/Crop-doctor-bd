#!/usr/bin/env python3
"""Evaluate the trained model on the held-out lab and field test sets.

    python scripts/evaluate.py --config configs/config.yaml
    python scripts/evaluate.py --no-gradcam
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from src.config import Config                                # noqa: E402
from src.utils.logging import get_logger, setup_logging      # noqa: E402
from src.utils.runtime import configure_gpu, set_seed        # noqa: E402

log = get_logger("evaluate")


def load_class_names(cfg: Config, manifest: pd.DataFrame) -> list[str]:
    labels_path = Path(cfg.paths.processed_dir) / "labels.json"
    if labels_path.exists():
        payload = json.loads(labels_path.read_text(encoding="utf-8"))
        return [c["name"] for c in sorted(payload["classes"],
                                          key=lambda c: c["index"])]
    ordered = (manifest[["class_index", "class_name"]]
               .drop_duplicates().sort_values("class_index"))
    return ordered["class_name"].tolist()


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--config", default="configs/config.yaml")
    parser.add_argument("--experiment", default=None)
    parser.add_argument("--model", default=None,
                        help="Path to a .keras model (defaults to run_dir/model.keras)")
    parser.add_argument("--no-gradcam", action="store_true")
    args = parser.parse_args()

    cfg = Config.load(args.config)
    if args.experiment:
        cfg.project.experiment_name = args.experiment

    setup_logging(log_file=cfg.run_dir / "run.log")
    set_seed(cfg.project.seed)
    configure_gpu(cfg.hardware)

    from tensorflow import keras  # noqa: PLC0415

    model_path = Path(args.model) if args.model else cfg.run_dir / "model.keras"
    if not model_path.exists():
        log.error("Model not found: %s. Train first.", model_path)
        return 1

    manifest = pd.read_csv(cfg.paths.manifest)
    class_names = load_class_names(cfg, manifest)

    log.info("Loading %s", model_path)
    model = keras.models.load_model(model_path)

    from src.evaluation.evaluate import evaluate  # noqa: PLC0415
    evaluate(cfg, model, manifest, class_names)

    if not args.no_gradcam:
        from src.evaluation.gradcam import generate_samples  # noqa: PLC0415
        try:
            generate_samples(cfg, model, manifest, class_names,
                             n=cfg.evaluation.gradcam_samples)
        except Exception as exc:  # noqa: BLE001
            # Grad-CAM is diagnostic, not load-bearing. A failure here should
            # never invalidate a completed evaluation run.
            log.warning("Grad-CAM generation failed: %s", exc)

    log.info("Done. Next: python scripts/export_tflite.py --config %s",
             args.config)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
