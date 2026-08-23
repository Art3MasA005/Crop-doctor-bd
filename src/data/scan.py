"""Walk the raw dataset directories and build a manifest.

The manifest is a single CSV that every downstream stage reads. Images are
never copied or moved -- the manifest just points at them. That keeps disk
usage flat and makes it cheap to re-split without re-preparing anything.

Columns
-------
path              absolute path to the image
class_name        canonical class
class_index       integer label
crop              rice | potato | tomato | corn | eggplant | _none
source            plantvillage | plantdoc | riceleafbd | negatives | ...
background        lab | field
folder            original folder name (kept for auditing)
"""

from __future__ import annotations

from pathlib import Path
from typing import Dict, List

import pandas as pd

from src.config import Config, SourceSpec, Taxonomy
from src.data.matcher import MatchResult, TaxonomyMatcher, format_unmapped_report
from src.utils.logging import get_logger

log = get_logger(__name__)

IMAGE_EXTENSIONS = {".jpg", ".jpeg", ".png", ".bmp", ".webp", ".JPG", ".JPEG", ".PNG"}

MANIFEST_COLUMNS = [
    "path", "class_name", "class_index", "crop",
    "source", "background", "folder",
]


def _iter_class_dirs(root: Path) -> Dict[str, List[Path]]:
    """Find class directories, tolerating an extra train/test nesting level.

    Handles both layouts seen in the wild:
        root/ClassName/*.jpg
        root/train/ClassName/*.jpg  +  root/test/ClassName/*.jpg
    """
    buckets: Dict[str, List[Path]] = {}

    def collect(directory: Path) -> None:
        for child in sorted(directory.iterdir()):
            if not child.is_dir():
                continue
            images = [p for p in child.rglob("*") if p.suffix in IMAGE_EXTENSIONS]
            if images:
                buckets.setdefault(child.name, []).extend(images)

    # Datasets that split at the top level into train/test/valid.
    split_names = {"train", "test", "val", "valid", "validation"}
    top_level = [d for d in root.iterdir() if d.is_dir()]
    if top_level and all(d.name.lower() in split_names for d in top_level):
        for split_dir in top_level:
            collect(split_dir)
    else:
        collect(root)

    return buckets


def scan_source(source: SourceSpec, cfg: Config, taxonomy: Taxonomy,
                matcher: TaxonomyMatcher) -> tuple[pd.DataFrame, List[MatchResult]]:
    """Scan one source dataset into manifest rows."""
    root = Path(cfg.paths.raw_dir) / source.root

    if not root.exists():
        log.warning("Source '%s' not found at %s -- skipping. "
                    "See docs/DATASETS.md for the download link.",
                    source.name, root)
        return pd.DataFrame(columns=MANIFEST_COLUMNS), []

    buckets = _iter_class_dirs(root)
    if not buckets:
        log.warning("Source '%s' contains no class directories under %s",
                    source.name, root)
        return pd.DataFrame(columns=MANIFEST_COLUMNS), []

    rows: List[dict] = []
    results: List[MatchResult] = []

    for folder, images in sorted(buckets.items()):
        result = matcher.match(folder, source)
        results.append(result)
        if not result.ok:
            continue

        class_name = result.class_name
        for image_path in images:
            rows.append({
                "path": str(image_path.resolve()),
                "class_name": class_name,
                "class_index": taxonomy.index_of(class_name),
                "crop": taxonomy.crop_of(class_name),
                "source": source.name,
                "background": source.background,
                "folder": folder,
            })

        log.info("  %-46s -> %-34s (%5d images)",
                 folder[:46], class_name, len(images))

    df = pd.DataFrame(rows, columns=MANIFEST_COLUMNS)
    return df, results


def scan_all(cfg: Config, taxonomy: Taxonomy) -> pd.DataFrame:
    """Scan every enabled source into one manifest."""
    matcher = TaxonomyMatcher(taxonomy)
    frames: List[pd.DataFrame] = []
    reports: List[str] = []

    for source in taxonomy.enabled_sources:
        log.info("Scanning source: %s (%s background)", source.name, source.background)
        df, results = scan_source(source, cfg, taxonomy, matcher)
        if not df.empty:
            frames.append(df)
        if results:
            reports.append(format_unmapped_report(results, source.name))

    if not frames:
        raise RuntimeError(
            "No images found in any source. Check paths.raw_dir in your config "
            "and that the datasets are unzipped. See docs/DATASETS.md."
        )

    manifest = pd.concat(frames, ignore_index=True)

    log.info("")
    log.info("Folder mapping report")
    for report in reports:
        for line in report.splitlines():
            log.info(line)
    log.info("")

    return manifest


def summarise(manifest: pd.DataFrame) -> pd.DataFrame:
    """Per-class lab/field counts -- the table you actually need to eyeball."""
    pivot = (
        manifest
        .pivot_table(index=["crop", "class_name"], columns="background",
                     values="path", aggfunc="count", fill_value=0)
        .rename_axis(columns=None)
        .reset_index()
    )
    for col in ("lab", "field"):
        if col not in pivot.columns:
            pivot[col] = 0
    pivot["total"] = pivot["lab"] + pivot["field"]
    return pivot.sort_values(["crop", "class_name"]).reset_index(drop=True)
