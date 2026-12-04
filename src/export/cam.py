"""Grad-CAM the phone can compute: the gradient is baked into the graph.

``src/evaluation/gradcam.py`` gets its gradient from ``tf.GradientTape``. A
TFLite interpreter has no autodiff, so that recipe cannot run on device.

It does not need to. Grad-CAM needs the gradient of a class score with respect
to the last feature map, and that gradient only flows back through the *head*:
GAP -> Dense(relu) -> BatchNorm -> Dropout -> Dense. In inference mode every one
of those is affine or piecewise-linear, so the gradient has a closed form:
the transposed kernels, the BatchNorm scale and the ReLU on/off mask. Written
out with ordinary ops it converts to plain TFLite builtins and quantizes like
the rest of the model.

Why not plain CAM (Zhou et al. 2016, ``logits kernel x feature map``)? That is
exact only when the head is GAP followed by a single Dense. This head has a
256-unit ReLU layer in between (``model.head_units``), so plain CAM would
ignore half the head and draw the wrong map.

The score is the class **logit**, as in the Grad-CAM paper, not the softmax
probability ``gradcam.py`` uses. The softmax gradient carries a factor of
``p_c`` and collapses towards zero for every class but the top one, which INT8
then rounds away entirely. The app has to explain the class it is *showing*,
which after "Show anyway" is not always the argmax, so it gets one map per
class (``cam``: ``[1, h, w, num_classes]``).

The maps are ReLU'd but not normalised. Per-map max-normalisation needs a
division, and the app normalises 49 numbers for free.
"""

from __future__ import annotations

import json
from dataclasses import dataclass
from pathlib import Path
from typing import Callable, Dict, List, Optional

import numpy as np
import pandas as pd
import tensorflow as tf
from tensorflow import keras

from src.config import Config
from src.models.factory import get_backbone
from src.utils.logging import get_logger

log = get_logger(__name__)

#: File name under ``<run_dir>/export``; bundled into the app as model_cam.tflite.
CAM_FILE = "model_cam_int8.tflite"

#: Output names. Their order in the TFLite file is not guaranteed, so readers
#: tell them apart by rank: probs is ``[1, C]``, cam is ``[1, h, w, C]``.
PROBS = "probs"
CAM = "cam"


@dataclass(frozen=True)
class _Step:
    """One head layer's local derivative, recorded on the forward pass."""

    kernel: Optional[tf.Tensor] = None   # Dense: [in, out]
    mask: Optional[tf.Tensor] = None     # ReLU on/off: [B, out]
    scale: Optional[tf.Tensor] = None    # BatchNorm: [features]


def _head_layers(model: keras.Model) -> List[keras.layers.Layer]:
    """Everything after the nested backbone, ending in the softmax."""
    backbone = get_backbone(model)
    layers = model.layers
    head = layers[layers.index(backbone) + 1:]
    if not head or not isinstance(head[0], keras.layers.GlobalAveragePooling2D):
        raise ValueError("Grad-CAM export expects the head to start with "
                         "GlobalAveragePooling2D.")
    last = head[-1]
    if not (isinstance(last, keras.layers.Activation)
            and _activation_name(last) == "softmax"):
        raise ValueError("Grad-CAM export expects the head to end in softmax.")
    return head


def _activation_name(layer: keras.layers.Layer) -> str:
    return getattr(getattr(layer, "activation", None), "__name__", "")


def _dense_step(layer: keras.layers.Dense, x: tf.Tensor):
    pre = tf.matmul(x, layer.kernel)
    if layer.use_bias:
        pre = pre + layer.bias
    act = _activation_name(layer)
    if act == "relu":
        return tf.nn.relu(pre), _Step(kernel=layer.kernel,
                                      mask=tf.cast(pre > 0, pre.dtype))
    if act == "linear":
        return pre, _Step(kernel=layer.kernel)
    raise ValueError(f"No closed-form gradient for Dense activation {act!r} "
                     f"in layer {layer.name!r}.")


def _batchnorm_step(layer: keras.layers.BatchNormalization, x: tf.Tensor):
    scale = tf.math.rsqrt(layer.moving_variance + layer.epsilon)
    if layer.scale:
        scale = scale * layer.gamma
    y = (x - layer.moving_mean) * scale
    if layer.center:
        y = y + layer.beta
    return y, _Step(scale=scale)


def _forward_head(head: List[keras.layers.Layer], fmap: tf.Tensor):
    """Inference-mode head, returning the logits and each layer's derivative."""
    x = head[0](fmap)
    steps: List[_Step] = []
    for layer in head[1:-1]:
        if isinstance(layer, keras.layers.Dense):
            x, step = _dense_step(layer, x)
            steps.append(step)
        elif isinstance(layer, keras.layers.BatchNormalization):
            x, step = _batchnorm_step(layer, x)
            steps.append(step)
        elif isinstance(layer, keras.layers.Dropout):
            continue   # identity at inference
        else:
            raise ValueError(f"No closed-form gradient for head layer "
                             f"{layer.name!r} ({type(layer).__name__}).")
    return x, steps


def logit_gradients(steps: List[_Step], num_classes: int) -> tf.Tensor:
    """d logit_c / d pooled_features for every class c: ``[B, C, K]``.

    Reverse-mode by hand: start from the identity (one row per class) and walk
    the head backwards, applying each layer's transposed Jacobian.
    """
    grads = tf.eye(num_classes)[tf.newaxis]   # [1, C, C]
    for step in reversed(steps):
        if step.scale is not None:
            grads = grads * step.scale
            continue
        if step.mask is not None:
            grads = grads * step.mask[:, tf.newaxis, :]
        grads = tf.tensordot(grads, tf.transpose(step.kernel), axes=1)
    return grads


