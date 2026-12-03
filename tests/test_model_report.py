"""Tests for the app-facing model report.

The failure modes worth catching: a number shown under the wrong split tag,
a missing measurement turned into a zero, and the two rejection classes merged
into one field-tagged figure.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from src.export.report import build_model_report, write_model_report  # noqa: E402


def _evaluation() -> dict:
    return {
        "test_lab": {
            "metrics": {"accuracy": 0.94, "n": 1515, "otherplant_recall": 0.99},
            "per_crop": [
                {"crop": "_none", "n": 120, "accuracy": 0.99},
                {"crop": "tomato", "n": 796, "accuracy": 0.92},
            ],
            "per_class": [
                {"class_name": "other_plant", "support": 120},
                {"class_name": "not_a_leaf", "support": 0},
            ],
        },
        "test_field": {
            "metrics": {"accuracy": 0.83, "n": 1189, "notleaf_recall": 0.99,
                        "rejection_recall": 0.99},
            "per_crop": [
                {"crop": "_none", "n": 360, "accuracy": 0.99},
                {"crop": "rice", "n": 452, "accuracy": 0.94},
                {"crop": "tomato", "n": 205, "accuracy": 0.45},
            ],
            "per_class": [
                {"class_name": "not_a_leaf", "support": 360},
                {"class_name": "other_plant", "support": 0},
            ],
        },
        "lab_field_gap": 0.11,
    }


def _build(evaluation: dict) -> dict:
    return build_model_report(evaluation, experiment="exp", variant="int8", image_size=224)


def test_each_number_stays_under_its_own_split():
    report = _build(_evaluation())
    assert report["test_field"]["accuracy"] == 0.83
    assert report["test_lab"]["accuracy"] == 0.94
    assert report["lab_field_gap"] == 0.11
    assert [c["crop"] for c in report["test_field"]["per_crop"]] == ["rice", "tomato"]
    assert [c["crop"] for c in report["test_lab"]["per_crop"]] == ["tomato"]


def test_rejection_classes_are_never_merged():
    """other_plant has no field samples, so no field figure may exist for it."""
    report = _build(_evaluation())
    assert set(report["test_field"]["rejection"]) == {"not_a_leaf"}
    assert set(report["test_lab"]["rejection"]) == {"other_plant"}
    assert report["test_field"]["rejection"]["not_a_leaf"] == {"recall": 0.99, "n": 360}
    assert "rejection_recall" not in json.dumps(report)


def test_missing_measurements_are_omitted_not_zeroed():
    evaluation = _evaluation()
    del evaluation["test_lab"]
    del evaluation["lab_field_gap"]
    report = _build(evaluation)
    assert "test_lab" not in report
    assert "lab_field_gap" not in report


def test_pseudo_crop_for_rejections_is_not_a_crop_row():
    report = _build(_evaluation())
    crops = {c["crop"] for s in ("test_field", "test_lab") for c in report[s]["per_crop"]}
    assert "_none" not in crops


def test_write_skips_when_evaluate_never_ran(tmp_path):
    assert write_model_report(tmp_path / "missing.json", tmp_path / "out.json",
                              experiment="exp", variant="int8", image_size=224) is None
    assert not (tmp_path / "out.json").exists()
