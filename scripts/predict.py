#!/usr/bin/env python3
"""Run a single image through an exported TFLite model.

Use this to sanity-check the exported model against the Flutter app's output
before blaming the Dart code.

    python scripts/predict.py path/to/leaf.jpg
    python scripts/predict.py leaf.jpg --variant float32 --topk 5
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import numpy as np
import tensorflow as tf

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from src.config import Config                                # noqa: E402
from src.export.benchmark import TFLiteRunner                # noqa: E402
from src.utils.logging import get_logger, setup_logging      # noqa: E402

log = get_logger("predict")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("image")
    parser.add_argument("--config", default="configs/config.yaml")
    parser.add_argument("--experiment", default=None)
    parser.add_argument("--variant", default="int8",
                        choices=["float32", "float16", "int8"])
    parser.add_argument("--topk", type=int, default=3)
    args = parser.parse_args()

    setup_logging()
    cfg = Config.load(args.config)
    if args.experiment:
        cfg.project.experiment_name = args.experiment

    model_path = cfg.run_dir / "export" / f"model_{args.variant}.tflite"
    if not model_path.exists():
        log.error("Model not found: %s. Run export_tflite.py first.", model_path)
        return 1

    labels_path = Path(cfg.paths.processed_dir) / "labels.json"
    payload = json.loads(labels_path.read_text(encoding="utf-8"))
    classes = sorted(payload["classes"], key=lambda c: c["index"])

    runner = TFLiteRunner(model_path)

    raw = tf.io.read_file(args.image)
    img = tf.io.decode_image(raw, channels=3, expand_animations=False)
    img = tf.image.resize(img, [runner.image_size, runner.image_size],
                          antialias=True)
    # uint8 first, as in training: the model never saw fractional pixels.
    img = tf.cast(img, tf.uint8).numpy().astype(np.float32)

    probs = runner.predict(img)
    order = np.argsort(probs)[::-1][:args.topk]

    print()
    print(f"  {Path(args.image).name}   [{args.variant}]")
    print("  " + "-" * 52)
    for rank, idx in enumerate(order, start=1):
        entry = classes[int(idx)]
        bar = "#" * int(probs[idx] * 30)
        print(f"  {rank}. {entry['name']:<34} {probs[idx]:6.2%}  {bar}")
        print(f"     {entry['bn_name']}")

    top_confidence = float(probs[order[0]])
    if top_confidence < cfg.evaluation.confidence_threshold:
        print()
        print(f"  Below threshold ({cfg.evaluation.confidence_threshold:.2f}) "
              f"-- the app would say 'uncertain' here.")
    print()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
