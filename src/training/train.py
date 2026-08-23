"""Two-stage transfer learning.

Stage 1 -- backbone frozen, head trained at 1e-3.
    The randomly initialised head produces large gradients. Letting those reach
    pretrained weights wrecks the features before the head has learned anything.

Stage 2 -- top N layers unfrozen at 1e-5, BN frozen, cosine decay.
    A 100x smaller learning rate. This is where most of the field accuracy is
    won, because ImageNet features alone do not separate early blight from
    septoria leaf spot.
"""

from __future__ import annotations

import json
from pathlib import Path
from types import SimpleNamespace
from typing import Dict, Optional, Tuple

import pandas as pd
import tensorflow as tf
from tensorflow import keras

from src.config import Config, Taxonomy
from src.data.pipeline import (build_dataset, compute_class_weights,
                               dataset_length, steps_per_epoch)
from src.models.factory import build_model, unfreeze_top
from src.training.callbacks import FieldGapMonitor, build_callbacks
from src.utils.logging import get_logger, section

log = get_logger(__name__)


# --------------------------------------------------------------------------- #
def _compile(model: keras.Model, lr: float, cfg: Config,
             steps: Optional[int] = None, epochs: Optional[int] = None,
             cosine: bool = False) -> None:
    if cosine and steps and epochs:
        schedule = keras.optimizers.schedules.CosineDecay(
            initial_learning_rate=lr, decay_steps=steps * epochs, alpha=0.02)
        optimizer = keras.optimizers.Adam(learning_rate=schedule)
    else:
        optimizer = keras.optimizers.Adam(learning_rate=lr)

    model.compile(
        optimizer=optimizer,
        loss=keras.losses.CategoricalCrossentropy(
            label_smoothing=cfg.model.label_smoothing),
        metrics=[
            keras.metrics.CategoricalAccuracy(name="accuracy"),
            keras.metrics.TopKCategoricalAccuracy(k=3, name="top3"),
        ],
    )


def _build_split_val_sets(manifest: pd.DataFrame, cfg: Config,
                          num_classes: int, cache_dir: Path
                          ) -> Tuple[Optional[tf.data.Dataset],
                                     Optional[tf.data.Dataset]]:
    """Lab-only and field-only views of the validation split."""
    val = manifest[manifest["split"] == "val"]
    out = []
    for background in ("lab", "field"):
        subset = val[val["background"] == background]
        if len(subset) < 32:
            out.append(None)
            continue
        tagged = subset.copy()
        tagged["split"] = f"val_{background}"
        combined = pd.concat([manifest, tagged], ignore_index=True)
        out.append(build_dataset(combined, f"val_{background}", cfg,
                                 num_classes, training=False,
                                 cache_dir=cache_dir))
    return out[0], out[1]


# --------------------------------------------------------------------------- #
def _resume_from_checkpoint(run_dir: Path) -> Tuple[Optional[keras.Model], str]:
    """Pick up from the best surviving checkpoint after an interrupted run.

    This box loses mains power mid-run (Kernel-Power 41, no bugcheck), which
    cost three complete runs before this existed. ModelCheckpoint already
    writes on every improved epoch, so the weights survive -- there was just no
    way to continue from them. Stage 2 is the long stage, so a stage-2
    checkpoint skips straight there; a stage-1 one skips only stage 1.
    """
    ckpt_dir = run_dir / "checkpoints"
    for name, stage in (("stage2_best.keras", "stage2"),
                        ("stage1_best.keras", "stage1")):
        path = ckpt_dir / name
        if path.exists():
            log.warning("Resuming from %s (%.1f MB) -- skipping ahead to "
                        "stage 2. Epochs already spent are not replayed, so "
                        "this run is NOT directly comparable to an "
                        "uninterrupted one; note it in the model card.",
                        path, path.stat().st_size / 1e6)
            return keras.models.load_model(path), stage
    log.info("No checkpoint to resume from -- starting fresh.")
    return None, ""


