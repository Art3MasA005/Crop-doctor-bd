"""Benchmark every exported variant on size, latency and field accuracy.

The output of this module is the single most valuable table in the README:

    | variant | size    | latency | field acc |
    |---------|---------|---------|-----------|
    | float32 | 9.8 MB  | 41.2 ms | 0.9184    |
    | float16 | 5.1 MB  | 39.7 ms | 0.9181    |
    | int8    | 2.7 MB  | 14.3 ms | 0.9106    |

A recruiter who reads nothing else understands from that table that you shipped
a model rather than trained one.

Caveat stated plainly: latency here is measured on your desktop CPU, not on a
phone. Desktop numbers show the *relative* speedup between variants correctly,
but absolute on-device latency must be measured on-device. The Flutter app
logs it, and those numbers replace these before publishing.
"""

from __future__ import annotations

import json
import time
from pathlib import Path
from typing import Dict, List, Optional

import numpy as np
import pandas as pd
import tensorflow as tf

from src.config import Config
from src.utils.logging import get_logger, section

log = get_logger(__name__)


# --------------------------------------------------------------------------- #
class TFLiteRunner:
    """Thin wrapper handling the float/uint8 input and output plumbing."""

    def __init__(self, model_path: Path, num_threads: int = 4):
        self.path = Path(model_path)
        self.interpreter = tf.lite.Interpreter(
            model_path=str(model_path), num_threads=num_threads)
        self.interpreter.allocate_tensors()

        self.input_detail = self.interpreter.get_input_details()[0]
        self.output_detail = self.interpreter.get_output_details()[0]
        self.image_size = int(self.input_detail["shape"][1])

    # ------------------------------------------------------------------ #
    def _prepare(self, image: np.ndarray) -> np.ndarray:
        """image: HxWx3 float32 in [0,255] -> correctly typed batch."""
        batch = image[np.newaxis, ...]
        if self.input_detail["dtype"] == np.uint8:
            scale, zero_point = self.input_detail["quantization"]
            if scale == 0:
                return np.clip(np.round(batch), 0, 255).astype(np.uint8)
            # Round, never truncate. The INT8 input scale is 1.0000005, so a
            # pixel of 200 divides to 199.9999; astype() alone floors that to
            # 199 and every image arrives one level darker than in training.
            return np.clip(np.round(batch / scale + zero_point),
                           0, 255).astype(np.uint8)
        return batch.astype(np.float32)

    def _dequantize(self, raw: np.ndarray) -> np.ndarray:
        if self.output_detail["dtype"] == np.uint8:
            scale, zero_point = self.output_detail["quantization"]
            return (raw.astype(np.float32) - zero_point) * scale
        return raw.astype(np.float32)

    # ------------------------------------------------------------------ #
    def predict(self, image: np.ndarray) -> np.ndarray:
        self.interpreter.set_tensor(self.input_detail["index"],
                                    self._prepare(image))
        self.interpreter.invoke()
        raw = self.interpreter.get_tensor(self.output_detail["index"])
        return self._dequantize(raw)[0]

    # ------------------------------------------------------------------ #
    def measure_latency(self, warmup: int = 10, runs: int = 100) -> Dict[str, float]:
        shape = self.input_detail["shape"]
        if self.input_detail["dtype"] == np.uint8:
            sample = np.random.randint(0, 256, shape, dtype=np.uint8)
        else:
            sample = np.random.uniform(0, 255, shape).astype(np.float32)

        for _ in range(warmup):
            self.interpreter.set_tensor(self.input_detail["index"], sample)
            self.interpreter.invoke()

        timings: List[float] = []
        for _ in range(runs):
            start = time.perf_counter()
            self.interpreter.set_tensor(self.input_detail["index"], sample)
            self.interpreter.invoke()
            timings.append((time.perf_counter() - start) * 1000.0)

        arr = np.array(timings)
        return {
            "latency_mean_ms": float(arr.mean()),
            "latency_p50_ms": float(np.percentile(arr, 50)),
            "latency_p95_ms": float(np.percentile(arr, 95)),
            "latency_std_ms": float(arr.std()),
        }

    @property
    def size_mb(self) -> float:
        return self.path.stat().st_size / 1e6


# --------------------------------------------------------------------------- #
def _load_images(manifest: pd.DataFrame, split: str, image_size: int,
                 limit: Optional[int] = None, seed: int = 42):
    subset = manifest[manifest["split"] == split]
    if limit and len(subset) > limit:
        subset = subset.sample(limit, random_state=seed)

    for row in subset.itertuples():
        raw = tf.io.read_file(row.path)
        img = tf.io.decode_image(raw, channels=3, expand_animations=False)
        img = tf.image.resize(img, [image_size, image_size], antialias=True)
        # Same uint8 pixels as the training pipeline's _decode, so every
        # variant is scored on exactly the input the Keras evaluation saw.
        img = tf.cast(img, tf.uint8)
        yield img.numpy().astype(np.float32), int(row.class_index)


