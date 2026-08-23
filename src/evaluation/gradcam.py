"""Grad-CAM heatmaps.

Two reasons this is not optional here:

1. **Trust.** A farmer shown "Late Blight, 94%" has no reason to believe it. A
   heatmap over the actual lesion is a claim they can check with their own eyes.

2. **Debugging.** If the heatmap lights up the background rather than the leaf,
   the model has learned the dataset's background, not the disease. That is the
   classic PlantVillage failure and it is invisible in the accuracy number.

Implementation note
-------------------
The backbone is a nested submodel inside the classifier, which makes the naive
recipe fail. Calling a feature extractor and the classifier separately builds
two disconnected graphs, and ``tape.gradient`` then returns ``None`` because no
recorded path links the feature map to the score.

The fix: one model emitting *both* the target feature map and the backbone
output from a single forward pass, with the classification head replayed inside
the tape. Every tensor then lives in one recorded graph.
"""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
from typing import List, Optional, Tuple

import numpy as np
import pandas as pd
import tensorflow as tf
from tensorflow import keras

from src.config import Config
from src.models.factory import find_last_conv_layer, get_backbone
from src.utils.logging import get_logger

log = get_logger(__name__)


# --------------------------------------------------------------------------- #
@dataclass
class GradCAMModel:
    """A backbone emitting (feature_map, backbone_output), plus the head."""

    feature_model: keras.Model
    head_layers: List[keras.layers.Layer]
    layer_name: str

    def __call__(self, batch: tf.Tensor):
        features, backbone_out = self.feature_model(batch, training=False)
        x = backbone_out
        for layer in self.head_layers:
            x = layer(x, training=False)
        return features, x


def build_gradcam_model(model: keras.Model,
                        layer_name: Optional[str] = None) -> GradCAMModel:
    backbone = get_backbone(model)
    layer_name = layer_name or find_last_conv_layer(model)
    log.info("Grad-CAM target layer: %s", layer_name)

    # One model, one forward pass, two outputs -- this is what keeps the
    # gradient path intact.
    feature_model = keras.Model(
        inputs=backbone.inputs,
        outputs=[backbone.get_layer(layer_name).output, backbone.output],
        name="gradcam_features",
    )

    head_layers = [
        layer for layer in model.layers
        if not isinstance(layer, (keras.Model, keras.layers.InputLayer))
    ]

    return GradCAMModel(feature_model, head_layers, layer_name)


# --------------------------------------------------------------------------- #
def compute_heatmap(gradcam: GradCAMModel, image: np.ndarray,
                    class_index: Optional[int] = None
                    ) -> Tuple[np.ndarray, int, float]:
    """Grad-CAM for a single image. Input: HxWx3 float32 in [0, 255]."""
    batch = tf.convert_to_tensor(image[np.newaxis, ...], dtype=tf.float32)

    with tf.GradientTape() as tape:
        tape.watch(batch)
        features, predictions = gradcam(batch)
        tape.watch(features)
        if class_index is None:
            class_index = int(tf.argmax(predictions[0]))
        score = predictions[:, class_index]

    grads = tape.gradient(score, features)
    if grads is None:
        raise RuntimeError(
            f"Gradient is None for layer {gradcam.layer_name!r}. The feature "
            f"map is not on the recorded path to the score."
        )

    # Channel importance = spatially averaged gradient.
    weights = tf.reduce_mean(grads, axis=(0, 1, 2))
    heatmap = tf.reduce_sum(features[0] * weights, axis=-1)

    heatmap = tf.nn.relu(heatmap)
    heatmap = tf.math.divide_no_nan(heatmap, tf.reduce_max(heatmap))

    return (heatmap.numpy(),
            int(class_index),
            float(predictions[0, class_index].numpy()))


def overlay(image: np.ndarray, heatmap: np.ndarray,
            alpha: float = 0.45) -> np.ndarray:
    """Blend a heatmap over the original image. Returns uint8 HxWx3."""
    import matplotlib

    h, w = image.shape[:2]
    hm = tf.image.resize(heatmap[..., np.newaxis], [h, w]).numpy()[..., 0]
    coloured = matplotlib.colormaps["jet"](hm)[..., :3] * 255.0

    blended = image * (1 - alpha) + coloured * alpha
    return np.clip(blended, 0, 255).astype(np.uint8)


# --------------------------------------------------------------------------- #
def generate_samples(cfg: Config, model: keras.Model, manifest: pd.DataFrame,
                     class_names: List[str], n: int = 24,
                     split: str = "test_field") -> Path:
    """Write a contact sheet of Grad-CAM overlays.

    Half correct predictions, half incorrect. The incorrect half is the useful
    one -- it shows *why* the model failed, which is what belongs in the
    README's limitations section.
    """
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    out_dir = cfg.run_dir / "evaluation" / "gradcam"
    out_dir.mkdir(parents=True, exist_ok=True)

    gradcam = build_gradcam_model(model)
    size = cfg.data.image_size

    subset = manifest[manifest["split"] == split]
    if subset.empty:
        log.warning("Split %s empty -- no Grad-CAM samples generated", split)
        return out_dir

    subset = subset.sample(min(len(subset), max(n * 4, 16)),
                           random_state=cfg.project.seed)

    correct, wrong = [], []
    half = max(1, n // 2)

    for row in subset.itertuples():
        raw = tf.io.read_file(row.path)
        img = tf.io.decode_image(raw, channels=3, expand_animations=False)
        img = tf.image.resize(img, [size, size], antialias=True).numpy()

        heatmap, pred_idx, confidence = compute_heatmap(gradcam, img)
        record = (img, heatmap, int(row.class_index), pred_idx, confidence)

        (correct if pred_idx == row.class_index else wrong).append(record)
        if len(correct) >= half and len(wrong) >= half:
            break

    selected = correct[:half] + wrong[:half]
    if not selected:
        log.warning("No Grad-CAM samples produced")
        return out_dir

    cols = min(4, len(selected))
    rows = int(np.ceil(len(selected) / cols))
    fig, axes = plt.subplots(rows, cols, figsize=(cols * 3.2, rows * 3.4),
                             squeeze=False)
    flat = axes.ravel()

    for ax, (img, heatmap, true_idx, pred_idx, conf) in zip(flat, selected):
        ax.imshow(overlay(img, heatmap))
        ok = true_idx == pred_idx
        ax.set_title(
            f"{'OK ' if ok else 'MISS '}{class_names[pred_idx]}\n"
            f"true: {class_names[true_idx]}  ({conf:.2f})",
            fontsize=7, color="green" if ok else "red")
        ax.axis("off")

    for ax in flat[len(selected):]:
        ax.axis("off")

    fig.tight_layout()
    path = out_dir / f"gradcam_{split}.png"
    fig.savefig(path, dpi=140)
    plt.close(fig)

    log.info("Grad-CAM contact sheet: %s (%d correct, %d incorrect)",
             path, len(correct[:half]), len(wrong[:half]))
    log.info("Check the MISS panels -- if the heat is on background rather "
             "than the leaf, the model is reading the wrong signal.")
    return out_dir
