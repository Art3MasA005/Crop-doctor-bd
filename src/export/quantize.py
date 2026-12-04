"""TFLite export in three precisions.

This is the module most student projects skip entirely, and it is the one that
makes the project read as engineering rather than a notebook.

Variants
--------
float32  baseline, no optimisation. The accuracy ceiling.
float16  weights halved, activations still float. Safe ~2x size win, near-zero
         accuracy cost. Runs on GPU delegate.
int8     full integer, uint8 in/out. ~4x smaller and 3-4x faster on ARM CPUs,
         and the only variant that runs on NNAPI/Hexagon DSP.

The INT8 calibration set is the whole game. Calibrate on lab-only images and
the activation ranges are wrong for field photos, which is why people report
"INT8 destroyed my accuracy". See ``pipeline.representative_dataset_gen``.
"""

from __future__ import annotations

import json
from pathlib import Path
from typing import Callable, Dict

import numpy as np
import pandas as pd
import tensorflow as tf

from src.config import Config
from src.data.pipeline import representative_dataset_gen
from src.utils.logging import get_logger, section

log = get_logger(__name__)


# --------------------------------------------------------------------------- #
def ensure_float32_saved_model(cfg: Config, num_classes: int,
                               saved_model_dir: Path,
                               model_path: Path) -> Path:
    """Rebuild the SavedModel under a float32 policy before conversion.

    Training runs under ``mixed_float16`` on Ampere, and ``model.export`` bakes
    that policy into the graph -- every tensor comes out ``f16``. TFLite's
    native kernels implement these ops only in float32, so conversion dies with
    ERROR_NEEDS_FLEX_OPS on completely ordinary ops::

        TF Select ops: AddV2, BiasAdd, Conv2D, DepthwiseConv2dNative, MatMul,
                       Mul, RealDiv, Relu, Sigmoid, Sub

    (float16 *weight* quantization is a separate mechanism and still works --
    what fails is a graph whose compute dtype is fp16.)

    Mixed precision keeps master weights in float32 regardless, so rebuilding
    the architecture under a float32 policy and reloading the checkpoint is
    lossless. The smoke test never caught this because it runs on CPU, where
    ``configure_gpu`` leaves the policy at float32.
    """
    if not model_path.exists():
        # Nothing to rebuild from (e.g. the smoke test exports directly).
        return saved_model_dir

    log.info("Rebuilding SavedModel in float32 for TFLite conversion "
             "(training graph may carry the mixed_float16 policy).")
    model = load_float32_model(cfg, num_classes, model_path)

    fp32_dir = saved_model_dir.parent / "saved_model_fp32"
    model.export(str(fp32_dir))
    log.info("Float32 SavedModel written: %s", fp32_dir)
    return fp32_dir


def load_float32_model(cfg: Config, num_classes: int,
                       model_path: Path) -> tf.keras.Model:
    """The trained classifier, rebuilt under a float32 policy.

    Deliberately unconditional. The policy active *here* says nothing about
    the one the checkpoint was trained under -- export_tflite.py never calls
    configure_gpu, so it always reads float32 even for a GPU-trained fp16
    graph. Rebuilding costs seconds and is always correct.
    """
    from tensorflow.keras import mixed_precision

    from src.models.factory import build_model

    mixed_precision.set_global_policy("float32")
    model = build_model(cfg.model, num_classes, cfg.data.image_size)
    model.load_weights(str(model_path))
    return model


def _converter_from(saved_model_dir: Path) -> tf.lite.TFLiteConverter:
    return tf.lite.TFLiteConverter.from_saved_model(str(saved_model_dir))


def convert_float32(saved_model_dir: Path) -> bytes:
    converter = _converter_from(saved_model_dir)
    return converter.convert()


def convert_float16(saved_model_dir: Path) -> bytes:
    converter = _converter_from(saved_model_dir)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    converter.target_spec.supported_types = [tf.float16]
    return converter.convert()


def convert_int8(saved_model_dir: Path, representative_fn: Callable,
                 int8_io: bool = True) -> bytes:
    converter = _converter_from(saved_model_dir)
    apply_int8(converter, representative_fn, int8_io)
    return converter.convert()


