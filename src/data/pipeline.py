"""tf.data input pipelines built from the manifest.

Performance notes for a Ryzen 7 5700X + RTX 3060 12GB
-----------------------------------------------------
* Decode and resize happen once, then the result is cached to disk as uint8.
  16k images at 224x224x3 is ~2.4GB -- fits on the SSD easily and means epoch 2
  onward never touches a JPEG decoder again.
* Augmentation is applied *after* the cache, so every epoch still sees fresh
  randomness.
* Photometric ops run on CPU (8 cores, plenty), geometric ops run batched on
  GPU. This keeps the 3060 fed without the CPU becoming the bottleneck.
"""

from __future__ import annotations

from pathlib import Path
from typing import Optional, Tuple

import numpy as np
import pandas as pd
import tensorflow as tf

from src.config import Config
from src.data.augment import build_geometric_augmenter, photometric_augment
from src.utils.logging import get_logger
from src.utils.runtime import autotune

log = get_logger(__name__)


# --------------------------------------------------------------------------- #
def _decode(path: tf.Tensor, label: tf.Tensor, image_size: int):
    """Read and resize one image to fixed size, as float32 in [0, 255]."""
    raw = tf.io.read_file(path)
    # expand_animations=False keeps the static shape known for GIF-like files.
    image = tf.io.decode_image(raw, channels=3, expand_animations=False)
    image = tf.image.resize(image, [image_size, image_size], antialias=True)
    image = tf.cast(image, tf.uint8)
    return image, label


def _to_float(image: tf.Tensor, label: tf.Tensor):
    return tf.cast(image, tf.float32), label


# --------------------------------------------------------------------------- #
def _row_weights(subset: pd.DataFrame, class_weights: Optional[dict],
                 field_weight: float) -> np.ndarray:
    """Per-sample loss weights combining class balance and *domain* balance.

    Class weighting alone cannot fix this dataset. It equalises across classes,
    but says nothing about lab-vs-field *within* a class -- and the train split
    holds 6,362 lab tomato images against 407 field ones (15.6:1; potato and
    corn are ~14:1). The loss is therefore dominated by clean-background lab
    photos, so the model optimises for the one domain the app never sees. That
    shows up directly in test_field: rice, whose training data is 100% field,
    scores 0.909, while tomato/potato/corn sit at 0.28-0.45.

    ``field_weight`` upweights field rows on top of the inverse-frequency class
    weights. Weights are renormalised to mean 1.0 so that changing it does not
    silently rescale the effective learning rate.
    """
    w = np.ones(len(subset), dtype=np.float32)
    if class_weights:
        w = subset["class_index"].map(class_weights).to_numpy(dtype=np.float32)
    if field_weight != 1.0:
        is_field = (subset["background"].to_numpy() == "field")
        w = np.where(is_field, w * field_weight, w).astype(np.float32)
    mean = float(w.mean())
    return (w / mean).astype(np.float32) if mean > 0 else w