def evaluate_tflite(runner: TFLiteRunner, manifest: pd.DataFrame,
                    split: str, limit: Optional[int] = None,
                    threshold: float = 0.6) -> Dict[str, float]:
    y_true: List[int] = []
    y_pred: List[int] = []
    confidences: List[float] = []

    for image, label in _load_images(manifest, split, runner.image_size, limit):
        probs = runner.predict(image)
        y_true.append(label)
        y_pred.append(int(probs.argmax()))
        confidences.append(float(probs.max()))

    if not y_true:
        return {}

    y_true_a = np.array(y_true)
    y_pred_a = np.array(y_pred)
    conf_a = np.array(confidences)
    keep = conf_a >= threshold

    from sklearn.metrics import f1_score

    return {
        "accuracy": float((y_true_a == y_pred_a).mean()),
        "macro_f1": float(f1_score(y_true_a, y_pred_a, average="macro",
                                   zero_division=0)),
        "coverage": float(keep.mean()),
        "selective_accuracy": float((y_true_a[keep] == y_pred_a[keep]).mean())
        if keep.sum() else float("nan"),
        "n": int(len(y_true_a)),
    }


# --------------------------------------------------------------------------- #
def run_benchmark(cfg: Config, manifest: pd.DataFrame,
                  variants: Dict[str, Path],
                  split: str = "test_field",
                  limit: Optional[int] = None) -> pd.DataFrame:
    section(log, "benchmarking exported models")

    rows: List[dict] = []
    for name, path in variants.items():
        if not Path(path).exists():
            log.warning("%s not found -- skipped", path)
            continue

        log.info("Benchmarking %s...", name)
        runner = TFLiteRunner(path)

        row = {"variant": name, "size_mb": round(runner.size_mb, 2)}
        row.update(runner.measure_latency())
        row.update(evaluate_tflite(runner, manifest, split, limit,
                                   cfg.evaluation.confidence_threshold))
        rows.append(row)

        log.info("  %s: %.2f MB | %.1f ms (p95 %.1f) | %s accuracy %.4f",
                 name, row["size_mb"], row["latency_mean_ms"],
                 row["latency_p95_ms"], split, row.get("accuracy", float("nan")))

    df = pd.DataFrame(rows)

    out_dir = cfg.run_dir / "export"
    out_dir.mkdir(parents=True, exist_ok=True)
    df.to_csv(out_dir / "benchmark.csv", index=False)
    (out_dir / "benchmark.json").write_text(
        json.dumps(rows, indent=2), encoding="utf-8")

    _write_markdown_table(df, out_dir / "benchmark.md", split)
    return df


def _write_markdown_table(df: pd.DataFrame, path: Path, split: str) -> None:
    """Emit a README-ready markdown table."""
    if df.empty:
        return

    lines = [
        f"### Quantization comparison (`{split}`)",
        "",
        "| Variant | Size | Latency (mean) | Latency (p95) | Accuracy | Macro-F1 |",
        "|---------|------|----------------|---------------|----------|----------|",
    ]
    for row in df.itertuples():
        lines.append(
            f"| {row.variant} "
            f"| {row.size_mb:.2f} MB "
            f"| {row.latency_mean_ms:.1f} ms "
            f"| {row.latency_p95_ms:.1f} ms "
            f"| {getattr(row, 'accuracy', float('nan')):.4f} "
            f"| {getattr(row, 'macro_f1', float('nan')):.4f} |"
        )

    if len(df) > 1 and "float32" in df["variant"].values:
        base = df[df["variant"] == "float32"].iloc[0]
        lines += ["", "Relative to float32:", ""]
        for row in df.itertuples():
            if row.variant == "float32":
                continue
            lines.append(
                f"- **{row.variant}**: "
                f"{base.size_mb / row.size_mb:.1f}x smaller, "
                f"{base.latency_mean_ms / row.latency_mean_ms:.1f}x faster, "
                f"{(getattr(row, 'accuracy', 0) - base.accuracy) * 100:+.2f} pp accuracy"
            )

    lines += [
        "",
        "> Latency measured on desktop CPU (4 threads). Relative speedups are "
        "representative; absolute on-device numbers are logged by the Flutter app.",
        "",
    ]
    path.write_text("\n".join(lines), encoding="utf-8")
    log.info("README table: %s", path)
