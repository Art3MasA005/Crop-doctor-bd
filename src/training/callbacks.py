"""Training callbacks.

The non-obvious one here is ``FieldGapMonitor``. Validation accuracy on a
mixed lab+field val set can climb steadily while real-world performance stays
flat, because lab images dominate the count. Logging the two separately every
few epochs makes that failure visible while there is still time to react.
"""

from __future__ import annotations

import csv
import json
import time
from pathlib import Path
from typing import Dict, List, Optional

import numpy as np
import tensorflow as tf
from tensorflow import keras

from src.utils.logging import get_logger

log = get_logger(__name__)


class EpochTimer(keras.callbacks.Callback):
    """Logs epoch wall-time and a running ETA."""

    def __init__(self) -> None:
        super().__init__()
        self.times: List[float] = []
        self._start = 0.0

    def on_epoch_begin(self, epoch, logs=None):
        self._start = time.time()

    def on_epoch_end(self, epoch, logs=None):
        elapsed = time.time() - self._start
        self.times.append(elapsed)
        mean = float(np.mean(self.times[-5:]))
        total = self.params.get("epochs", 0)
        remaining = max(0, total - epoch - 1) * mean
        log.info("epoch %d: %.1fs (eta %.1f min)",
                 epoch + 1, elapsed, remaining / 60.0)


class FieldGapMonitor(keras.callbacks.Callback):
    """Evaluate lab and field validation subsets separately.

    Runs every ``every`` epochs because a full extra evaluation pass is not
    free. The gap it reports is the single most informative number during
    training for this project.
    """

    def __init__(self, lab_ds: Optional[tf.data.Dataset],
                 field_ds: Optional[tf.data.Dataset],
                 every: int = 3) -> None:
        super().__init__()
        self.lab_ds = lab_ds
        self.field_ds = field_ds
        self.every = every
        self.history: List[Dict[str, float]] = []

    def on_epoch_end(self, epoch, logs=None):
        if (epoch + 1) % self.every != 0:
            return

        record: Dict[str, float] = {"epoch": epoch + 1}

        if self.lab_ds is not None:
            lab = self.model.evaluate(self.lab_ds, verbose=0, return_dict=True)
            record["lab_acc"] = float(lab.get("accuracy", np.nan))
        if self.field_ds is not None:
            field = self.model.evaluate(self.field_ds, verbose=0, return_dict=True)
            record["field_acc"] = float(field.get("accuracy", np.nan))

        if "lab_acc" in record and "field_acc" in record:
            record["gap"] = record["lab_acc"] - record["field_acc"]
            log.info("  >> lab %.4f | field %.4f | gap %.4f",
                     record["lab_acc"], record["field_acc"], record["gap"])
            if record["gap"] > 0.25:
                log.warning("  >> Large lab/field gap. Consider stronger "
                            "photometric augmentation or more field data.")

        self.history.append(record)
        if logs is not None:
            logs.update({k: v for k, v in record.items() if k != "epoch"})


class JsonHistory(keras.callbacks.Callback):
    """Append-only JSONL history -- survives a crashed run."""

    def __init__(self, path: Path, stage: str) -> None:
        super().__init__()
        self.path = Path(path)
        self.stage = stage
        self.path.parent.mkdir(parents=True, exist_ok=True)

    def on_epoch_end(self, epoch, logs=None):
        record = {"stage": self.stage, "epoch": epoch + 1}
        record.update({k: float(v) for k, v in (logs or {}).items()})
        with self.path.open("a", encoding="utf-8") as fh:
            fh.write(json.dumps(record) + "\n")


def build_callbacks(run_dir: Path, stage: str,
                    monitor: str = "val_accuracy",
                    patience: int = 8,
                    reduce_lr_patience: int = 4,
                    use_reduce_lr: bool = True,
                    extra: Optional[List[keras.callbacks.Callback]] = None
                    ) -> List[keras.callbacks.Callback]:
    run_dir = Path(run_dir)
    ckpt_dir = run_dir / "checkpoints"
    ckpt_dir.mkdir(parents=True, exist_ok=True)

    callbacks: List[keras.callbacks.Callback] = [
        keras.callbacks.ModelCheckpoint(
            filepath=str(ckpt_dir / f"{stage}_best.keras"),
            monitor=monitor, mode="max",
            save_best_only=True, save_weights_only=False, verbose=0),
        keras.callbacks.EarlyStopping(
            monitor=monitor, mode="max", patience=patience,
            restore_best_weights=True, verbose=1),
        keras.callbacks.CSVLogger(str(run_dir / f"history_{stage}.csv"),
                                  append=True),
        keras.callbacks.TerminateOnNaN(),
        JsonHistory(run_dir / "history.jsonl", stage),
        EpochTimer(),
    ]

    if use_reduce_lr:
        callbacks.append(keras.callbacks.ReduceLROnPlateau(
            monitor=monitor, mode="max", factor=0.3,
            patience=reduce_lr_patience, min_lr=1e-7, verbose=1))

    if extra:
        callbacks.extend(extra)

    return callbacks
