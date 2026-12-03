"""Distil the evaluation report into the numbers the app's Reliability screen shows.

The app must never hardcode an accuracy figure (invariant 5 says every figure
carries its split). So `make bundle` writes `model_report.json` beside the
model, keyed by split name, and the app reads the split label from the key it
looked the number up under. A metric the evaluation did not produce is
omitted, never zero-filled: the app shows "Not measured yet" for a missing key,
and a fabricated 0.0 would read as "measured, and terrible".

The two rejection classes stay separate here (invariant 6). In particular,
`other_plant` is only present in `test_lab` -- its field rejection rate is
unmeasured -- so it is reported under `test_lab` and nowhere else. Folding it
into a single "rejection recall" next to a `test_field` tag would claim a field
measurement that does not exist.
"""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any, Dict, List, Optional

SCHEMA_VERSION = 1

_SPLITS = ("test_field", "test_lab")

# Per-class metric key written by `evaluate.rejection_metrics`, by class name.
_REJECTION_KEYS = {"not_a_leaf": "notleaf_recall", "other_plant": "otherplant_recall"}

# `per_crop` groups the two rejection classes under this pseudo-crop.
_NO_CROP = "_none"


def build_model_report(evaluation: Dict[str, Any], *, experiment: str,
                       variant: str, image_size: int) -> Dict[str, Any]:
    """Return the app-facing report. Pure, so it is testable without TF."""
    report: Dict[str, Any] = {
        "schema_version": SCHEMA_VERSION,
        "experiment": experiment,
        "model": {"variant": variant, "image_size": image_size},
    }
    for split in _SPLITS:
        section = _split_section(evaluation.get(split))
        if section:
            report[split] = section
    gap = evaluation.get("lab_field_gap")
    if gap is not None:
        report["lab_field_gap"] = float(gap)
    return report


def write_model_report(evaluation_path: Path, target: Path, *, experiment: str,
                       variant: str, image_size: int) -> Optional[Path]:
    """Write `model_report.json`; skip (return None) if evaluate never ran."""
    if not evaluation_path.exists():
        return None
    evaluation = json.loads(evaluation_path.read_text(encoding="utf-8"))
    report = build_model_report(evaluation, experiment=experiment,
                                variant=variant, image_size=image_size)
    target.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    return target


def _split_section(split: Optional[Dict[str, Any]]) -> Dict[str, Any]:
    if not split:
        return {}
    metrics = split.get("metrics", {})
    section: Dict[str, Any] = {}
    if "accuracy" in metrics:
        section["accuracy"] = float(metrics["accuracy"])
        section["n"] = int(metrics["n"])
    crops = _crop_rows(split.get("per_crop", []))
    if crops:
        section["per_crop"] = crops
    rejection = _rejection_rows(metrics, split.get("per_class", []))
    if rejection:
        section["rejection"] = rejection
    return section


def _crop_rows(per_crop: List[Dict[str, Any]]) -> List[Dict[str, Any]]:
    return [
        {"crop": row["crop"], "accuracy": float(row["accuracy"]), "n": int(row["n"])}
        for row in per_crop
        if row.get("crop") != _NO_CROP and int(row.get("n", 0)) > 0
    ]


def _rejection_rows(metrics: Dict[str, Any],
                    per_class: List[Dict[str, Any]]) -> Dict[str, Any]:
    support = {row["class_name"]: int(row.get("support", 0)) for row in per_class}
    rows: Dict[str, Any] = {}
    for class_name, key in _REJECTION_KEYS.items():
        n = support.get(class_name, 0)
        if key in metrics and n > 0:
            rows[class_name] = {"recall": float(metrics[key]), "n": n}
    return rows
