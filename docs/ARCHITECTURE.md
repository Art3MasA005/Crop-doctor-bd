# Architecture

Two halves joined by four bundled files: a Python pipeline that trains and exports a
model, and a Flutter app that runs it offline. Nothing in the app talks to a
server.

```mermaid
flowchart LR
    subgraph py["Python pipeline (src/, scripts/)"]
        raw["data/raw/<br/>4 sources"] --> prep["prepare<br/>scan · dedupe · cap · split · assert"]
        prep --> man["manifest.csv"]
        man --> train["train<br/>stage 1 head · stage 2 fine-tune"]
        train --> eval["evaluate<br/>test_lab vs test_field · per crop · Grad-CAM"]
        train --> exp["export<br/>float32 · float16 · int8 + benchmark"]
    end

    subgraph assets["app/assets/models/"]
        tfl["model.tflite<br/>(INT8)"]
        lab["labels.json"]
        meta["model_metadata.json"]
        rep["model_report.json"]
    end

    eval -. "evaluation/report.json" .-> exp
    exp -- "make bundle" --> tfl & lab & meta & rep

    subgraph app["Flutter app (app/lib/)"]
        ui["presentation/"] --> dom["domain/"]
        data["data/"] -. implements .-> dom
    end

    assets --> data
```

The contract between the halves is small on purpose. The model takes **raw
0–255 uint8 pixels**: preprocessing lives inside the graph
(`include_preprocessing=True`), so the app must never normalise. The class order
in `labels.json` is the model's output order, and the app checks the two have
the same length when it loads the model.

---

## Python pipeline

| Stage | Module | What protects the result |
|---|---|---|
| scan | `src/data/matcher.py`, `scan.py` | Unknown folders are reported and skipped, never guessed |
| dedupe | `src/data/dedupe.py` | Pre-augmented copies dropped; near-duplicates grouped by dHash |
| split | `src/data/split.py` | Splits by group; `_verify_no_leakage` refuses to write a leaking manifest |
| train | `src/training/` | `val` drives every decision; `test_field` is never seen |
| evaluate | `src/evaluation/` | Lab and field reported separately, per crop |
| export | `src/export/` | INT8 calibrated 50/50 field/lab, augmentation off |

Every tunable lives in `configs/config.yaml` and reaches the code through the
typed `Config` object. Each run writes to `runs/<name>/` with the config it
used.

---

## Flutter app

Three layers. Widgets depend only on `domain/` interfaces; `main.dart` is the
composition root that binds them to `data/` classes through Riverpod overrides
(`presentation/providers/dependencies.dart`), and tests bind fakes the same way.

```mermaid
flowchart TB
    subgraph presentation
        cam["camera screen"] --> flow["ScanFlowController"]
        flow --> res["result screen"]
        hist["history"] --> res
        res --> det["disease detail"]
        rel["reliability · model info"]
    end

    subgraph domain
        check["CheckLeaf"] --> interp["PredictionInterpreter"]
        dc[["DiseaseClassifier"]]
        sh[["ScanHistoryRepository"]]
        ps[["PhotoStore"]]
        mr[["ModelReportRepository"]]
    end

    subgraph data
        repo["ModelRepository"] --> iso["InferenceIsolate<br/>tflite_flutter"]
        lsh["LocalScanHistoryRepository<br/>shared_preferences"]
        fps["FilePhotoStore"]
        amr["AssetModelReportRepository"]
    end

    flow --> check
    check --> dc & sh & ps
    hist --> sh
    rel --> mr
    repo -. implements .-> dc
    lsh -. implements .-> sh
    fps -. implements .-> ps
    amr -. implements .-> mr
```

### One scan, end to end

```mermaid
sequenceDiagram
    participant C as Camera screen
    participant K as CheckLeaf
    participant M as ModelRepository
    participant I as InferenceIsolate
    participant P as PredictionInterpreter
    participant H as History + PhotoStore

    C->>K: JPEG bytes
    K->>M: classify(bytes)
    M->>I: bytes (off the UI thread)
    I->>I: decode · resize · uint8 0–255 · run
    I-->>M: dequantised scores + latency
    M-->>K: Prediction (top, top 3, latencyMs)
    K->>P: interpret(prediction)
    P-->>K: Diagnosis or Refusal
    K->>H: save photo + ScanRecord
    K-->>C: ScanRecord → result screen
```

`PredictionInterpreter` decides what the app is allowed to say, in this order:

1. Top confidence below the threshold (0.60, from `model_metadata.json`) →
   **Refusal: not sure**, whatever the top class is.
2. Confident `not_a_leaf` → **Refusal: not a leaf** ("point at a leaf").
3. Confident `other_plant` → **Refusal: unsupported crop** ("this crop is not
   supported yet").
4. Otherwise → **Diagnosis**, with a `Certainty` band, never a raw percentage.

The two rejection classes stay separate through every layer because they ask
the user to do different things.

Every scan is saved, refusals included, so History never shows a disease name
for a scan the app declined to diagnose.

---

## Invariants this structure enforces

- Inference runs only in `InferenceIsolate`; nothing in `presentation/` imports
  `tflite_flutter`.
- Pixels reach the model as uint8 0–255. The only `/255` in the app dequantises
  the model's **output** scores, not its input.
- The main flow shows a `Certainty` band; the percentage appears only in
  Settings → Model info.
- Treatment content is shown only when it is sourced; unsourced entries render
  as "not verified" placeholders.
