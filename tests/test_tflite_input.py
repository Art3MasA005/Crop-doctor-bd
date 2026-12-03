"""The TFLite runner must hand the INT8 model the pixels it was given."""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from src.export.benchmark import TFLiteRunner  # noqa: E402


def _runner_with_input(scale: float, zero_point: int) -> TFLiteRunner:
    # Only the input detail matters to _prepare; skip loading a model.
    runner = TFLiteRunner.__new__(TFLiteRunner)
    runner.input_detail = {"dtype": np.uint8, "quantization": (scale, zero_point)}
    return runner


def test_near_unit_scale_does_not_darken_every_pixel():
    # The exported INT8 model's real input scale.
    runner = _runner_with_input(1.0000004768371582, 0)
    image = np.arange(256, dtype=np.float32).reshape(16, 16, 1).repeat(3, axis=2)
    prepared = runner._prepare(image)[0]
    np.testing.assert_array_equal(prepared, image.astype(np.uint8))


def test_values_are_clipped_to_the_uint8_range():
    runner = _runner_with_input(1.0, 0)
    prepared = runner._prepare(np.array([[[-3.0, 255.4, 300.0]]], dtype=np.float32))
    np.testing.assert_array_equal(prepared[0, 0, 0], [0, 255, 255])
