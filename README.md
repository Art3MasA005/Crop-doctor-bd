# Crop Disease Detector

On-device plant disease classification for Bangladeshi crops. Rice, potato,
tomato and corn — 18 classes, fully offline, no network required at inference.

> **Status:** ML pipeline complete and verified end-to-end. Flutter app in
> progress. Numbers below are placeholders until the first full training run.

---

## Why this repo is not another PlantVillage notebook

Most plant-disease projects report 99% accuracy on PlantVillage and stop there.
That number is an artefact: PlantVillage images are single leaves on uniform
lab backgrounds, and a model trained only on them typically collapses to
30–40% on a real photo taken in a field.

This project treats that gap as the actual problem:

| | Typical student project | This project |
|---|---|---|
| Test data | Random split of lab images | Separate held-out **field** test set |
| Reported metric | One aggregate accuracy | Lab **and** field, plus per-crop |
| Duplicates | Ignored | Perceptual-hash grouped, leakage asserted |
| Out-of-distribution input | Confidently misdiagnosed | `not_a_leaf` + `other_plant` classes + abstain threshold |
| Deployment | `model.h5` in the repo | INT8 TFLite, benchmarked for size/latency |
| Explainability | None | Grad-CAM overlays, including failures |

The headline number this repo reports is **field accuracy**. Lab accuracy is
reported only to quantify the gap.

---

## Results

*(Populated after your first run — see `runs/<experiment>/evaluation/report.json`)*

| Split | Accuracy | Macro-F1 | n |
|-------|----------|----------|---|
| test_lab | `<0.xxxx>` | `<0.xxxx>` | `<n>` |
| **test_field** | **`<0.xxxx>`** | `<0.xxxx>` | `<n>` |

**Lab → field gap: `<0.xxxx>`**

### Quantization

| Variant | Size | Latency | Field accuracy |
|---------|------|---------|----------------|
| float32 | `<x.x>` MB | `<xx>` ms | `<0.xxxx>` |
| float16 | `<x.x>` MB | `<xx>` ms | `<0.xxxx>` |
| int8 | `<x.x>` MB | `<xx>` ms | `<0.xxxx>` |

Generated automatically into `runs/<experiment>/export/benchmark.md`.

---

## Quick start

```bash
git clone <your-repo-url> && cd crop-disease-detector
make setup && source .venv/bin/activate

# Verify the whole pipeline on synthetic data first (~5 min, no downloads)
python tests/smoke_test.py

# Then get the real data — see docs/DATASETS.md
make scan       # check folder→class mapping, fix any unmapped folders
make all        # prepare → train → evaluate → export
```

`make scan` is not optional. A folder mapped to the wrong class produces a
model that trains to a high accuracy while being systematically wrong, and
nothing downstream will catch it.

---

## Pipeline

```
data/raw/                    four sources, see docs/DATASETS.md
    │
    ├─ scan          folder → canonical class (never guessed silently)
    ├─ dedupe        drop pre-augmented copies; group near-duplicates by dHash
    ├─ cap           1,200 lab images/class max
    ├─ split         group-aware; train / val / test_lab / test_field
    └─ assert        refuses to write if any group spans two splits
    │
    ▼
manifest.csv                 single source of truth; no images copied
    │
    ├─ stage 1       backbone frozen, head @ 1e-3
    └─ stage 2       top 40 layers unfrozen @ 1e-5, BN frozen, cosine decay
    │
    ▼
model.keras + saved_model/
    │
    ├─ evaluate      lab vs field, per-crop, per-class, selective accuracy
    ├─ gradcam       contact sheet: half correct, half failures
    └─ export        float32 / float16 / int8 + benchmark table
    │
    ▼
app/assets/models/model.tflite
```

---

## Design decisions worth defending

**Only classes that can be validated on real field images.** PlantDoc has field
data for tomato, potato and corn but only healthy leaves for blueberry,
raspberry, squash and others. Training on those PlantVillage disease classes
would mean shipping classes whose real-world accuracy is unknown — precisely
the failure this project criticises. Eggplant is deliberately disabled in
`configs/taxonomy.yaml` for the same reason (`enabled: false`, not deleted).

