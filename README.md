# Crop Doctor BD

**Photograph a leaf, find out what is wrong with it — offline, in Bangla or English.**

Crop Doctor is an Android app for farmers in Bangladesh. From a single photo it
recognises 14 diseases and healthy leaves across rice, potato, tomato and corn,
runs entirely on the phone with no internet connection, and tells the farmer
what to do with advice quoted word for word from Bangladeshi government
agricultural publications (BRRI, BARI, BWMRI and DAE).

Behind the app is a machine-learning pipeline built around the question most
plant-disease projects skip: **does the model still work on a real photo taken
in a field?** On held-out field photos it is right 83% of the time (`test_field`),
against 94% on lab images (`test_lab`) — and the app shows both numbers to its
users.

<p align="center">
  <img src="docs/screenshots/splash.gif" width="180" alt="Launch animation into sign-in" />
  <img src="docs/screenshots/home.webp" width="180" alt="Home" />
  <img src="docs/screenshots/result.webp" width="180" alt="Diagnosis with a certainty band" />
  <img src="docs/screenshots/gradcam.webp" width="180" alt="Where the model looked" />
</p>

> **Status:** model trained and evaluated; the app works end to end on an
> Android emulator — scan, diagnosis, Grad-CAM, sourced guidance, history,
> Bangla and English. Not yet tested on a physical phone, and sourced
> treatment is still missing for 4 of the 14 diseases.

---

## What the app does

| | |
|---|---|
| **Works offline** | A 7.5 MB INT8 TensorFlow Lite model runs on the phone, in a background isolate so the screen never freezes. Nothing is uploaded. |
| **Says when it is not sure** | Below 60% confidence it names no disease and asks for a better photo. A photo that is not a leaf, or a leaf of a crop it does not know, is turned away with its own message. |
| **Shows certainty, not a raw percentage** | *Fairly sure*, *Likely* or *Not sure*, as a three-step band. A raw percentage appears only on an advanced Model info screen. |
| **Shows where it looked** | A Grad-CAM overlay keeps the part of the leaf the model used bright and dims the rest, so a farmer or extension officer can see whether it looked at the lesion or the background. |
| **Quotes its advice** | Symptoms, cause, treatment (with and without chemicals) and prevention, quoted with the publication and page: in Bangla as published, or in English as a marked translation that keeps every dose and product name as printed (a test checks every number). Where no government source was found, the app says *Not verified yet* rather than filling the gap. |
| **Is honest about accuracy** | A *How reliable is this?* screen shows field and lab accuracy, accuracy per crop, and a list of what the app cannot do. |
| **Keeps a history** | Every scan is saved on the phone (SQLite) and can be reopened or filtered by crop. Full Bangla and English interface. |

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/treatment.webp" width="170" /><br /><sub>Sourced treatment</sub></td>
    <td align="center"><img src="docs/screenshots/not_sure.webp" width="170" /><br /><sub>Not sure: retake tips</sub></td>
    <td align="center"><img src="docs/screenshots/not_a_leaf.webp" width="170" /><br /><sub>Not a leaf</sub></td>
    <td align="center"><img src="docs/screenshots/history.webp" width="170" /><br /><sub>History</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/reliability.webp" width="170" /><br /><sub>How reliable is this?</sub></td>
    <td align="center"><img src="docs/screenshots/reliability_crops.webp" width="170" /><br /><sub>Field accuracy per crop</sub></td>
    <td align="center"><img src="docs/screenshots/result_bn.webp" width="170" /><br /><sub>Result in Bangla</sub></td>
    <td align="center"><img src="docs/screenshots/detail_bn.webp" width="170" /><br /><sub>Guidance in Bangla</sub></td>
  </tr>
</table>

<sub>Screenshots from the release build on an Android emulator, scanning held-out
field photos from the test set. The launch animation is rendered frame by frame
at 60 fps.</sub>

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

EfficientNetV2-B0, 20 classes, single run (`runs/effv2b0_fieldbalanced`).

| Split | Accuracy | Macro-F1 | n |
|-------|----------|----------|---|
| test_lab | 0.9393 | 0.8750 | 1,515 |
| **test_field** | **0.8267** | 0.5649 | 1,189 |

**Lab → field gap: 0.1125**

### The aggregate hides the thing that matters

0.8267 is not a useful number on its own, and this repo would be guilty of its
own criticism if it stopped there. Two thirds of the field test set is rice and
the rejection classes, both of which are easy:

| Crop | n | Field accuracy | Field training data |
|---|---|---|---|
| not_a_leaf (`other_plant` has no field images) | 360 | 0.9917 | — |
| rice | 452 | **0.9403** | RiceLeafBD, real Bangladeshi fields |
| corn | 110 | 0.6818 | PlantDoc only |
| potato | 62 | 0.5323 | PlantDoc only |
| tomato | 205 | **0.4537** | PlantDoc only |

Rice is the only crop with native field training data, and it is the only crop
that works well. The three trained mostly on PlantVillage lab images score
0.5332 combined. **That contrast — same model, same test set, same day — is the
actual result of this project.** Rice is deployable; tomato is not.

### Abstention

On test_field, at the 0.60 threshold, the model answers on 74.1% of images and
is right 94.8% of the time on those. 357 of the 360 `not_a_leaf` images were
rejected (recall 0.9917); the other 3 were given a disease label, counted
before the threshold is applied. Refusing to answer is the intended
behaviour, not a failure.

### Quantization