def apply_int8(converter: tf.lite.TFLiteConverter,
               representative_fn: Callable, int8_io: bool = True) -> None:
    """The one INT8 recipe, shared by the classifier and its Grad-CAM build."""
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    converter.representative_dataset = representative_fn
    converter.target_spec.supported_ops = [tf.lite.OpsSet.TFLITE_BUILTINS_INT8]

    if int8_io:
        # uint8 in/out means the Flutter side hands over raw camera bytes with
        # no float conversion -- meaningfully faster on mid-range phones.
        converter.inference_input_type = tf.uint8
        converter.inference_output_type = tf.uint8


# --------------------------------------------------------------------------- #
def export_all(cfg: Config, manifest: pd.DataFrame,
               saved_model_dir: Path) -> Dict[str, Path]:
    """Build every configured variant and write it to ``<run_dir>/export``."""
    export_dir = cfg.run_dir / "export"
    export_dir.mkdir(parents=True, exist_ok=True)

    if not saved_model_dir.exists():
        raise FileNotFoundError(
            f"SavedModel not found at {saved_model_dir}. Run training first.")

    outputs: Dict[str, Path] = {}

    for variant in cfg.export.variants:
        section(log, f"exporting {variant}")

        if variant == "float32":
            blob = convert_float32(saved_model_dir)
        elif variant == "float16":
            blob = convert_float16(saved_model_dir)
        elif variant == "int8":
            rep_fn = representative_dataset_gen(
                manifest, cfg, cfg.export.representative_samples)
            blob = convert_int8(saved_model_dir, rep_fn, cfg.export.int8_io)
        else:
            log.warning("Unknown export variant %r -- skipped", variant)
            continue

        path = export_dir / f"model_{variant}.tflite"
        path.write_bytes(blob)
        size_mb = len(blob) / 1e6
        log.info("Wrote %s (%.2f MB)", path.name, size_mb)
        outputs[variant] = path

    _write_metadata(cfg, export_dir, outputs)
    return outputs


# --------------------------------------------------------------------------- #
def _write_metadata(cfg: Config, export_dir: Path,
                    outputs: Dict[str, Path]) -> None:
    """Sidecar JSON the Flutter app reads to configure its interpreter."""
    meta = {
        "image_size": cfg.data.image_size,
        "input_range": "[0, 255]",
        "preprocessing": "baked into the graph (include_preprocessing=True); "
                         "the app must NOT normalise",
        "confidence_threshold": cfg.evaluation.confidence_threshold,
        "variants": {
            name: {
                "file": path.name,
                "size_bytes": path.stat().st_size,
                "input_dtype": "uint8" if (name == "int8" and cfg.export.int8_io)
                               else "float32",
                "output_dtype": "uint8" if (name == "int8" and cfg.export.int8_io)
                                else "float32",
            }
            for name, path in outputs.items()
        },
    }
    (export_dir / "model_metadata.json").write_text(
        json.dumps(meta, indent=2), encoding="utf-8")
    log.info("Metadata: %s", export_dir / "model_metadata.json")


# --------------------------------------------------------------------------- #
def verify_tflite(path: Path, image_size: int) -> Dict:
    """Sanity-check a converted model by running one random input through it."""
    interpreter = tf.lite.Interpreter(model_path=str(path))
    interpreter.allocate_tensors()

    inp = interpreter.get_input_details()[0]
    out = interpreter.get_output_details()[0]

    if inp["dtype"] == np.uint8:
        sample = np.random.randint(0, 256, inp["shape"], dtype=np.uint8)
    else:
        sample = np.random.uniform(0, 255, inp["shape"]).astype(np.float32)

    interpreter.set_tensor(inp["index"], sample)
    interpreter.invoke()
    result = interpreter.get_tensor(out["index"])

    if out["dtype"] == np.uint8:
        scale, zero_point = out["quantization"]
        probs = (result.astype(np.float32) - zero_point) * scale
    else:
        probs = result

    total = float(probs.sum())
    if not 0.9 <= total <= 1.1:
        log.warning("%s: output sums to %.3f, expected ~1.0. Check the "
                    "softmax dtype and quantization params.", path.name, total)

    return {
        "input_shape": inp["shape"].tolist(),
        "input_dtype": str(inp["dtype"].__name__),
        "output_dtype": str(out["dtype"].__name__),
        "output_sums_to": total,
    }
