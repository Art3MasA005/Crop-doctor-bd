"""Augmentation designed specifically to close the lab -> field gap.

Standard flip/rotate augmentation does almost nothing for this problem. The
distribution shift between PlantVillage and a real phone photo is not
geometric -- it is about lighting, compression, motion blur, occlusion and
cluttered backgrounds.

The ops below are ordered deliberately: photometric changes happen before
compression artefacts, because that is the order a real camera applies them.

All tensors are float32 in [0, 255] throughout. Keras backbones used here are
built with ``include_preprocessing=True``, so they expect raw 0-255 input and
normalise internally. This also makes the uint8 TFLite input path trivial.
"""

from __future__ import annotations

import tensorflow as tf
from tensorflow import keras
from tensorflow.keras import layers

from src.config import AugmentationCfg


# --------------------------------------------------------------------------- #
# Per-image photometric ops (CPU side, inside tf.data)
# --------------------------------------------------------------------------- #
def _random_motion_blur(image: tf.Tensor, max_kernel: int) -> tf.Tensor:
    """Directional blur -- simulates a farmer taking a photo one-handed.

    Implemented as a depthwise convolution with a single-row kernel, applied
    either horizontally or vertically. Cheaper than a true angled kernel and
    visually close enough.
    """
    k = tf.random.uniform([], 3, max_kernel + 1, dtype=tf.int32)
    k = k + (1 - k % 2)  # force odd
    kf = tf.cast(k, tf.float32)

    line = tf.ones([1, k], dtype=tf.float32) / kf                # horizontal
    vertical = tf.random.uniform([]) < 0.5
    kernel = tf.cond(vertical, lambda: tf.transpose(line), lambda: line)

    kernel = kernel[:, :, tf.newaxis, tf.newaxis]
    kernel = tf.tile(kernel, [1, 1, 3, 1])

    blurred = tf.nn.depthwise_conv2d(
        image[tf.newaxis, ...], kernel, strides=[1, 1, 1, 1], padding="SAME")
    return tf.squeeze(blurred, axis=0)


def _random_shadow(image: tf.Tensor) -> tf.Tensor:
    """Overlay a soft linear shadow.

    Harsh tropical sun through a canopy produces exactly this: a hard-edged
    darkened region across part of the leaf. Models trained without it latch
    onto brightness as a disease cue and fail badly at midday.
    """
    h = tf.shape(image)[0]
    w = tf.shape(image)[1]

    xs = tf.linspace(0.0, 1.0, w)[tf.newaxis, :]
    ys = tf.linspace(0.0, 1.0, h)[:, tf.newaxis]

    # Random half-plane defined by a random normal vector and offset.
    angle = tf.random.uniform([], 0.0, 2.0 * 3.14159265)
    nx, ny = tf.cos(angle), tf.sin(angle)
    offset = tf.random.uniform([], 0.2, 0.8)
    field = nx * xs + ny * ys - offset

    softness = tf.random.uniform([], 20.0, 80.0)
    mask = tf.sigmoid(field * softness)

    darkness = tf.random.uniform([], 0.45, 0.85)
    mask = mask * (1.0 - darkness) + darkness
    return image * mask[..., tf.newaxis]


def _random_erasing(image: tf.Tensor) -> tf.Tensor:
    """Occlude a rectangle -- another leaf, a finger, a water droplet."""
    h = tf.shape(image)[0]
    w = tf.shape(image)[1]
    hf, wf = tf.cast(h, tf.float32), tf.cast(w, tf.float32)

    area = tf.random.uniform([], 0.02, 0.15) * hf * wf
    ratio = tf.random.uniform([], 0.4, 2.5)

    eh = tf.minimum(tf.cast(tf.sqrt(area * ratio), tf.int32), h - 1)
    ew = tf.minimum(tf.cast(tf.sqrt(area / ratio), tf.int32), w - 1)
    eh = tf.maximum(eh, 1)
    ew = tf.maximum(ew, 1)

    top = tf.random.uniform([], 0, h - eh, dtype=tf.int32)
    left = tf.random.uniform([], 0, w - ew, dtype=tf.int32)

    pad = tf.pad(tf.ones([eh, ew], tf.float32),
                 [[top, h - eh - top], [left, w - ew - left]])
    mask = 1.0 - pad[..., tf.newaxis]

    fill = tf.random.uniform([1, 1, 3], 0.0, 255.0)
    return image * mask + fill * (1.0 - mask)


