"""Consistent logging across every stage.

Logs go to stdout and, once a run directory exists, to ``<run_dir>/run.log`` so
a training session that ran overnight is still fully reconstructable.
"""

from __future__ import annotations

import logging
import sys
from pathlib import Path
from typing import Optional

_FMT = "%(asctime)s | %(levelname)-7s | %(name)-22s | %(message)s"
_DATEFMT = "%H:%M:%S"

_configured = False


def setup_logging(level: int = logging.INFO,
                  log_file: Optional[Path] = None) -> None:
    global _configured

    root = logging.getLogger()
    root.setLevel(level)

    if not _configured:
        console = logging.StreamHandler(sys.stdout)
        console.setFormatter(logging.Formatter(_FMT, _DATEFMT))
        root.addHandler(console)
        # TensorFlow is extremely chatty at import time.
        logging.getLogger("tensorflow").setLevel(logging.ERROR)
        logging.getLogger("PIL").setLevel(logging.WARNING)
        logging.getLogger("matplotlib").setLevel(logging.WARNING)
        _configured = True

    if log_file is not None:
        log_file = Path(log_file)
        log_file.parent.mkdir(parents=True, exist_ok=True)
        already = any(
            isinstance(h, logging.FileHandler)
            and Path(h.baseFilename) == log_file.resolve()
            for h in root.handlers
        )
        if not already:
            fh = logging.FileHandler(log_file, encoding="utf-8")
            fh.setFormatter(logging.Formatter(_FMT, _DATEFMT))
            root.addHandler(fh)


def get_logger(name: str) -> logging.Logger:
    return logging.getLogger(name)


def section(logger: logging.Logger, title: str) -> None:
    """Visual separator -- makes long training logs skimmable."""
    logger.info("=" * 72)
    logger.info(title.upper())
    logger.info("=" * 72)
