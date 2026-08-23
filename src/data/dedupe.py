"""Deduplication -- the step that decides whether your accuracy is real.

Two distinct leaks are handled here:

1. **Pre-augmented copies.** Several Mendeley rice sets ship 5000+ augmented
   images alongside the ~1700 originals. A rotated copy in train and the
   original in test is not a test.

2. **Near-duplicates.** PlantDoc is scraped from the internet, so the same
   photo appears at different resolutions, crops and compression levels.

Rather than deleting near-duplicates outright, images are assigned a
``group_id``. Splitting is then done *by group*, so every copy of an image
lands on the same side of the train/test boundary. This keeps data that is
still useful for training while making leakage structurally impossible.
"""

from __future__ import annotations

from pathlib import Path
from typing import Dict, List, Sequence

import numpy as np
import pandas as pd
from PIL import Image

from src.utils.logging import get_logger

log = get_logger(__name__)


# --------------------------------------------------------------------------- #
# Hashing
# --------------------------------------------------------------------------- #
def dhash(path: str, hash_size: int = 16) -> np.ndarray | None:
    """Difference hash -- robust to rescaling and mild compression.

    Returns a flat bool array of length hash_size*hash_size, or None if the
    file is unreadable (corrupt downloads are common; we drop them quietly).
    """
    try:
        with Image.open(path) as img:
            img = img.convert("L").resize((hash_size + 1, hash_size),
                                          Image.Resampling.LANCZOS)
            pixels = np.asarray(img, dtype=np.int16)
    except Exception:  # noqa: BLE001 -- any decode failure means "drop it"
        return None
    return (pixels[:, 1:] > pixels[:, :-1]).flatten()


def _pack(bits: np.ndarray) -> int:
    """Pack a bool array into a Python int for cheap XOR comparison."""
    return int("".join("1" if b else "0" for b in bits), 2)


def _hamming(a: int, b: int) -> int:
    return bin(a ^ b).count("1")


# --------------------------------------------------------------------------- #
# Augmented-copy filter
# --------------------------------------------------------------------------- #
def drop_augmented_copies(manifest: pd.DataFrame,
                          patterns: Sequence[str]) -> pd.DataFrame:
    """Remove files whose name or parent folder marks them as augmented."""
    if not patterns:
        return manifest

    lowered = [p.lower() for p in patterns]

    def is_augmented(path: str) -> bool:
        p = Path(path)
        haystack = f"{p.parent.name}/{p.stem}".lower()
        return any(pat in haystack for pat in lowered)

    mask = manifest["path"].map(is_augmented)
    dropped = int(mask.sum())
    if dropped:
        log.info("Dropped %d pre-augmented copies (%.1f%% of scanned images)",
                 dropped, 100 * dropped / len(manifest))
    return manifest.loc[~mask].reset_index(drop=True)


# --------------------------------------------------------------------------- #
# Grouping
# --------------------------------------------------------------------------- #
def drop_label_conflicts(manifest: pd.DataFrame) -> pd.DataFrame:
    """Drop images whose duplicate group carries more than one class label.

    Pass 1 of ``assign_groups`` matches exact hashes across the *whole*
    manifest, so a group spanning two classes means one identical photo is
    filed under two different diseases. This is real: RiceLeafBD ships 22 such
    pairs (the same leaf under both bacterial_leaf_blight and tungro, the
    duplicate carrying a "(1)" suffix), and PlantDoc ships 17.

    Both copies go, rather than picking one. We cannot know which label is
    correct, and keeping either injects a known-wrong label into whichever
    class it lands in -- for rice, blight and tungro carry different
    treatments, so a wrong label here becomes wrong advice to a farmer.

    This also removes the group_id collision that trips ``_verify_no_leakage``:
    ``assign_splits`` assigns per class, so a class-spanning group is assigned
    twice and lands in two splits.
    """
    per_group = manifest.groupby("group_id")["class_name"].nunique()
    conflicted = per_group[per_group > 1].index
    if not len(conflicted):
        log.info("No cross-class duplicate labels found.")
        return manifest

    mask = manifest["group_id"].isin(conflicted)
    for gid, chunk in manifest.loc[mask].groupby("group_id"):
        log.warning("Contradictory label, dropping %d copies: %s",
                    len(chunk), " vs ".join(sorted(chunk["class_name"].unique())))
    log.warning("Dropped %d image(s) in %d group(s) labelled as more than one "
                "class. These are source-data annotation errors, not a bug.",
                int(mask.sum()), len(conflicted))
    return manifest.loc[~mask].reset_index(drop=True)


def assign_groups(manifest: pd.DataFrame, hash_size: int = 16,
                  threshold: int = 6,
                  max_fuzzy_groups: int = 12000) -> pd.DataFrame:
    """Attach a ``group_id`` so near-duplicates never straddle a split.

    Complexity note: exact-hash buckets are resolved first (O(n)), then the
    fuzzy pass only compares within the same class (O(k^2) per class, and k is
    at most a few thousand). A global O(n^2) pass would be unusable at 16k+
    images; this stays under a minute on a 5700X.
    """
    log.info("Hashing %d images for deduplication...", len(manifest))

    hashes: List[int | None] = []
    for i, path in enumerate(manifest["path"], start=1):
        bits = dhash(path, hash_size)
        hashes.append(_pack(bits) if bits is not None else None)
        if i % 2000 == 0:
            log.info("  hashed %d/%d", i, len(manifest))

    manifest = manifest.copy()
    manifest["_hash"] = hashes

    unreadable = manifest["_hash"].isna().sum()
    if unreadable:
        log.warning("Dropped %d unreadable/corrupt image(s)", unreadable)
        manifest = manifest.dropna(subset=["_hash"]).reset_index(drop=True)

    # Pass 1: exact hash equality.
    manifest["group_id"] = manifest.groupby("_hash", sort=False).ngroup()

    # Pass 2: fuzzy merge within each class.
    if threshold > 0:
        parent: Dict[int, int] = {g: g for g in manifest["group_id"].unique()}

        def find(x: int) -> int:
            while parent[x] != x:
                parent[x] = parent[parent[x]]
                x = parent[x]
            return x

        def union(a: int, b: int) -> None:
            ra, rb = find(a), find(b)
            if ra != rb:
                parent[max(ra, rb)] = min(ra, rb)

        for class_name, chunk in manifest.groupby("class_name", sort=False):
            reps = chunk.drop_duplicates("group_id")[["group_id", "_hash"]]
            gids = reps["group_id"].to_numpy()
            hvals = reps["_hash"].to_numpy()
            n = len(gids)
            if n > max_fuzzy_groups:
                # Not merely slow: an unmerged near-duplicate pair can land on
                # both sides of a split, which inflates that class's accuracy.
                log.warning("Class %s has %d hash groups (> max_fuzzy_groups=%d) "
                            "-- SKIPPING fuzzy pass. Near-duplicates in this "
                            "class are NOT grouped and may straddle splits; its "
                            "accuracy should be treated as optimistic.",
                            class_name, n, max_fuzzy_groups)
                continue
            for i in range(n):
                for j in range(i + 1, n):
                    if _hamming(int(hvals[i]), int(hvals[j])) <= threshold:
                        union(int(gids[i]), int(gids[j]))

        manifest["group_id"] = manifest["group_id"].map(find)

    manifest = manifest.drop(columns=["_hash"])

    n_groups = manifest["group_id"].nunique()
    n_images = len(manifest)
    log.info("Deduplication: %d images -> %d distinct groups "
             "(%d duplicate/near-duplicate images identified)",
             n_images, n_groups, n_images - n_groups)

    return manifest.reset_index(drop=True)