def photometric_augment(image: tf.Tensor, cfg: AugmentationCfg) -> tf.Tensor:
    """Apply the full per-image photometric chain. Input/output: [0,255] float32."""
    image = tf.image.random_brightness(image, cfg.brightness * 255.0)
    image = tf.image.random_contrast(image, cfg.contrast[0], cfg.contrast[1])
    image = tf.image.random_saturation(image, cfg.saturation[0], cfg.saturation[1])
    if cfg.hue > 0:
        image = tf.image.random_hue(image, cfg.hue)

    if cfg.motion_blur_prob > 0:
        image = tf.cond(
            tf.random.uniform([]) < cfg.motion_blur_prob,
            lambda: _random_motion_blur(image, cfg.motion_blur_max_kernel),
            lambda: image,
        )

    if cfg.shadow_prob > 0:
        image = tf.cond(
            tf.random.uniform([]) < cfg.shadow_prob,
            lambda: _random_shadow(image),
            lambda: image,
        )

    image = tf.clip_by_value(image, 0.0, 255.0)

    # JPEG artefacts last -- that is the order a real camera applies them.
    #
    # Gated, unlike before. adjust_jpeg_quality is a full encode+decode round
    # trip and benchmarked at 0.98 ms/image, the single most expensive op in
    # this chain (~32% of its 3.08 ms) -- yet it was the only one applied to
    # every image while blur/shadow/erasing all sit behind a probability. On
    # 14.5k images that is ~14 CPU-seconds per epoch spent re-compressing.
    # Skipping it sometimes is also more faithful: the source files are already
    # JPEGs, so an ungated pass double-compresses every image every epoch.
    lo, hi = cfg.jpeg_quality
    if lo < 100 and cfg.jpeg_prob > 0:
        def _jpeg(x: tf.Tensor) -> tf.Tensor:
            quality = tf.random.uniform([], lo, hi, dtype=tf.int32)
            return tf.image.adjust_jpeg_quality(x / 255.0, quality) * 255.0

        image = tf.cond(tf.random.uniform([]) < cfg.jpeg_prob,
                        lambda: _jpeg(image), lambda: image)

    if cfg.gaussian_noise_stddev > 0:
        noise = tf.random.normal(tf.shape(image), 0.0,
                                 cfg.gaussian_noise_stddev * 255.0)
        image = image + noise

    if cfg.random_erasing_prob > 0:
        image = tf.cond(
            tf.random.uniform([]) < cfg.random_erasing_prob,
            lambda: _random_erasing(image),
            lambda: image,
        )

    return tf.clip_by_value(image, 0.0, 255.0)


# --------------------------------------------------------------------------- #
# Batched geometric ops (GPU side)
# --------------------------------------------------------------------------- #
def build_geometric_augmenter(cfg: AugmentationCfg) -> keras.Sequential:
    """Geometric augmentation as a Keras block, applied per batch on GPU.

    ``fill_mode="reflect"`` matters: zero-padding after a rotation creates black
    corners that the model happily learns as a shortcut feature.
    """
    ops: list = []
    if cfg.horizontal_flip and cfg.vertical_flip:
        ops.append(layers.RandomFlip("horizontal_and_vertical"))
    elif cfg.horizontal_flip:
        ops.append(layers.RandomFlip("horizontal"))
    elif cfg.vertical_flip:
        ops.append(layers.RandomFlip("vertical"))

    if cfg.rotation > 0:
        ops.append(layers.RandomRotation(cfg.rotation, fill_mode="reflect"))
    if cfg.zoom > 0:
        ops.append(layers.RandomZoom(cfg.zoom, fill_mode="reflect"))
    if cfg.translation > 0:
        ops.append(layers.RandomTranslation(cfg.translation, cfg.translation,
                                            fill_mode="reflect"))

    return keras.Sequential(ops, name="geometric_augmentation")
