"""Split the manifest into train / val / test_lab / test_field.

The split is where most student projects quietly break. Three rules are
enforced here:

1. **Group-aware.** Splits are made over ``group_id``, never over individual
   rows, so near-duplicates cannot straddle the boundary.

2. **Lab and field tested separately.** ``test_field`` is the only split whose
   numbers belong in the README. ``test_lab`` exists purely so the lab->field
   gap can be quantified and reported honestly.

3. **Field data still trains.** Only ``field_test_fraction`` of field images is
   locked away; the rest goes into training, because training on field data is
   precisely what closes the gap.
"""

from __future__ import annotations

from typing import Dict

import numpy as np
import pandas as pd

from src.config import Config
from src.utils.logging import get_logger

log = get_logger(__name__)

SPLITS = ("train", "val", "test_lab", "test_field")


def _split_groups(groups: np.ndarray, fractions: Dict[str, float],
                  rng: np.random.Generator) -> Dict[str, set]:
    """Partition an array of group ids according to the given fractions."""
    groups = np.unique(groups)
    rng.shuffle(groups)

    out: Dict[str, set] = {}
    start = 0
    total = len(groups)
    keys = list(fractions)
    for i, key in enumerate(keys):
        if i == len(keys) - 1:
            out[key] = set(groups[start:])
        else:
            end = start + int(round(fractions[key] * total))
            out[key] = set(groups[start:end])
            start = end
    return out


def cap_lab_images(manifest: pd.DataFrame, cap: int,
                   rng: np.random.Generator) -> pd.DataFrame:
    """Cap LAB images per class.

    PlantVillage class sizes range from ~150 to 5000+. Left uncapped, the loss
    is dominated by whichever class happens to be biggest and the model
    collapses to predicting tomato. Field images are never capped -- they are
    scarce and precious.
    """
    lab = manifest[manifest["background"] == "lab"]
    field = manifest[manifest["background"] == "field"]

    kept = []
    for class_name, chunk in lab.groupby("class_name", sort=False):
        if len(chunk) <= cap:
            kept.append(chunk)
            continue
        # Sample whole groups so duplicates stay together.
        gids = chunk["group_id"].unique()
        rng.shuffle(gids)
        selected, count = [], 0
        for gid in gids:
            rows = chunk[chunk["group_id"] == gid]
            if count + len(rows) > cap and selected:
                break
            selected.append(rows)
            count += len(rows)
        kept.append(pd.concat(selected))
        log.info("  capped %-34s %5d -> %5d", class_name, len(chunk), count)

    result = pd.concat(kept + [field], ignore_index=True)
    log.info("Lab cap applied: %d -> %d images", len(manifest), len(result))
    return result


def drop_small_classes(manifest: pd.DataFrame, minimum: int) -> pd.DataFrame:
    """Remove classes too small to evaluate honestly."""
    counts = manifest["class_name"].value_counts()
    too_small = counts[counts < minimum]
    if len(too_small):
        for class_name, n in too_small.items():
            log.warning("Dropping class %-34s -- only %d images (min %d)",
                        class_name, n, minimum)
        manifest = manifest[~manifest["class_name"].isin(too_small.index)]
    return manifest.reset_index(drop=True)


def assign_splits(manifest: pd.DataFrame, cfg: Config) -> pd.DataFrame:
    """Attach a ``split`` column to every row."""
    rng = np.random.default_rng(cfg.project.seed)
    manifest = manifest.copy()
    manifest["split"] = pd.NA

    d = cfg.data

    for class_name, chunk in manifest.groupby("class_name", sort=False):
        lab = chunk[chunk["background"] == "lab"]
        field = chunk[chunk["background"] == "field"]

        # --- lab images: train / val / test_lab ---
        if len(lab):
            fractions = {
                "test_lab": d.lab_test_fraction,
                "val": d.val_fraction,
                "train": 1.0 - d.lab_test_fraction - d.val_fraction,
            }
            assignment = _split_groups(lab["group_id"].to_numpy(), fractions, rng)
            for split, gids in assignment.items():
                mask = (manifest["class_name"] == class_name) & \
                       (manifest["background"] == "lab") & \
                       (manifest["group_id"].isin(gids))
                manifest.loc[mask, "split"] = split

        # --- field images: train / val / test_field ---
        if len(field):
            fractions = {
                "test_field": d.field_test_fraction,
                "val": d.val_fraction,
                "train": 1.0 - d.field_test_fraction - d.val_fraction,
            }
            assignment = _split_groups(field["group_id"].to_numpy(), fractions, rng)
            for split, gids in assignment.items():
                mask = (manifest["class_name"] == class_name) & \
                       (manifest["background"] == "field") & \
                       (manifest["group_id"].isin(gids))
                manifest.loc[mask, "split"] = split

    unassigned = manifest["split"].isna().sum()
    if unassigned:
        log.warning("%d rows unassigned -- forcing to train", unassigned)
        manifest["split"] = manifest["split"].fillna("train")

    _verify_no_leakage(manifest)
    return manifest


def _verify_no_leakage(manifest: pd.DataFrame) -> None:
    """Assert that no group_id appears in more than one split.

    This runs on every prepare. If it ever fails, every accuracy number the
    project has produced is invalid -- so it is an assertion, not a warning.
    """
    per_group = manifest.groupby("group_id")["split"].nunique()
    offenders = per_group[per_group > 1]
    if len(offenders):
        raise AssertionError(
            f"Split leakage: {len(offenders)} group(s) appear in multiple "
            f"splits. Refusing to continue -- results would be invalid."
        )
    log.info("Leakage check passed: no duplicate group spans two splits.")


def split_summary(manifest: pd.DataFrame) -> pd.DataFrame:
    table = (
        manifest
        .pivot_table(index="class_name", columns="split", values="path",
                     aggfunc="count", fill_value=0)
        .rename_axis(columns=None)
        .reset_index()
    )
    for split in SPLITS:
        if split not in table.columns:
            table[split] = 0
    cols = ["class_name", *SPLITS]
    table = table[cols]
    table["total"] = table[list(SPLITS)].sum(axis=1)
    return table.sort_values("class_name").reset_index(drop=True)
