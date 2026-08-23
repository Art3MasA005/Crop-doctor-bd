"""Tests for the parts where a silent bug would invalidate every result.

Priority here is not coverage — it is the two things that would make the
published accuracy a lie: wrong folder→class mapping, and split leakage.
"""

from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
import pandas as pd
import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from src.config import Config, SourceSpec, Taxonomy       # noqa: E402
from src.data.matcher import TaxonomyMatcher, normalise   # noqa: E402
from src.data.split import _verify_no_leakage, assign_splits  # noqa: E402

REPO = Path(__file__).resolve().parents[1]


# --------------------------------------------------------------------------- #
# Normalisation
# --------------------------------------------------------------------------- #
@pytest.mark.parametrize("raw,expected", [
    ("Corn_(maize)___Common_rust_", "cornmaizecommonrust"),
    ("Tomato leaf late blight", "tomatoleaflateblight"),
    ("Bacterial   Leaf-Blight", "bacterialleafblight"),
    ("BrownSpot", "brownspot"),
])
def test_normalise(raw, expected):
    assert normalise(raw) == expected


def test_normalise_makes_naming_styles_equivalent():
    """The whole point: three datasets, three styles, one key."""
    assert (normalise("Potato___Late_blight")
            == normalise("Potato Late Blight")
            == normalise("potato-late-blight"))


# --------------------------------------------------------------------------- #
# Matcher
# --------------------------------------------------------------------------- #
@pytest.fixture(scope="module")
def taxonomy() -> Taxonomy:
    return Taxonomy.load(REPO / "configs" / "taxonomy.yaml")


@pytest.fixture(scope="module")
def matcher(taxonomy) -> TaxonomyMatcher:
    return TaxonomyMatcher(taxonomy)


def test_plantvillage_folders_map(matcher):
    source = SourceSpec(name="plantvillage", root="plantvillage", background="lab")
    cases = {
        "Potato___Late_blight": "potato___late_blight",
        "Tomato___Septoria_leaf_spot": "tomato___septoria_leaf_spot",
        "Corn_(maize)___Common_rust_": "corn___common_rust",
    }
    for folder, expected in cases.items():
        result = matcher.match(folder, source)
        assert result.ok, f"{folder} failed to map"
        assert result.class_name == expected


def test_crop_hint_resolves_bare_folder_names(matcher):
    """RiceLeafBD names folders 'Brown Spot' with no crop prefix."""
    source = SourceSpec(name="riceleafbd", root="riceleafbd",
                        background="field", crop_hint="rice",
                        restrict_to_crop="rice")
    result = matcher.match("Brown Spot", source)
    assert result.ok
    assert result.class_name == "rice___brown_spot"


def test_ambiguous_healthy_resolves_by_crop_hint(matcher):
    """'healthy' alone is ambiguous — the hint must disambiguate it."""
    source = SourceSpec(name="riceleafbd", root="riceleafbd",
                        background="field", crop_hint="rice",
                        restrict_to_crop="rice")
    result = matcher.match("Healthy Rice Leaf", source)
    assert result.class_name == "rice___healthy"


def test_force_class_overrides_everything(matcher):
    source = SourceSpec(name="negatives", root="negatives",
                        background="field", force_class="not_a_leaf")
    assert matcher.match("whatever_folder", source).class_name == "not_a_leaf"


def test_unmapped_folder_is_not_guessed(matcher):
    """The core safety property: never silently assign a class."""
    source = SourceSpec(name="plantvillage", root="plantvillage", background="lab")
    result = matcher.match("Strawberry___Leaf_scorch", source)
    assert not result.ok
    assert result.class_name is None


def test_both_rejection_classes_exist(taxonomy):
    """not_a_leaf and other_plant are different failure modes, kept separate."""
    assert "not_a_leaf" in taxonomy.class_names
    assert "other_plant" in taxonomy.class_names


def test_other_plants_source_forces_its_class(matcher):
    """Whatever the folder is called, unused PlantVillage crops become
    other_plant -- otherwise the model is forced to diagnose them."""
    source = SourceSpec(name="other_plants", root="other_plants",
                        background="lab", force_class="other_plant")
    for folder in ("Apple___Apple_scab", "Strawberry___healthy", "Squash_x"):
        assert matcher.match(folder, source).class_name == "other_plant"


