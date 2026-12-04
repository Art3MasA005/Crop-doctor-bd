"""The on-device Grad-CAM must equal the autodiff Grad-CAM it replaces.

The failure mode worth catching: the hand-written head gradient drifting from
the real one (a missed ReLU mask, a BatchNorm scale applied twice, a transposed
kernel). Every such bug still yields a plausible-looking heatmap, so the only
reliable check is against ``tf.GradientTape`` on the same weights.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
import pytest
import tensorflow as tf
from tensorflow import keras

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from src.config import ModelCfg  # noqa: E402
from src.export.cam import CAM, PROBS, CamModule  # noqa: E402
from src.models.factory import build_model, get_backbone  # noqa: E402

SIZE = 64
CLASSES = 5


def _factory_model(head_units: int) -> keras.Model:
    """The real architecture. A random-weight MobileNetV3 emits a ~1e-10
    feature map, though, so it only proves the head structure is accepted."""
    tf.random.set_seed(0)
    cfg = ModelCfg(backbone="mobilenetv3_small", weights="none",
                   head_units=head_units, dropout=0.3)
    return build_model(cfg, CLASSES, SIZE)


def _model(head_units: int) -> keras.Model:
    """The factory's head on a tiny nested backbone with real-sized activations."""
    tf.random.set_seed(0)
    image = keras.Input((SIZE, SIZE, 3))
    feats = keras.layers.Conv2D(12, 5, strides=8, activation="relu")(
        keras.layers.Rescaling(1 / 255.0)(image))
    backbone = keras.Model(image, feats, name="tiny_backbone")

    inputs = keras.Input((SIZE, SIZE, 3))
    x = keras.layers.GlobalAveragePooling2D()(backbone(inputs))
    if head_units:
        x = keras.layers.Dense(head_units, activation="relu")(x)
        x = keras.layers.BatchNormalization()(x)
    x = keras.layers.Dropout(0.3)(x)
    x = keras.layers.Dense(CLASSES)(x)
    model = keras.Model(inputs, keras.layers.Activation("softmax")(x))
    # Non-trivial BatchNorm statistics, or a missing BN scale goes unnoticed.
    for layer in model.layers:
        if isinstance(layer, keras.layers.BatchNormalization):
            n = layer.moving_mean.shape[0]
            rng = np.random.default_rng(1)
            layer.moving_mean.assign(rng.normal(0, 0.5, n).astype("float32"))
            layer.moving_variance.assign(rng.uniform(0.2, 3, n).astype("float32"))
            layer.gamma.assign(rng.uniform(0.5, 2, n).astype("float32"))
    return model


def _tape_cam(model: keras.Model, image: tf.Tensor, class_index: int) -> np.ndarray:
    """Textbook Grad-CAM on the class logit, via autodiff."""
    backbone = get_backbone(model)
    head = model.layers[model.layers.index(backbone) + 1:-1]   # stop at logits
    with tf.GradientTape() as tape:
        fmap = backbone(image, training=False)
        tape.watch(fmap)
        x = fmap
        for layer in head:
            x = layer(x, training=False)
        score = x[:, class_index]
    grads = tape.gradient(score, fmap)
    weights = tf.reduce_mean(grads, axis=(1, 2))
    cam = tf.nn.relu(tf.reduce_sum(fmap * weights[:, None, None, :], axis=-1))
    # The exported map drops Grad-CAM's 1/(h*w) constant.
    return (cam * fmap.shape[1] * fmap.shape[2]).numpy()[0]


def _image(seed: int) -> tf.Tensor:
    rng = np.random.default_rng(seed)
    return tf.constant(rng.uniform(0, 255, (1, SIZE, SIZE, 3)), tf.float32)


@pytest.mark.parametrize("head_units", [16, 0])
def test_cam_matches_autodiff_for_every_class(head_units: int):
    model = _model(head_units)
    module = CamModule(model, SIZE)
    for seed in range(3):
        image = _image(seed)
        out = module.serve(image)
        nonzero = 0
        for c in range(CLASSES):
            expected = _tape_cam(model, image, c)
            nonzero += int(expected.max() > 1e-2)
            np.testing.assert_allclose(out[CAM].numpy()[0, ..., c], expected,
                                       rtol=1e-4, atol=1e-4 * expected.max())
        # Guard against a vacuous pass on all-zero maps.
        assert nonzero >= 2


@pytest.mark.parametrize("build", [_model, _factory_model])
def test_probs_are_the_classifiers_own(build):
    model = build(16)
    image = _image(7)
    probs = CamModule(model, SIZE).serve(image)[PROBS].numpy()
    np.testing.assert_allclose(probs, model(image, training=False).numpy(),
                               rtol=1e-5, atol=1e-6)


def test_unsupported_head_is_refused_not_approximated():
    model = _model(16)
    backbone = get_backbone(model)
    inputs = keras.Input((SIZE, SIZE, 3))
    x = keras.layers.GlobalAveragePooling2D()(backbone(inputs))
    x = keras.layers.Dense(8, activation="gelu")(x)
    outputs = keras.layers.Activation("softmax")(keras.layers.Dense(CLASSES)(x))
    with pytest.raises(ValueError, match="gelu"):
        CamModule(keras.Model(inputs, outputs), SIZE).serve(_image(0))
