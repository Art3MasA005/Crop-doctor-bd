# Model Card — Crop Disease Detector

> Fill the `<>` placeholders after your first full run. Numbers come from
> `runs/<experiment>/evaluation/report.json` and `export/benchmark.md`.

## Overview

| | |
|---|---|
| Task | Multi-class leaf disease classification |
| Crops | Rice, potato, tomato, corn |
| Classes | 20 (18 crop/disease + `not_a_leaf` + `other_plant`) |
| Architecture | MobileNetV3-Small, ImageNet-pretrained |
| Input | 224×224×3, raw 0–255 (normalisation is inside the graph) |
| Deployment | TFLite INT8, fully on-device, no network required |
| Model size | `<x.x>` MB |
| On-device latency | `<xx>` ms (`<device>`) |

## Intended use

A decision-support aid for smallholder farmers and agricultural extension
workers in Bangladesh, usable offline in the field.

**Not** a replacement for expert diagnosis. Treatment decisions with financial
or food-security consequences should be confirmed with an agricultural
extension officer or the Bangladesh Rice Research Institute (BRRI).

## Training data

| Source | Role | Background | Images used |
|--------|------|-----------|-------------|
| PlantVillage | lab bulk | lab | `<n>` |
| PlantDoc | field realism | field | `<n>` |
| RiceLeafBD | rice, Bangladesh | field | `<n>` |
| Unused PlantVillage crops | `other_plant` | lab | `<n>` |
| Background / Imagenette | `not_a_leaf` | mixed | `<n>` |

Lab images capped at 1,200 per class. Near-duplicates grouped by perceptual
hash; splits made over groups so no duplicate spans the train/test boundary.

## Evaluation

The headline number is **field accuracy**. Lab accuracy is reported only to
quantify the generalisation gap.

| Split | Accuracy | Macro-F1 | n |
|-------|----------|----------|---|
| test_lab | `<0.xxxx>` | `<0.xxxx>` | `<n>` |
| **test_field** | **`<0.xxxx>`** | `<0.xxxx>` | `<n>` |

**Lab → field gap: `<0.xxxx>`**

### Per-crop (field)

| Crop | Accuracy | n |
|------|----------|---|
| Rice | `<0.xxxx>` | `<n>` |
| Potato | `<0.xxxx>` | `<n>` |
| Tomato | `<0.xxxx>` | `<n>` |
| Corn | `<0.xxxx>` | `<n>` |
| not_a_leaf | `<0.xxxx>` | `<n>` |
| other_plant | `<0.xxxx>` | `<n>` |

### Selective prediction

At a confidence threshold of 0.60 the app abstains on `<xx>`% of inputs and is
`<0.xxxx>` accurate on the rest.

### Quantization

| Variant | Size | Latency | Field accuracy |
|---------|------|---------|----------------|
| float32 | `<x.x>` MB | `<xx.x>` ms | `<0.xxxx>` |
| float16 | `<x.x>` MB | `<xx.x>` ms | `<0.xxxx>` |
| int8 | `<x.x>` MB | `<xx.x>` ms | `<0.xxxx>` |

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

Config fingerprint: `<xxxxxxxxxx>`
Seed: 42 · TensorFlow `<version>` · Trained on RTX 3060 12GB
