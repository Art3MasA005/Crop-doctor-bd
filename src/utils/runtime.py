"""Reproducibility and GPU runtime configuration.

Both functions here must be called *before* any model is built. TensorFlow
locks in device configuration on first use, so calling ``configure_gpu`` late
silently does nothing.
"""

from __future__ import annotations

import os
import random
from typing import TYPE_CHECKING

import numpy as np

from src.utils.logging import get_logger

if TYPE_CHECKING:  # pragma: no cover
    from src.config import HardwareCfg

log = get_logger(__name__)


def set_seed(seed: int = 42, deterministic: bool = False) -> None:
    """Seed every RNG in play.

    ``deterministic=True`` also forces deterministic GPU ops. That costs roughly
    10-20% throughput, so it stays off by default and is switched on only when
    you need bit-exact reproducibility for a paper.
    """
    os.environ["PYTHONHASHSEED"] = str(seed)
    random.seed(seed)
    np.random.seed(seed)

    import tensorflow as tf
    tf.random.set_seed(seed)

    if deterministic:
        os.environ["TF_DETERMINISTIC_OPS"] = "1"
        os.environ["TF_CUDNN_DETERMINISTIC"] = "1"
        try:
            tf.config.experimental.enable_op_determinism()
        except AttributeError:
            log.warning("enable_op_determinism unavailable in this TF build")

    log.info("Seed set to %d (deterministic=%s)", seed, deterministic)


def configure_gpu(cfg: "HardwareCfg") -> bool:
    """Configure GPU memory and precision. Returns True if a GPU is in use."""
    import tensorflow as tf

    gpus = tf.config.list_physical_devices("GPU")
    if not gpus:
        log.warning("No GPU detected -- training will run on CPU and be slow.")
        return False

    if cfg.memory_growth:
        for gpu in gpus:
            try:
                tf.config.experimental.set_memory_growth(gpu, True)
            except RuntimeError as exc:
                # Raised if TF has already initialised the device.
                log.warning("Could not set memory growth: %s", exc)

    for gpu in gpus:
        details = tf.config.experimental.get_device_details(gpu)
        name = details.get("device_name", "unknown")
        cc = details.get("compute_capability", None)
        log.info("GPU: %s (compute capability %s)", name, cc)

    if cfg.mixed_precision:
        cc = tf.config.experimental.get_device_details(gpus[0]).get(
            "compute_capability", (0, 0))
        # Tensor cores need SM 7.0+. Ampere (RTX 30xx) is 8.6.
        if cc and cc[0] >= 7:
            from tensorflow.keras import mixed_precision
            mixed_precision.set_global_policy("mixed_float16")
            log.info("Mixed precision enabled (mixed_float16)")
        else:
            log.warning("Compute capability %s < 7.0 -- mixed precision skipped", cc)

    return True


def autotune(num_parallel_calls: int) -> int:
    import tensorflow as tf
    return tf.data.AUTOTUNE if num_parallel_calls < 0 else num_parallel_calls
