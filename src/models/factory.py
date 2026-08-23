"""Model construction.

Design decisions worth defending in an interview
------------------------------------------------
* **MobileNetV3-Small by default.** ~2.5M params, ~60 MFLOPs. On a mid-range
  Android phone it runs in roughly 30-50 ms after INT8 quantization. Larger
  backbones score a point or two higher offline and then feel broken on the
  device the app actually targets.

* **``include_preprocessing=True``.** The Rescaling/Normalization happens inside
  the graph, so the model accepts raw 0-255 pixels. That removes an entire class
  of bug where the Flutter side normalises differently from training, and it
  makes the uint8 TFLite input path work with no extra code.

* **Explicit float32 output layer.** Under ``mixed_float16`` the softmax must be
  forced back to float32 or the loss becomes numerically unstable, and TFLite
  conversion produces a model whose probabilities do not sum to 1.
"""

from __future__ import annotations

from typing import Callable, Dict, Optional, Tuple

import tensorflow as tf
from tensorflow import keras
from tensorflow.keras import layers, regularizers

from src.config import ModelCfg
from src.utils.logging import get_logger

log = get_logger(__name__)


# --------------------------------------------------------------------------- #
# Backbone registry
# --------------------------------------------------------------------------- #
def _mobilenetv3_small(input_shape: Tuple[int, int, int],
                       weights: Optional[str]) -> keras.Model:
    return keras.applications.MobileNetV3Small(
        input_shape=input_shape, include_top=False, weights=weights,
        include_preprocessing=True, minimalistic=False)


def _mobilenetv3_large(input_shape: Tuple[int, int, int],
                       weights: Optional[str]) -> keras.Model:
    return keras.applications.MobileNetV3Large(
        input_shape=input_shape, include_top=False, weights=weights,
        include_preprocessing=True, minimalistic=False)


def _efficientnetv2b0(input_shape: Tuple[int, int, int],
                      weights: Optional[str]) -> keras.Model:
    return keras.applications.EfficientNetV2B0(
        input_shape=input_shape, include_top=False, weights=weights,
        include_preprocessing=True)


def _efficientnetb0(input_shape: Tuple[int, int, int],
                    weights: Optional[str]) -> keras.Model:
    # EfficientNetB0 (v1) already bakes normalisation into the graph.
    return keras.applications.EfficientNetB0(
        input_shape=input_shape, include_top=False, weights=weights)


BACKBONES: Dict[str, Callable[..., keras.Model]] = {
    "mobilenetv3_small": _mobilenetv3_small,
    "mobilenetv3_large": _mobilenetv3_large,
    "efficientnetv2b0": _efficientnetv2b0,
    "efficientnetb0": _efficientnetb0,
}


# --------------------------------------------------------------------------- #
def build_model(cfg: ModelCfg, num_classes: int,
                image_size: int = 224) -> keras.Model:
    """Assemble backbone + classification head."""
    if cfg.backbone not in BACKBONES:
        raise ValueError(
            f"Unknown backbone {cfg.backbone!r}. "
            f"Available: {sorted(BACKBONES)}"
        )

    input_shape = (image_size, image_size, 3)

    weights = None if str(cfg.weights).lower() in ("none", "null", "") \
        else cfg.weights
    if weights is None:
        log.warning("Building %s with RANDOM weights. This is for offline "
                    "smoke tests only -- real training needs imagenet.",
                    cfg.backbone)

    backbone = BACKBONES[cfg.backbone](input_shape, weights)
    backbone.trainable = False

    reg = regularizers.l2(cfg.l2) if cfg.l2 > 0 else None

    inputs = keras.Input(shape=input_shape, name="image", dtype="float32")
    x = backbone(inputs, training=False)
    x = layers.GlobalAveragePooling2D(name="gap")(x)

    if cfg.head_units > 0:
        x = layers.Dense(cfg.head_units, activation="relu",
                         kernel_regularizer=reg, name="head_dense")(x)
        x = layers.BatchNormalization(name="head_bn")(x)

    if cfg.dropout > 0:
        x = layers.Dropout(cfg.dropout, name="dropout")(x)

    x = layers.Dense(num_classes, kernel_regularizer=reg, name="logits")(x)
    # Force float32 -- required under mixed_float16.
    outputs = layers.Activation("softmax", dtype="float32",
                                name="predictions")(x)

    model = keras.Model(inputs, outputs, name=f"{cfg.backbone}_classifier")

    total = model.count_params()
    trainable = sum(int(tf.size(w)) for w in model.trainable_weights)
    log.info("Built %s: %s params total, %s trainable (stage 1)",
             cfg.backbone, f"{total:,}", f"{trainable:,}")

    return model


# --------------------------------------------------------------------------- #
def get_backbone(model: keras.Model) -> keras.Model:
    """Return the nested backbone submodel."""
    for layer in model.layers:
        if isinstance(layer, keras.Model):
            return layer
    raise RuntimeError("No nested backbone model found.")


def unfreeze_top(model: keras.Model, n_layers: int,
                 unfreeze_batchnorm: bool = False) -> keras.Model:
    """Unfreeze the top N backbone layers for stage 2.

    BatchNormalization layers are frozen by default. Fine-tuning BN statistics
    on a small, heavily-augmented dataset destabilises training and is the most
    common cause of "stage 2 made it worse".

    ``unfreeze_batchnorm=True`` deliberately overrides that, and is worth
    trying for *this* problem specifically: a frozen BN keeps ImageNet's
    normalisation statistics, but the lab->field shift we are fighting is
    largely low-level (illumination, background, compression) and lives in
    exactly those statistics. Adapting them on target-domain data is the
    classic AdaBN trick. Expect it to be less stable -- compare against a
    frozen-BN run on *validation* before believing it.
    """
    backbone = get_backbone(model)
    backbone.trainable = True

    frozen_bn = 0
    for layer in backbone.layers[:-n_layers]:
        layer.trainable = False
    for layer in backbone.layers[-n_layers:]:
        if isinstance(layer, layers.BatchNormalization) and not unfreeze_batchnorm:
            layer.trainable = False
            frozen_bn += 1

    trainable = sum(int(tf.size(w)) for w in model.trainable_weights)
    log.info("Stage 2: unfroze top %d layers (%d BN layers kept frozen), "
             "%s trainable params", n_layers, frozen_bn, f"{trainable:,}")
    return model


def find_last_conv_layer(model: keras.Model) -> str:
    """Locate the last 4-D output layer -- the Grad-CAM target."""
    backbone = get_backbone(model)
    for layer in reversed(backbone.layers):
        try:
            shape = layer.output.shape
        except AttributeError:
            continue
        if len(shape) == 4:
            return layer.name
    raise RuntimeError("No 4-D convolutional layer found for Grad-CAM.")