**Group-aware splitting.** Near-duplicates get a shared `group_id` and splits
are made over groups, not rows. A leakage assertion runs on every prepare and
refuses to write a manifest if violated. Several Mendeley rice sets ship
thousands of augmented copies alongside originals; without this, accuracy is
fiction.

**Augmentation targets the actual shift.** The lab→field gap is not geometric —
it is lighting, compression, blur and occlusion. So the pipeline includes
directional motion blur, soft linear shadows, JPEG quality 45–100, and random
erasing, applied in the order a real camera would.

**BatchNorm stays frozen in stage 2.** Fine-tuning BN statistics on a small,
heavily-augmented dataset destabilises training and is the usual cause of
"stage 2 made it worse".

**INT8 calibrated on field images.** The representative dataset is drawn 50/50
from field and lab training images with augmentation off. Calibrating on
lab-only data gives the quantizer wrong activation ranges — the usual cause of
"INT8 destroyed my accuracy".

**Preprocessing lives inside the graph.** `include_preprocessing=True` means
the model takes raw 0–255 pixels. This removes an entire class of bug where the
Flutter side normalises differently from training, and makes the uint8 TFLite
input path work with no extra code.

---

## Layout

```
configs/
    config.yaml          every knob; nothing hardcoded in src/
    taxonomy.yaml        18 classes + folder alias table
src/
    config.py            typed dataclass loader; unknown keys fail loudly
    data/                matcher, scan, dedupe, split, augment, pipeline
    models/factory.py    backbone registry
    training/            two-stage loop, FieldGapMonitor callback
    evaluation/          lab/field metrics, Grad-CAM
    export/              TFLite variants, benchmark harness
scripts/                 prepare_data · train · evaluate · export_tflite · predict
tests/                   21 unit tests + end-to-end smoke test
docs/                    PRD.md · DATASETS.md · MODEL_CARD.md
CLAUDE.md                working instructions for Claude Code
TASKS.md                 sequenced backlog
```

Every experiment writes to `runs/<name>/` with a config fingerprint, so results
trace back to the exact settings that produced them.

---

## Hardware

Developed on a Ryzen 7 5700X / RTX 3060 12GB / 16GB DDR4. Mixed precision is on
by default (Ampere tensor cores, ~1.7× speedup) and the decoded dataset is
cached to SSD as uint8, so epoch 2 onward never touches a JPEG decoder. A full
run is roughly 2–4 hours.

Lower `data.batch_size` if you have less VRAM; set `hardware.mixed_precision:
false` on pre-Turing cards.

---

## Testing

```bash
make test                    # 21 unit tests
python tests/smoke_test.py   # full pipeline on synthetic data
```

The unit tests prioritise the two failures that would invalidate every
published number: wrong folder→class mapping, and split leakage. One test
deliberately feeds corrupt data to confirm the leakage assertion actually
fires.

---

## Limitations

See `docs/MODEL_CARD.md` for the full list. The short version: field data is
scarce and geographically narrow, the model assumes one disease per leaf,
early-stage lesions are the weak point, and severity is not estimated.

This is decision support, not a diagnosis. Treatment decisions with financial
consequences should be confirmed with an agricultural extension officer or
BRRI.

---

## Roadmap

- [x] Data pipeline with leakage guarantees
- [x] Two-stage training, lab/field monitoring
- [x] Grad-CAM explainability
- [x] TFLite float32/float16/int8 + benchmark
- [ ] Flutter app — camera, isolate inference, Bangla treatment advice, history
- [ ] v1.1: eggplant, with self-collected field validation set
- [ ] Optional FastAPI "second opinion" endpoint for when connectivity exists

## Documentation

| File | Purpose |
|---|---|
| `docs/PRD.md` | Product scope, users, requirements, milestones |
| `docs/DESIGN.md` | UI specification: tokens, screens, states, motion |
| `docs/DATASETS.md` | Where the data comes from and how to lay it out |
| `docs/MODEL_CARD.md` | Metrics, limitations, intended use |
| `CLAUDE.md` | Working instructions and invariants for Claude Code |
| `TASKS.md` | Ordered backlog |

## License

MIT for the code. Source datasets carry their own licenses — see
`docs/DATASETS.md`.