| Variant | Size | Latency | Field accuracy |
|---------|------|---------|----------------|
| float32 | 24.75 MB | 20.3 ms | 0.8293 |
| float16 | 12.45 MB | 18.7 ms | 0.8267 |
| **int8** (bundled) | **7.47 MB** | 26.9 ms | 0.8251 |

INT8 costs 0.42 pp of test_field accuracy. Latency is **desktop CPU**, where XNNPACK's
float path is well optimised — on ARM the ordering reverses, and real
on-device numbers are still to be measured. Generated automatically into
`runs/<experiment>/export/benchmark.md`.

### Grad-CAM on the phone

TensorFlow Lite has no autodiff, so the app ships a second INT8 model
(`model_cam.tflite`, 7.8 MB) that emits the last feature map together with the
gradient of each class logit through the head (GAP → Dense → BatchNorm → Dense),
written out in closed form. `tests/test_cam.py` checks it against
`tf.GradientTape` for every class. It runs in 6.0 ms on a desktop CPU (4
threads), loads only when the user first taps the overlay, and its map matches
float Grad-CAM with a median Pearson r of 0.914 on 48 field images from `val`
(the float map's peak cell is lit in 43 of 48). The remaining gap comes from the
INT8 backbone itself — it is what the phone actually computes.

---

## Quick start

```bash
git clone https://github.com/Art3MasA005/crop-doctor-bd.git && cd crop-doctor-bd
make setup && source .venv/bin/activate

# Verify the whole pipeline on synthetic data first (~5 min, no downloads)
python tests/smoke_test.py

# Then get the real data (four public datasets, laid out under data/raw/)
make scan       # check folder→class mapping, fix any unmapped folders
make all        # prepare → train → evaluate → export
```

`make scan` is not optional. A folder mapped to the wrong class produces a
model that trains to a high accuracy while being systematically wrong, and
nothing downstream will catch it.

---

## Pipeline

```
data/raw/                    four public sources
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
    └─ stage 2       top 60 layers unfrozen @ 5e-5, BN frozen, cosine decay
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
directional motion blur, soft linear shadows, JPEG quality 30–100, and random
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
    taxonomy.yaml        18 crop classes + 2 rejection classes + alias table
src/
    config.py            typed dataclass loader; unknown keys fail loudly
    data/                matcher, scan, dedupe, split, augment, pipeline
    models/factory.py    backbone registry
    training/            two-stage loop, FieldGapMonitor callback
    evaluation/          lab/field metrics, Grad-CAM
    export/              TFLite variants, benchmark harness
scripts/                 prepare_data · train · evaluate · export_tflite · predict
tests/                   42 unit tests + end-to-end smoke test
app/                     Flutter Android app (Riverpod, layered)
    lib/data/            TFLite isolates (classifier, Grad-CAM) · SQLite history · content
    lib/domain/          entities (Certainty, Prediction, DiseaseGuidance) · repositories
    lib/presentation/    features: camera · result · detail · history · reliability ·
                         settings · auth · profile · splash — plus theme and motion
    assets/models/       INT8 classifier + Grad-CAM model + labels
    assets/content/      guidance quoted in Bangla, with English translations
docs/                    MODEL_CARD.md · ARCHITECTURE.md · screenshots/
```

Every experiment writes to `runs/<name>/` with a config fingerprint, so results
trace back to the exact settings that produced them.

---

## Hardware

Developed on a Ryzen 7 5700X / RTX 3060 12GB / 16GB DDR4. Mixed precision is on
by default (Ampere tensor cores, ~1.7× speedup) and the decoded dataset is
cached to SSD as uint8, so epoch 2 onward never touches a JPEG decoder. A full
run took ~30 minutes (12 + 38 epochs) on this hardware.

Lower `data.batch_size` if you have less VRAM; set `hardware.mixed_precision:
false` on pre-Turing cards.

---

## Testing

```bash
make test                    # 42 Python unit tests
python tests/smoke_test.py   # full pipeline on synthetic data
cd app && flutter test       # 234 widget, unit and golden tests
```

The Python tests prioritise the two failures that would invalidate every
published number: wrong folder→class mapping, and split leakage. One test
deliberately feeds corrupt data to confirm the leakage assertion actually
fires; another checks the closed-form Grad-CAM gradient against
`tf.GradientTape` for every class.

On the app side, golden tests lock the rendering of every designed screen,
and one test fails if anything in the inference path normalises the pixels —
the model expects raw 0–255 values, and dividing by 255 would silently wreck
its accuracy.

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
- [x] Flutter app — camera + gallery, isolate inference, abstention UI
- [x] Guidance quoted from BRRI, BARI, BWMRI and DAE, with English translations (treatment sourced for 10 of 14 diseases)
- [x] History, on-device Grad-CAM, settings, *How reliable is this?* screen
- [ ] Sourced treatment for the remaining 4 diseases (tomato bacterial spot, leaf mold, septoria; corn gray leaf spot)
- [ ] Agronomist review of the English translations
- [ ] Test on physical phones and replace the desktop latency figures
- [ ] Signed release APK on GitHub Releases
- [ ] v1.1: eggplant, with self-collected field validation set
- [ ] Optional FastAPI "second opinion" endpoint for when connectivity exists

## Documentation

| File | Purpose |
|---|---|
| `docs/MODEL_CARD.md` | Metrics, limitations, intended use |
| `docs/ARCHITECTURE.md` | Pipeline, app layers and one scan end to end |

## License

MIT for the code. Source datasets carry their own licenses.
