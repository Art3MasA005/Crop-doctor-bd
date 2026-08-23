#!/usr/bin/env python3
"""Build the dataset manifest.

    python scripts/prepare_data.py --config configs/config.yaml
    python scripts/prepare_data.py --force          # rebuild from scratch
    python scripts/prepare_data.py --scan-only      # check folder mapping only
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from src.config import Config, Taxonomy                     # noqa: E402
from src.data import scan                                    # noqa: E402
from src.data.prepare import prepare                         # noqa: E402
from src.utils.logging import get_logger, setup_logging      # noqa: E402

log = get_logger("prepare_data")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--config", default="configs/config.yaml")
    parser.add_argument("--taxonomy", default="configs/taxonomy.yaml")
    parser.add_argument("--force", action="store_true",
                        help="Rebuild even if a manifest already exists")
    parser.add_argument("--scan-only", action="store_true",
                        help="Report folder mapping and exit without writing")
    args = parser.parse_args()

    cfg = Config.load(args.config)
    taxonomy = Taxonomy.load(args.taxonomy)

    setup_logging(log_file=cfg.run_dir / "prepare.log")

    log.info("Experiment : %s", cfg.project.experiment_name)
    log.info("Raw data   : %s", Path(cfg.paths.raw_dir).resolve())
    log.info("Classes    : %d enabled", taxonomy.num_classes)
    log.info("Crops      : %s",
             ", ".join(c for c, v in taxonomy.crops.items()
                       if v.get("enabled", True)))

    if args.scan_only:
        manifest = scan.scan_all(cfg, taxonomy)
        summary = scan.summarise(manifest)
        print()
        print(summary.to_string(index=False))
        print()
        log.info("Scan complete. Fix any unmapped folders above, then run "
                 "without --scan-only.")
        return 0

    prepare(cfg, taxonomy, force=args.force)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
