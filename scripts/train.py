#!/usr/bin/env python3
"""Train the classifier.

    python scripts/train.py --config configs/config.yaml
    python scripts/train.py --experiment mnv3l_run --backbone mobilenetv3_large
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from src.config import Config, Taxonomy                     # noqa: E402
from src.utils.logging import get_logger, setup_logging      # noqa: E402
from src.utils.runtime import configure_gpu, set_seed        # noqa: E402

log = get_logger("train")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--config", default="configs/config.yaml")
    parser.add_argument("--resume", action="store_true",
                        help="Continue from the best checkpoint in the run dir "
                             "instead of starting over. Use after an "
                             "interrupted run (e.g. mains power loss).")
    parser.add_argument("--taxonomy", default="configs/taxonomy.yaml")
    parser.add_argument("--experiment", default=None,
                        help="Override project.experiment_name")
    parser.add_argument("--backbone", default=None,
                        help="Override model.backbone")
    parser.add_argument("--batch-size", type=int, default=None)
    parser.add_argument("--deterministic", action="store_true",
                        help="Bit-exact reproducibility (~15%% slower)")
    args = parser.parse_args()

    cfg = Config.load(args.config)
    taxonomy = Taxonomy.load(args.taxonomy)

    if args.experiment:
        cfg.project.experiment_name = args.experiment
    if args.backbone:
        cfg.model.backbone = args.backbone
    if args.batch_size:
        cfg.data.batch_size = args.batch_size

    cfg.run_dir.mkdir(parents=True, exist_ok=True)
    setup_logging(log_file=cfg.run_dir / "run.log")

    log.info("Experiment  : %s", cfg.project.experiment_name)
    log.info("Fingerprint : %s", cfg.fingerprint())
    log.info("Run dir     : %s", cfg.run_dir.resolve())

    set_seed(cfg.project.seed, deterministic=args.deterministic)
    configure_gpu(cfg.hardware)

    manifest_path = Path(cfg.paths.manifest)
    if not manifest_path.exists():
        log.error("Manifest not found at %s. Run scripts/prepare_data.py first.",
                  manifest_path)
        return 1
    manifest = pd.read_csv(manifest_path)

    # Imported late so GPU/precision configuration happens before TF builds
    # any graph -- otherwise mixed precision silently has no effect.
    from src.training.train import train  # noqa: PLC0415

    train(cfg, taxonomy, manifest, resume=args.resume)
    log.info("Done. Next: python scripts/evaluate.py --config %s", args.config)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