def class_activation_maps(fmap: tf.Tensor, grads: tf.Tensor) -> tf.Tensor:
    """ReLU(sum_k grad_ck * A_k) for every class: ``[B, h, w, C]``.

    Grad-CAM's channel weight is the spatial *mean* of the gradient, which for
    a GAP head is the pooled-feature gradient divided by h*w. The constant is
    dropped: the app normalises each map by its own max.
    """
    # Static shapes: a tf.shape()-driven reshape leaves dynamic-sized tensors
    # in the TFLite graph, and XNNPACK refuses to delegate those.
    _, h, w, k = fmap.shape
    flat = tf.reshape(fmap, [-1, h * w, k])
    maps = tf.matmul(flat, grads, transpose_b=True)    # [B, h*w, C]
    maps = tf.reshape(maps, [-1, h, w, grads.shape[1]])
    return tf.nn.relu(maps)


class CamModule(tf.Module):
    """The classifier plus a per-class Grad-CAM output, as one graph."""

    def __init__(self, model: keras.Model, image_size: int):
        super().__init__()
        self.model = model
        self._backbone = get_backbone(model)
        self._head = _head_layers(model)
        self._num_classes = int(model.output_shape[-1])
        self.serve = tf.function(
            self._serve,
            input_signature=[tf.TensorSpec([1, image_size, image_size, 3],
                                           tf.float32, name="image")])

    def _serve(self, image: tf.Tensor):
        fmap = self._backbone(image, training=False)
        logits, steps = _forward_head(self._head, fmap)
        grads = logit_gradients(steps, self._num_classes)
        return {PROBS: self._head[-1](logits),
                CAM: class_activation_maps(fmap, grads)}


def convert_cam_int8(module: CamModule, saved_model_dir: Path,
                     representative_fn: Callable, int8_io: bool = True) -> bytes:
    """Same INT8 recipe and calibration set as the classifier itself.

    Goes through Keras' ExportArchive, which is what ``model.export`` uses for
    the classifier. Both ``from_concrete_functions`` and a plain
    ``tf.saved_model.save`` of the module leave the Keras 3 variables
    untracked, and conversion dies freezing them ("missing attribute 'value'").
    """
    from src.export.quantize import apply_int8  # noqa: PLC0415

    archive = keras.export.ExportArchive()
    archive.track(module.model)
    archive.add_endpoint("serve", module.serve)
    archive.write_out(str(saved_model_dir))
    converter = tf.lite.TFLiteConverter.from_saved_model(str(saved_model_dir))
    apply_int8(converter, representative_fn, int8_io)
    return converter.convert()


def write_cam_model(module: CamModule, saved_model_dir: Path,
                    representative_fn: Callable, path: Path,
                    int8_io: bool = True) -> Path:
    path.write_bytes(convert_cam_int8(module, saved_model_dir,
                                      representative_fn, int8_io))
    return path


def export_gradcam(cfg: Config, model: keras.Model,
                   manifest: pd.DataFrame) -> Path:
    """Write ``<run_dir>/export/model_cam_int8.tflite`` and record it in the
    metadata sidecar.

    A separate file rather than a second output on the classifier: its probs
    come from a differently-fused head and do not match the shipped model's
    bit for bit, and the published test_field numbers belong to that model.
    The app runs this one only to draw the map for the class already shown.
    """
    from src.data.pipeline import representative_dataset_gen  # noqa: PLC0415

    export_dir = cfg.run_dir / "export"
    export_dir.mkdir(parents=True, exist_ok=True)
    module = CamModule(model, cfg.data.image_size)
    rep_fn = representative_dataset_gen(manifest, cfg,
                                        cfg.export.representative_samples)
    path = write_cam_model(module, cfg.run_dir / "saved_model_cam", rep_fn,
                           export_dir / CAM_FILE, cfg.export.int8_io)
    log.info("Wrote %s (%.2f MB)", path.name, path.stat().st_size / 1e6)
    _record_in_metadata(export_dir / "model_metadata.json", path)
    return path


def _record_in_metadata(meta_path: Path, path: Path) -> None:
    meta = json.loads(meta_path.read_text("utf-8")) if meta_path.exists() else {}
    meta["gradcam"] = {
        "file": path.name,
        "size_bytes": path.stat().st_size,
        "outputs": {PROBS: "[1, classes]", CAM: "[1, h, w, classes]"},
        "target": "class logit; maps are ReLU'd, not normalised",
    }
    meta_path.write_text(json.dumps(meta, indent=2), encoding="utf-8")


def verify_cam_tflite(path: Path, num_classes: int) -> Dict[str, object]:
    """Run one random image through and check both outputs are wired up."""
    interpreter = tf.lite.Interpreter(model_path=str(path))
    interpreter.allocate_tensors()
    inp = interpreter.get_input_details()[0]
    outputs = interpreter.get_output_details()
    probs = next(o for o in outputs if len(o["shape"]) == 2)
    cam = next(o for o in outputs if len(o["shape"]) == 4)

    sample = np.random.randint(0, 256, inp["shape"]).astype(inp["dtype"])
    interpreter.set_tensor(inp["index"], sample)
    interpreter.invoke()

    def read(detail: dict) -> np.ndarray:
        raw = interpreter.get_tensor(detail["index"]).astype(np.float32)
        scale, zero = detail["quantization"]
        return (raw - zero) * scale if scale else raw

    total = float(read(probs).sum())
    if int(cam["shape"][-1]) != num_classes or not 0.9 <= total <= 1.1:
        raise RuntimeError(f"{path.name}: cam shape {cam['shape'].tolist()}, "
                           f"probs sum to {total:.3f}")
    return {"cam_shape": cam["shape"].tolist(), "probs_sum": total,
            "input_dtype": inp["dtype"].__name__}