def test_taxonomy_has_twenty_enabled_classes(taxonomy):
    assert taxonomy.num_classes == 20


def test_disabled_crop_is_excluded(taxonomy):
    """Eggplant is disabled in taxonomy.yaml, so its classes must not exist."""
    assert not any(name.startswith("eggplant") for name in taxonomy.class_names)


def test_restrict_to_crop_rejects_foreign_classes(matcher):
    source = SourceSpec(name="riceleafbd", root="riceleafbd",
                        background="field", crop_hint="rice",
                        restrict_to_crop="rice")
    result = matcher.match("Potato___Late_blight", source)
    assert not result.ok


# --------------------------------------------------------------------------- #
# Splitting
# --------------------------------------------------------------------------- #
def _fake_manifest(n_per_class: int = 60, n_classes: int = 4) -> pd.DataFrame:
    rows = []
    gid = 0
    for c in range(n_classes):
        for i in range(n_per_class):
            background = "lab" if i % 2 == 0 else "field"
            rows.append({
                "path": f"/fake/{c}_{i}.jpg",
                "class_name": f"class_{c}",
                "class_index": c,
                "crop": "rice",
                "source": "fake",
                "background": background,
                "folder": f"class_{c}",
                "group_id": gid,
            })
            gid += 1
    return pd.DataFrame(rows)


def test_splits_are_all_populated():
    cfg = Config.load(REPO / "configs" / "config.yaml")
    manifest = assign_splits(_fake_manifest(), cfg)
    for split in ("train", "val", "test_lab", "test_field"):
        assert (manifest["split"] == split).sum() > 0, f"{split} is empty"


def test_no_group_spans_two_splits():
    cfg = Config.load(REPO / "configs" / "config.yaml")
    manifest = assign_splits(_fake_manifest(), cfg)
    per_group = manifest.groupby("group_id")["split"].nunique()
    assert (per_group == 1).all()


def test_leakage_assertion_actually_fires():
    """If this test ever passes silently, the safety net is broken."""
    bad = _fake_manifest(n_per_class=4, n_classes=1)
    bad["group_id"] = 0                        # every row shares one group
    bad["split"] = ["train", "test_field", "train", "val"]
    with pytest.raises(AssertionError, match="leakage"):
        _verify_no_leakage(bad)


def test_field_test_set_contains_only_field_images():
    cfg = Config.load(REPO / "configs" / "config.yaml")
    manifest = assign_splits(_fake_manifest(), cfg)
    field_test = manifest[manifest["split"] == "test_field"]
    assert (field_test["background"] == "field").all()


def test_lab_test_set_contains_only_lab_images():
    cfg = Config.load(REPO / "configs" / "config.yaml")
    manifest = assign_splits(_fake_manifest(), cfg)
    lab_test = manifest[manifest["split"] == "test_lab"]
    assert (lab_test["background"] == "lab").all()


def test_splits_are_deterministic_for_a_fixed_seed():
    cfg = Config.load(REPO / "configs" / "config.yaml")
    a = assign_splits(_fake_manifest(), cfg)["split"].tolist()
    b = assign_splits(_fake_manifest(), cfg)["split"].tolist()
    assert a == b


# --------------------------------------------------------------------------- #
# Config
# --------------------------------------------------------------------------- #
def test_config_loads_and_nests_correctly():
    cfg = Config.load(REPO / "configs" / "config.yaml")
    assert cfg.data.image_size == 224
    assert cfg.training.stage2.lr < cfg.training.stage1.lr
    assert cfg.data.dedupe.enabled is True


def test_config_fingerprint_is_stable():
    cfg = Config.load(REPO / "configs" / "config.yaml")
    assert cfg.fingerprint() == Config.load(REPO / "configs" / "config.yaml").fingerprint()


def test_config_fingerprint_changes_with_content():
    cfg = Config.load(REPO / "configs" / "config.yaml")
    before = cfg.fingerprint()
    # Must differ from whatever the config currently holds -- hardcoding a
    # backbone name silently passes as a no-op the moment config.yaml adopts
    # that same value, which is exactly how this test started failing.
    cfg.model.backbone = ("mobilenetv3_small"
                          if cfg.model.backbone != "mobilenetv3_small"
                          else "efficientnetv2b0")
    assert cfg.fingerprint() != before


