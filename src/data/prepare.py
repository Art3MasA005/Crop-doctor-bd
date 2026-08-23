"""Orchestrates the full data preparation stage.

    scan  ->  drop augmented copies  ->  hash & group  ->  cap  ->
    drop small classes  ->  split  ->  verify  ->  write manifest

Every intermediate decision is logged and the summary tables are written to
disk, so the resulting manifest can be defended line by line.
"""

from __future__ import annotations

from pathlib import Path

import numpy as np
import pandas as pd

from src.config import Config, Taxonomy
from src.data import dedupe, scan, split as split_mod
from src.utils.logging import get_logger, section

log = get_logger(__name__)


def prepare(cfg: Config, taxonomy: Taxonomy, force: bool = False) -> pd.DataFrame:
    manifest_path = Path(cfg.paths.manifest)

    if manifest_path.exists() and not force:
        log.info("Manifest already exists at %s (use --force to rebuild)",
                 manifest_path)
        return pd.read_csv(manifest_path)

    rng = np.random.default_rng(cfg.project.seed)
    processed = Path(cfg.paths.processed_dir)
    processed.mkdir(parents=True, exist_ok=True)

    # ---------------------------------------------------------------- scan --
    section(log, "1/6  scanning raw datasets")
    manifest = scan.scan_all(cfg, taxonomy)
    log.info("Scanned %d images across %d classes from %d sources",
             len(manifest), manifest["class_name"].nunique(),
             manifest["source"].nunique())

    raw_summary = scan.summarise(manifest)
    raw_summary.to_csv(processed / "summary_raw.csv", index=False)
    _log_table(raw_summary, "Raw counts by class")

    # ------------------------------------------------------------- dedupe --
    section(log, "2/6  deduplication")
    if cfg.data.dedupe.enabled:
        manifest = dedupe.drop_augmented_copies(
            manifest, cfg.data.dedupe.augmented_patterns)
        manifest = dedupe.assign_groups(
            manifest,
            hash_size=cfg.data.dedupe.hash_size,
            threshold=cfg.data.dedupe.threshold,
            max_fuzzy_groups=cfg.data.dedupe.max_fuzzy_groups,
        )
        manifest = dedupe.drop_label_conflicts(manifest)
    else:
        log.warning("Deduplication DISABLED -- accuracy numbers will be "
                    "optimistic and should not be published.")
        manifest["group_id"] = np.arange(len(manifest))

    # ----------------------------------------------------------------- cap --
    section(log, "3/6  balancing")
    manifest = split_mod.cap_lab_images(
        manifest, cfg.data.max_lab_images_per_class, rng)

    # -------------------------------------------------------- drop classes --
    section(log, "4/6  minimum class size filter")
    manifest = split_mod.drop_small_classes(manifest, cfg.data.min_images_per_class)

    surviving = sorted(manifest["class_name"].unique())
    log.info("%d classes survive: ", len(surviving))
    for name in surviving:
        log.info("    %s", name)

    # Reindex labels so class_index is contiguous after any drops.
    remap = {name: i for i, name in enumerate(surviving)}
    manifest["class_index"] = manifest["class_name"].map(remap)

    # --------------------------------------------------------------- split --
    section(log, "5/6  splitting")
    manifest = split_mod.assign_splits(manifest, cfg)

    summary = split_mod.split_summary(manifest)
    summary.to_csv(processed / "summary_splits.csv", index=False)
    _log_table(summary, "Split sizes by class")

    # --------------------------------------------------------------- write --
    section(log, "6/6  writing manifest")
    manifest_path.parent.mkdir(parents=True, exist_ok=True)
    manifest.to_csv(manifest_path, index=False)
    log.info("Manifest written: %s (%d rows)", manifest_path, len(manifest))

    # Persist the exact label order the model will use.
    labels_path = processed / "labels.json"
    _write_labels(manifest, taxonomy, labels_path)
    log.info("Labels written: %s", labels_path)

    _log_headline(manifest)
    return manifest


# --------------------------------------------------------------------------- #
def _write_labels(manifest: pd.DataFrame, taxonomy: Taxonomy,
                  path: Path) -> None:
    import json

    ordered = (manifest[["class_index", "class_name", "crop"]]
               .drop_duplicates()
               .sort_values("class_index"))

    payload = {
        "version": 1,
        "num_classes": int(len(ordered)),
        "classes": [
            {
                "index": int(row.class_index),
                "name": row.class_name,
                "crop": row.crop,
                "bn_name": taxonomy.classes[row.class_name].bn_name
                if row.class_name in taxonomy.classes else row.class_name,
            }
            for row in ordered.itertuples()
        ],
    }
    path.write_text(json.dumps(payload, ensure_ascii=False, indent=2),
                    encoding="utf-8")


def _log_table(df: pd.DataFrame, title: str) -> None:
    log.info("")
    log.info("%s", title)
    for line in df.to_string(index=False).splitlines():
        log.info("  %s", line)
    log.info("")


def _log_headline(manifest: pd.DataFrame) -> None:
    section(log, "dataset ready")
    for split in split_mod.SPLITS:
        rows = manifest[manifest["split"] == split]
        if rows.empty:
            continue
        lab = int((rows["background"] == "lab").sum())
        field = int((rows["background"] == "field").sum())
        log.info("%-12s %6d images  (lab %5d | field %5d)",
                 split, len(rows), lab, field)
    log.info("")
    log.info("Reminder: only test_field numbers belong in the README.")
