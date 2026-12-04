"""Typed configuration objects loaded from YAML.

Design note
-----------
Every stage reads a single ``Config``. Nothing reaches into raw dicts, so a
typo in a key name fails loudly at load time instead of silently taking a
default three hours into training.
"""

from __future__ import annotations

import hashlib
import json
from dataclasses import dataclass, field, asdict
from pathlib import Path
from typing import Any, Dict, List, Optional

import yaml


# --------------------------------------------------------------------------- #
# Sections
# --------------------------------------------------------------------------- #
@dataclass
class ProjectCfg:
    name: str = "crop-disease-detector"
    seed: int = 42
    runs_dir: str = "runs"
    experiment_name: str = "default"


@dataclass
class PathsCfg:
    raw_dir: str = "data/raw"
    processed_dir: str = "data/processed"
    manifest: str = "data/processed/manifest.csv"
    # Multi-GB tf.data cache of decoded images. Separate from processed_dir
    # because it must be able to live on a different filesystem: under WSL,
    # keeping it on a /mnt/... DrvFs mount is ~6x slower and exhausts memory.
    cache_dir: str = "data/processed/cache"


@dataclass
class HardwareCfg:
    mixed_precision: bool = True
    memory_growth: bool = True
    cache_to_disk: bool = True
    num_parallel_calls: int = -1


@dataclass
class DedupeCfg:
    enabled: bool = True
    hash_size: int = 16
    threshold: int = 6
    # Above this many hash groups in one class, the O(n^2) fuzzy pass is
    # skipped. Skipping it means near-duplicates in that class are never
    # grouped, so they can straddle a split and inflate its accuracy.
    max_fuzzy_groups: int = 12000
    augmented_patterns: List[str] = field(default_factory=list)


@dataclass
class DataCfg:
    image_size: int = 224
    batch_size: int = 64
    val_batch_size: int = 128
    # Images held in RAM for shuffling. At 224x224x3 uint8 each, 4096 costs
    # ~617MB -- 10% of a 6GB WSL VM, which is enough to push it into swap.
    shuffle_buffer: int = 4096
    max_lab_images_per_class: int = 1200
    min_images_per_class: int = 150
    field_test_fraction: float = 0.30
    lab_test_fraction: float = 0.10
    val_fraction: float = 0.10
    dedupe: DedupeCfg = field(default_factory=DedupeCfg)

    def __post_init__(self) -> None:
        if isinstance(self.dedupe, dict):
            self.dedupe = DedupeCfg(**self.dedupe)


@dataclass
class AugmentationCfg:
    rotation: float = 0.25
    zoom: float = 0.25
    translation: float = 0.15
    horizontal_flip: bool = True
    vertical_flip: bool = True
    brightness: float = 0.35
    contrast: List[float] = field(default_factory=lambda: [0.6, 1.5])
    saturation: List[float] = field(default_factory=lambda: [0.5, 1.6])
    hue: float = 0.06
    gaussian_noise_stddev: float = 0.03
    jpeg_quality: List[int] = field(default_factory=lambda: [45, 100])
    # Probability of applying the JPEG round trip. 1.0 reproduces the old
    # ungated behaviour; it is the most expensive op in the chain.
    jpeg_prob: float = 1.0
    motion_blur_prob: float = 0.25
    motion_blur_max_kernel: int = 9
    shadow_prob: float = 0.30
    random_erasing_prob: float = 0.20


@dataclass
class ModelCfg:
    backbone: str = "mobilenetv3_small"
    # "imagenet" for transfer learning, "none" for random init. Random init is
    # only useful for offline smoke tests -- from-scratch training on 16k images
    # will not converge to anything usable.
    weights: str = "imagenet"
    dropout: float = 0.3
    head_units: int = 0
    label_smoothing: float = 0.1
    l2: float = 0.0


@dataclass
class StageCfg:
    epochs: int = 10
    lr: float = 1e-3
    unfreeze_layers: int = 0
    # Overrides the default of keeping BatchNorm frozen in stage 2. See
    # models.factory.unfreeze_top -- worth trying because the lab->field shift
    # lives in normalisation statistics, but it is the less stable choice.
    unfreeze_batchnorm: bool = False


@dataclass
class TrainingCfg:
    stage1: StageCfg = field(default_factory=StageCfg)
    stage2: StageCfg = field(default_factory=StageCfg)
    early_stopping_patience: int = 8
    reduce_lr_patience: int = 4
    cosine_decay: bool = True
    use_class_weights: bool = True
    # Extra loss weight on FIELD images, applied on top of the class weights.
    # The train split is ~84% lab (15.6:1 within tomato), so without this the
    # loss is dominated by the one domain the app never sees. 1.0 disables it.
    field_weight: float = 1.0

    def __post_init__(self) -> None:
        if isinstance(self.stage1, dict):
            self.stage1 = StageCfg(**self.stage1)
        if isinstance(self.stage2, dict):
            self.stage2 = StageCfg(**self.stage2)


@dataclass
class ExportCfg:
    variants: List[str] = field(default_factory=lambda: ["float32", "float16", "int8"])
    representative_samples: int = 300
    int8_io: bool = True
    gradcam: bool = True


@dataclass
class EvaluationCfg:
    confidence_threshold: float = 0.60
    gradcam_samples: int = 24