# --------------------------------------------------------------------------- #
# Cross-class duplicate labels
#
# The failure this guards against: the identical photo filed under two disease
# folders. RiceLeafBD ships 22 such pairs (bacterial_leaf_blight vs tungro),
# PlantDoc 17. Because assign_groups matches exact hashes globally, both copies
# share a group_id; assign_splits then assigns that group once per class and
# lands it in two splits, tripping the leakage assertion. Dropping both copies
# is the only honest fix -- we cannot know which label is correct.
# --------------------------------------------------------------------------- #
def _conflict_frame():
    return pd.DataFrame({
        "path": ["a.jpg", "a_copy.jpg", "b.jpg", "c.jpg"],
        "class_name": ["rice___tungro", "rice___bacterial_leaf_blight",
                       "rice___tungro", "rice___brown_spot"],
        "background": ["field"] * 4,
        # a.jpg and a_copy.jpg are byte-identical -> same group
        "group_id": [7, 7, 8, 9],
    })


def test_drop_label_conflicts_removes_both_copies():
    from src.data.dedupe import drop_label_conflicts
    out = drop_label_conflicts(_conflict_frame())
    # Neither copy may survive -- keeping either injects a known-wrong label.
    assert "a.jpg" not in set(out["path"])
    assert "a_copy.jpg" not in set(out["path"])
    assert set(out["path"]) == {"b.jpg", "c.jpg"}


def test_drop_label_conflicts_keeps_same_class_duplicates():
    from src.data.dedupe import drop_label_conflicts
    # A duplicate within ONE class is fine: grouping already keeps it on one
    # side of the split. It must not be dropped.
    df = _conflict_frame()
    df.loc[1, "class_name"] = "rice___tungro"
    out = drop_label_conflicts(df)
    assert len(out) == 4


def test_conflicting_labels_would_otherwise_leak():
    """Without the drop, a class-spanning group lands in two splits."""
    from src.data.dedupe import drop_label_conflicts
    df = _conflict_frame()
    # Simulate assign_splits' per-class loop assigning group 7 twice.
    df["split"] = ["train", "test_field", "train", "train"]
    with pytest.raises(AssertionError):
        _verify_no_leakage(df)
    cleaned = drop_label_conflicts(df)
    _verify_no_leakage(cleaned)   # must not raise


# --------------------------------------------------------------------------- #
# Domain-balanced sample weights
#
# The failure this guards against: class weights alone equalise across classes
# but say nothing about lab-vs-field WITHIN a class. The train split is 84% lab
# (15.6:1 inside tomato), so the loss optimises for the domain the app never
# sees -- measured as 0.909 field accuracy on rice (100% field training data)
# against 0.28-0.45 on the lab-trained crops.
# --------------------------------------------------------------------------- #
def _domain_frame():
    # One class, deliberately lopsided: 8 lab rows against 2 field rows.
    return pd.DataFrame({
        "class_index": [0] * 10,
        "background": ["lab"] * 8 + ["field"] * 2,
    })


def test_field_weight_shifts_loss_mass_toward_field():
    from src.data.pipeline import _row_weights
    df = _domain_frame()
    cw = {0: 1.0}
    base = _row_weights(df, cw, field_weight=1.0)
    tilted = _row_weights(df, cw, field_weight=5.0)

    is_field = (df["background"] == "field").to_numpy()
    assert base[is_field].sum() / base.sum() == pytest.approx(0.2)
    # 2 field rows at 5x vs 8 lab rows at 1x -> 10/18 of the loss mass.
    assert tilted[is_field].sum() / tilted.sum() == pytest.approx(10 / 18)


def test_field_weight_preserves_mean_so_lr_is_unchanged():
    """Renormalisation matters: otherwise raising field_weight silently
    rescales gradients, and the run is no longer comparable to the baseline."""
    from src.data.pipeline import _row_weights
    df = _domain_frame()
    for fw in (1.0, 3.0, 5.0, 20.0):
        assert _row_weights(df, {0: 1.0}, fw).mean() == pytest.approx(1.0)


def test_field_weight_one_is_a_no_op():
    from src.data.pipeline import _row_weights
    df = _domain_frame()
    w = _row_weights(df, {0: 1.0}, field_weight=1.0)
    assert w == pytest.approx(np.ones(10))