def build_dataset(manifest: pd.DataFrame,
                  split: str,
                  cfg: Config,
                  num_classes: int,
                  training: bool = False,
                  cache_dir: Optional[Path] = None,
                  shuffle_buffer: Optional[int] = None,
                  class_weights: Optional[dict] = None,
                  field_weight: float = 1.0) -> tf.data.Dataset:
    """Build a tf.data pipeline for one split.

    When ``class_weights`` is given the dataset yields ``(image, label,
    sample_weight)`` triples and the caller must NOT also pass ``class_weight``
    to ``model.fit`` -- Keras accepts only one of the two.
    """
    subset = manifest[manifest["split"] == split]
    if subset.empty:
        raise ValueError(f"Split '{split}' is empty. Check your manifest.")

    paths = subset["path"].to_numpy()
    labels = subset["class_index"].to_numpy().astype(np.int32)
    weighted = training and class_weights is not None
    # Computed from `subset` itself so weights can never drift out of alignment
    # with the rows they belong to.
    weights = _row_weights(subset, class_weights if weighted else None,
                           field_weight if weighted else 1.0)

    ap = autotune(cfg.hardware.num_parallel_calls)
    image_size = cfg.data.image_size

    # The weight rides alongside (image, label) through every stage so it can
    # never be re-associated with the wrong row by a shuffle.
    if shuffle_buffer is None:
        shuffle_buffer = cfg.data.shuffle_buffer

    ds = tf.data.Dataset.from_tensor_slices((paths, labels, weights))

    # Shuffle file order before decode so the disk cache is written in a
    # random order too -- otherwise class blocks stay contiguous forever.
    if training:
        ds = ds.shuffle(len(paths), seed=cfg.project.seed,
                        reshuffle_each_iteration=False)

    ds = ds.map(lambda p, y, w: _decode(p, y, image_size) + (w,),
                num_parallel_calls=ap)

    if cfg.hardware.cache_to_disk and cache_dir is not None:
        cache_dir.mkdir(parents=True, exist_ok=True)
        ds = ds.cache(str(cache_dir / f"{split}.cache"))
    else:
        ds = ds.cache()

    if training:
        ds = ds.shuffle(min(shuffle_buffer, len(paths)), seed=cfg.project.seed,
                        reshuffle_each_iteration=True)

    ds = ds.map(lambda x, y, w: _to_float(x, y) + (w,), num_parallel_calls=ap)

    if training:
        aug_cfg = cfg.augmentation
        ds = ds.map(lambda x, y, w: (photometric_augment(x, aug_cfg), y, w),
                    num_parallel_calls=ap)

    batch_size = cfg.data.batch_size if training else cfg.data.val_batch_size
    ds = ds.batch(batch_size, drop_remainder=training)

    if training:
        geometric = build_geometric_augmenter(cfg.augmentation)
        ds = ds.map(lambda x, y, w: (geometric(x, training=True), y, w),
                    num_parallel_calls=ap)

    ds = ds.map(lambda x, y, w: (x, tf.one_hot(y, num_classes), w),
                num_parallel_calls=ap)

    if not weighted:
        ds = ds.map(lambda x, y, w: (x, y), num_parallel_calls=ap)

    return ds.prefetch(ap)


# --------------------------------------------------------------------------- #
def compute_class_weights(manifest: pd.DataFrame, num_classes: int) -> dict:
    """Inverse-frequency weights over the training split.

    Capping reduces imbalance but does not remove it -- field-only classes stay
    small by nature. Without weights those classes are effectively ignored by
    the loss.
    """
    train = manifest[manifest["split"] == "train"]
    counts = train["class_index"].value_counts().sort_index()
    total = counts.sum()

    weights = {}
    for idx in range(num_classes):
        n = int(counts.get(idx, 0))
        weights[idx] = 0.0 if n == 0 else float(total / (num_classes * n))

    return weights


def dataset_length(manifest: pd.DataFrame, split: str) -> int:
    return int((manifest["split"] == split).sum())


def steps_per_epoch(manifest: pd.DataFrame, split: str, batch_size: int) -> int:
    return max(1, dataset_length(manifest, split) // batch_size)


# --------------------------------------------------------------------------- #
def representative_dataset_gen(manifest: pd.DataFrame, cfg: Config,
                               n_samples: int = 300):
    """Calibration generator for INT8 quantization.

    Critically, this samples from the TRAIN split with real field images
    included and **no augmentation**. Calibrating on augmented or lab-only data
    gives the quantizer the wrong activation ranges, which is the usual cause
    of the "INT8 dropped 15% accuracy" problem people report.
    """
    train = manifest[manifest["split"] == "train"]
    field = train[train["background"] == "field"]
    lab = train[train["background"] == "lab"]

    # Bias toward field images -- they carry the wider dynamic range.
    n_field = min(len(field), int(n_samples * 0.5))
    n_lab = min(len(lab), n_samples - n_field)

    sample = pd.concat([
        field.sample(n_field, random_state=cfg.project.seed) if n_field else field.head(0),
        lab.sample(n_lab, random_state=cfg.project.seed) if n_lab else lab.head(0),
    ])

    log.info("INT8 calibration set: %d images (%d field, %d lab)",
             len(sample), n_field, n_lab)

    size = cfg.data.image_size

    def generator():
        for path in sample["path"]:
            raw = tf.io.read_file(path)
            image = tf.io.decode_image(raw, channels=3, expand_animations=False)
            image = tf.image.resize(image, [size, size], antialias=True)
            image = tf.cast(image, tf.float32)
            yield [tf.expand_dims(image, 0)]

    return generator
