# Model Card — Crop Disease Detector

> Numbers come from a single run, `runs/effv2b0_fieldbalanced`:
> `evaluation/report.json`, `evaluation/per_crop_*.csv`, `export/benchmark.md`
> and `data/processed/manifest.csv`. Every accuracy figure names its split.

## Overview

| | |
|---|---|
| Task | Multi-class leaf disease classification |
| Crops | Rice, potato, tomato, corn |
| Classes | 20 (18 crop/disease + `not_a_leaf` + `other_plant`) |
| Architecture | EfficientNetV2-B0, ImageNet-pretrained |
| Input | 224×224×3, raw 0–255 (normalisation is inside the graph) |
| Deployment | TFLite INT8, fully on-device, no network required |
| Model size | 7.47 MB (INT8, as bundled in the app) |
| On-device latency | Not yet measured on a phone (desktop CPU: 26.9 ms, see Quantization) |

## Intended use

A decision-support aid for smallholder farmers and agricultural extension
workers in Bangladesh, usable offline in the field.

**Not** a replacement for expert diagnosis. Treatment decisions with financial
or food-security consequences should be confirmed with an agricultural
extension officer or the Bangladesh Rice Research Institute (BRRI).

## Training data

| Source | Role | Background | Images used |
|--------|------|-----------|-------------|
| PlantVillage | lab bulk | lab | 13,956 |
| PlantDoc | field realism (corn, potato, tomato) | field | 1,254 |
| RiceLeafBD | rice, Bangladesh | field | 1,516 |
| Unused PlantVillage crops | `other_plant` | lab | 1,197 |
| Background / Imagenette | `not_a_leaf` | mixed | 1,200 |

19,123 images after deduplication and capping, split 14,506 train · 1,913 val
· 1,515 test_lab · 1,189 test_field. Rice has no lab images at all, and
`other_plant` has no field images, so neither appears in both test splits.

Lab images capped at 1,200 per class. Near-duplicates grouped by perceptual
hash; splits made over groups so no duplicate spans the train/test boundary.

## Evaluation

The headline number is **field accuracy**. Lab accuracy is reported only to
quantify the generalisation gap.

| Split | Accuracy | Macro-F1 | n |
|-------|----------|----------|---|
| test_lab | 0.9393 | 0.8750 | 1,515 |
| **test_field** | **0.8267** | 0.5649 | 1,189 |

**Lab → field gap: 0.1125**

Macro-F1 is scikit-learn's default: averaged over every class that appears in
the split's labels *or* predictions. A prediction into a class absent from the
split (for example `corn___healthy`, which has no field test images) adds a
class with F1 = 0. Averaged only over classes present in the split, macro-F1
is 0.9333 (test_lab, 15 classes) and 0.6646 (test_field, 17 classes). Both
readings are reported so neither flatters the model.

### Per-crop

| Crop | test_field accuracy | n | test_lab accuracy | n | Field training data |
|------|---------------------|---|-------------------|---|---------------------|
| Rice | **0.9403** | 452 | — | 0 | RiceLeafBD, Bangladeshi fields |
| Corn | 0.6818 | 110 | 0.9505 | 384 | PlantDoc only |
| Potato | 0.5323 | 62 | 0.9628 | 215 | PlantDoc only |
| Tomato | **0.4537** | 205 | 0.9196 | 796 | PlantDoc only |
| not_a_leaf (recall) | 0.9917 | 360 | — | 0 | — |
| other_plant (recall) | — | 0 | 0.9917 | 120 | — |

The aggregate test_field number is carried by rice and the rejection classes.
Rice, the only crop with native field training data, is the only crop that
holds up on field photos; corn, potato and tomato lose 27–47 points from
test_lab to test_field.

### Selective prediction

At a confidence threshold of 0.60:

| Split | Abstains | Accuracy on the rest |
|-------|----------|----------------------|
| test_lab | 18.0% | 0.9895 |
| **test_field** | **25.9%** | **0.9478** |

These are the Keras model's figures. The INT8 model the app ships is less
confident: on test_field it abstains on **31.4%** and is 0.9657 accurate on
the rest. That is what a user of the app sees.

The most dangerous error is an input that should be rejected getting a disease
label. Before any threshold, that happened to 1 of 120 `other_plant` images
(test_lab) and 3 of 360 `not_a_leaf` images (test_field).

### Quantization

| Variant | Size | Latency | Field accuracy |
|---------|------|---------|----------------|
| float32 | 24.75 MB | 20.3 ms | 0.8293 |
| float16 | 12.45 MB | 18.7 ms | 0.8267 |
| **int8** (bundled) | **7.47 MB** | 26.9 ms | 0.8251 |

INT8 costs 0.42 pp of test_field accuracy against float32 (limit: 2 pp).
Latency is the mean over desktop CPU, 4 threads; on ARM the float/int8
ordering is expected to reverse, and **on-device latency is not yet
measured**. Every variant is scored on the same uint8 pixels as the Keras
evaluation; the float16 TFLite model matches the Keras model's 0.8267
exactly.

An earlier version of this table reported INT8 at 0.8192. The benchmark
harness truncated after dividing by the INT8 input scale (1.0000005), which
fed integer-valued pixels one level too dark; it now rounds.

## Limitations

- **Field data is scarce.** Rice field images come from a small number of
  districts and a handful of phone models. Performance on a different camera
  or region is unmeasured.
- **Single-disease assumption.** The model outputs one label; real leaves
  frequently carry two infections at once.
- **Early-stage lesions.** Training images skew toward visible symptoms.
  Detection is weakest exactly when it would be most useful.
- **Severity is not estimated.** The model says *what*, not *how bad*.
- **Fine-grained tomato confusions.** Early blight, septoria leaf spot and
  bacterial spot all present as brown lesions and are the largest source of
  error. See `evaluation/confusion_test_field.png`.
- **`other_plant` is validated on lab images only.** It is trained on
  PlantVillage's unused crops, all shot on uniform backgrounds. Its rejection
  rate on a real field photo of an untrained crop is **unmeasured** and is
  likely lower than reported. This is the highest-priority gap in v1.1.
- **Eggplant is deliberately excluded.** No public field dataset exists; the
  available Mendeley set is shot on black backgrounds and would reproduce
  exactly the lab-only failure this project exists to demonstrate.

## Ethical considerations

A false negative on late blight can cost a season's harvest. The confidence
threshold and the visible abstain state are deliberate: the app is designed to
say "I don't know" rather than guess. Grad-CAM overlays let a user check
whether the model looked at the lesion or at the background.

## Reproducibility

```bash
make prepare && make train && make evaluate && make export
```

Config fingerprint: `cf701139ce`
Seed: 42 (non-deterministic GPU ops) · TensorFlow 2.16.2 · Trained on RTX 3060 12GB
Stage 1: 10 epochs, frozen backbone · Stage 2: 38 epochs, fine-tuned