# --------------------------------------------------------------------------- #
# Root
# --------------------------------------------------------------------------- #
@dataclass
class Config:
    project: ProjectCfg = field(default_factory=ProjectCfg)
    paths: PathsCfg = field(default_factory=PathsCfg)
    hardware: HardwareCfg = field(default_factory=HardwareCfg)
    data: DataCfg = field(default_factory=DataCfg)
    augmentation: AugmentationCfg = field(default_factory=AugmentationCfg)
    model: ModelCfg = field(default_factory=ModelCfg)
    training: TrainingCfg = field(default_factory=TrainingCfg)
    export: ExportCfg = field(default_factory=ExportCfg)
    evaluation: EvaluationCfg = field(default_factory=EvaluationCfg)

    # --------------------------------------------------------------------- #
    @classmethod
    def load(cls, path: str | Path) -> "Config":
        path = Path(path)
        if not path.exists():
            raise FileNotFoundError(f"Config not found: {path}")
        with path.open("r", encoding="utf-8") as fh:
            raw: Dict[str, Any] = yaml.safe_load(fh) or {}

        known = {f.name for f in cls.__dataclass_fields__.values()}
        unknown = set(raw) - known
        if unknown:
            raise ValueError(
                f"Unknown top-level config sections: {sorted(unknown)}. "
                f"Expected any of {sorted(known)}."
            )

        return cls(
            project=ProjectCfg(**raw.get("project", {})),
            paths=PathsCfg(**raw.get("paths", {})),
            hardware=HardwareCfg(**raw.get("hardware", {})),
            data=DataCfg(**raw.get("data", {})),
            augmentation=AugmentationCfg(**raw.get("augmentation", {})),
            model=ModelCfg(**raw.get("model", {})),
            training=TrainingCfg(**raw.get("training", {})),
            export=ExportCfg(**raw.get("export", {})),
            evaluation=EvaluationCfg(**raw.get("evaluation", {})),
        )

    # --------------------------------------------------------------------- #
    @property
    def run_dir(self) -> Path:
        return Path(self.project.runs_dir) / self.project.experiment_name

    def fingerprint(self) -> str:
        """Short stable hash of the config -- stamped into every run dir."""
        blob = json.dumps(asdict(self), sort_keys=True, default=str)
        return hashlib.sha256(blob.encode()).hexdigest()[:10]

    def save(self, path: str | Path) -> None:
        path = Path(path)
        path.parent.mkdir(parents=True, exist_ok=True)
        with path.open("w", encoding="utf-8") as fh:
            yaml.safe_dump(asdict(self), fh, sort_keys=False, allow_unicode=True)


# --------------------------------------------------------------------------- #
# Taxonomy
# --------------------------------------------------------------------------- #
@dataclass
class SourceSpec:
    name: str
    root: str
    background: str                      # "lab" | "field"
    enabled: bool = True
    crop_hint: Optional[str] = None
    restrict_to_crop: Optional[str] = None
    force_class: Optional[str] = None
    url: str = ""
    notes: str = ""


@dataclass
class ClassSpec:
    name: str
    crop: str
    bn_name: str
    aliases: List[str] = field(default_factory=list)


class Taxonomy:
    """Canonical class list plus the alias table used to map source folders."""

    def __init__(self, classes: Dict[str, ClassSpec],
                 sources: Dict[str, SourceSpec],
                 crops: Dict[str, dict]):
        self.crops = crops
        self.sources = sources
        enabled_crops = {c for c, v in crops.items() if v.get("enabled", True)}
        # "_none" is the pseudo-crop for the negative class; always kept.
        self.classes = {
            k: v for k, v in classes.items()
            if v.crop in enabled_crops or v.crop == "_none"
        }
        self.class_names: List[str] = sorted(self.classes)
        self.class_to_index = {n: i for i, n in enumerate(self.class_names)}

    # --------------------------------------------------------------------- #
    @classmethod
    def load(cls, path: str | Path) -> "Taxonomy":
        with Path(path).open("r", encoding="utf-8") as fh:
            raw = yaml.safe_load(fh) or {}

        classes = {
            name: ClassSpec(
                name=name,
                crop=spec["crop"],
                bn_name=spec.get("bn_name", name),
                aliases=list(spec.get("aliases", [])),
            )
            for name, spec in raw.get("classes", {}).items()
        }
        sources = {
            name: SourceSpec(name=name, **spec)
            for name, spec in raw.get("sources", {}).items()
        }
        return cls(classes, sources, raw.get("crops", {}))

    # --------------------------------------------------------------------- #
    @property
    def num_classes(self) -> int:
        return len(self.class_names)

    @property
    def enabled_sources(self) -> List[SourceSpec]:
        return [s for s in self.sources.values() if s.enabled]

    def crop_of(self, class_name: str) -> str:
        return self.classes[class_name].crop

    def index_of(self, class_name: str) -> int:
        return self.class_to_index[class_name]

    def export_labels(self, path: str | Path) -> None:
        """Write labels.json -- consumed by the Flutter app."""
        payload = {
            "version": 1,
            "num_classes": self.num_classes,
            "classes": [
                {
                    "index": i,
                    "name": n,
                    "crop": self.classes[n].crop,
                    "bn_name": self.classes[n].bn_name,
                }
                for i, n in enumerate(self.class_names)
            ],
        }
        path = Path(path)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(payload, ensure_ascii=False, indent=2),
                        encoding="utf-8")