def train(cfg: Config, taxonomy: Taxonomy,
          manifest: pd.DataFrame, resume: bool = False) -> Tuple[keras.Model, Dict]:
    run_dir = cfg.run_dir
    run_dir.mkdir(parents=True, exist_ok=True)
    cache_dir = Path(cfg.paths.cache_dir)

    num_classes = int(manifest["class_index"].nunique())
    log.info("Training on %d classes", num_classes)

    # ------------------------------------------------------------ datasets --
    section(log, "building input pipelines")
    class_weights = None
    if cfg.training.use_class_weights:
        class_weights = compute_class_weights(manifest, num_classes)

    train_ds = build_dataset(manifest, "train", cfg, num_classes,
                             training=True, cache_dir=cache_dir,
                             class_weights=class_weights,
                             field_weight=cfg.training.field_weight)
    val_ds = build_dataset(manifest, "val", cfg, num_classes,
                           training=False, cache_dir=cache_dir)
    val_lab_ds, val_field_ds = _build_split_val_sets(
        manifest, cfg, num_classes, cache_dir)

    log.info("train: %d | val: %d | test_lab: %d | test_field: %d",
             dataset_length(manifest, "train"),
             dataset_length(manifest, "val"),
             dataset_length(manifest, "test_lab"),
             dataset_length(manifest, "test_field"))

    if class_weights:
        heaviest = sorted(class_weights.items(), key=lambda kv: -kv[1])[:3]
        log.info("Class weights enabled; heaviest: %s", heaviest)
        # Delivered as per-sample weights inside the dataset, not via Keras'
        # class_weight, because they also encode the lab/field domain balance
        # which class_weight cannot express. Passing both is not allowed.
        log.info("Field images upweighted %.1fx (train split is %.0f%% lab)",
                 cfg.training.field_weight,
                 100 * (manifest[manifest["split"] == "train"]["background"]
                        == "lab").mean())

    # --------------------------------------------------------------- model --
    section(log, "building model")
    model, resumed_from = (_resume_from_checkpoint(run_dir) if resume
                           else (None, ""))
    if model is None:
        model = build_model(cfg.model, num_classes, cfg.data.image_size)

    gap_monitor = FieldGapMonitor(val_lab_ds, val_field_ds, every=3)

    # ------------------------------------------------------------- stage 1 --
    if resumed_from:
        section(log, f"stage 1 -- SKIPPED (resumed from {resumed_from})")
        history1 = SimpleNamespace(history={})
    else:
        section(log, "stage 1 -- frozen backbone, head only")
        _compile(model, cfg.training.stage1.lr, cfg)
        history1 = model.fit(
            train_ds,
            validation_data=val_ds,
            epochs=cfg.training.stage1.epochs,
            # weights ride in the dataset -- see build_dataset
            callbacks=build_callbacks(
                run_dir, "stage1",
                patience=max(4, cfg.training.early_stopping_patience // 2),
                reduce_lr_patience=cfg.training.reduce_lr_patience,
                extra=[gap_monitor]),
            verbose=1,
        )

    # ------------------------------------------------------------- stage 2 --
    section(log, "stage 2 -- fine-tuning top layers")
    model = unfreeze_top(model, cfg.training.stage2.unfreeze_layers,
                         cfg.training.stage2.unfreeze_batchnorm)

    steps = steps_per_epoch(manifest, "train", cfg.data.batch_size)
    _compile(model, cfg.training.stage2.lr, cfg,
             steps=steps, epochs=cfg.training.stage2.epochs,
             cosine=cfg.training.cosine_decay)

    history2 = model.fit(
        train_ds,
        validation_data=val_ds,
        epochs=cfg.training.stage2.epochs,
        # weights ride in the dataset -- see build_dataset
        callbacks=build_callbacks(
            run_dir, "stage2",
            patience=cfg.training.early_stopping_patience,
            reduce_lr_patience=cfg.training.reduce_lr_patience,
            # ReduceLROnPlateau fights CosineDecay -- only one may drive the LR.
            use_reduce_lr=not cfg.training.cosine_decay,
            extra=[gap_monitor]),
        verbose=1,
    )

    # ---------------------------------------------------------------- save --
    section(log, "saving artefacts")
    model_path = run_dir / "model.keras"
    model.save(model_path)
    log.info("Saved: %s", model_path)

    saved_model_dir = run_dir / "saved_model"
    model.export(str(saved_model_dir))
    log.info("Exported SavedModel: %s", saved_model_dir)

    cfg.save(run_dir / "config_used.yaml")

    summary = {
        "config_fingerprint": cfg.fingerprint(),
        "num_classes": num_classes,
        "backbone": cfg.model.backbone,
        "stage1_epochs_run": len(history1.history.get("loss", [])),
        "resumed_from_checkpoint": resumed_from or None,
        "stage2_epochs_run": len(history2.history.get("loss", [])),
        "best_val_accuracy": max(
            history2.history.get("val_accuracy", [0])
            + history1.history.get("val_accuracy", [0])),
        "field_gap_history": gap_monitor.history,
        "split_sizes": {
            s: dataset_length(manifest, s)
            for s in ("train", "val", "test_lab", "test_field")
        },
    }
    (run_dir / "train_summary.json").write_text(
        json.dumps(summary, indent=2), encoding="utf-8")

    log.info("Best validation accuracy: %.4f", summary["best_val_accuracy"])
    log.info("Note: this is validation, not the field test set. "
             "Run `make evaluate` for the number that matters.")

    return model, summary
