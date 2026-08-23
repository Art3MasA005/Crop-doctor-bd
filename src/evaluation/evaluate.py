"""Evaluation -- produces the numbers that go in the README.

What is reported, and why
-------------------------
* **Lab vs field accuracy, side by side.** A single aggregate number hides the
  entire problem this project is about.
* **Per-crop breakdown.** Tells you whether adding corn hurt rice, which one
  overall figure cannot.
* **Coverage / selective accuracy.** With a confidence threshold the app
  abstains on some inputs. Accuracy on the retained subset, plus what fraction
  was retained, is the honest way to describe that behaviour.
* **Rejection recall.** How often the model correctly refuses instead of
  diagnosing -- reported separately for "not a leaf" and "crop not supported".
  A high headline accuracy with poor rejection is a demo that breaks the moment
  a recruiter points it at their desk, and a real hazard the moment a farmer
  photographs a crop the model was never trained on.
"""

from __future__ import annotations

import json
from pathlib import Path
from typing import Dict, List, Optional

import numpy as np
import pandas as pd
import tensorflow as tf
from tensorflow import keras

from src.config import Config
from src.data.pipeline import build_dataset
from src.utils.logging import get_logger, section

log = get_logger(__name__)

# Two rejection classes with different meanings. Reported separately because
# they correspond to different UI states and different user actions.
REJECTION_CLASSES = ("not_a_leaf", "other_plant")


# --------------------------------------------------------------------------- #
def predict_split(model: keras.Model, manifest: pd.DataFrame, split: str,
                  cfg: Config, num_classes: int,
                  cache_dir: Optional[Path] = None) -> Dict[str, np.ndarray]:
    """Run inference over one split, preserving row order."""
    subset = manifest[manifest["split"] == split].reset_index(drop=True)
    if subset.empty:
        return {}

    ds = build_dataset(manifest, split, cfg, num_classes,
                       training=False, cache_dir=cache_dir)

    probs = model.predict(ds, verbose=0)
    y_true = subset["class_index"].to_numpy()[:len(probs)]

    return {
        "probs": probs,
        "y_true": y_true,
        "y_pred": probs.argmax(axis=1),
        "confidence": probs.max(axis=1),
        "crop": subset["crop"].to_numpy()[:len(probs)],
        "source": subset["source"].to_numpy()[:len(probs)],
    }


# --------------------------------------------------------------------------- #
def basic_metrics(y_true: np.ndarray, y_pred: np.ndarray) -> Dict[str, float]:
    from sklearn.metrics import f1_score, precision_score, recall_score

    return {
        "accuracy": float((y_true == y_pred).mean()),
        "macro_f1": float(f1_score(y_true, y_pred, average="macro",
                                   zero_division=0)),
        "macro_precision": float(precision_score(y_true, y_pred,
                                                 average="macro",
                                                 zero_division=0)),
        "macro_recall": float(recall_score(y_true, y_pred, average="macro",
                                           zero_division=0)),
        "n": int(len(y_true)),
    }


def selective_metrics(y_true: np.ndarray, y_pred: np.ndarray,
                      confidence: np.ndarray,
                      threshold: float) -> Dict[str, float]:
    """Accuracy on retained predictions, plus coverage.

    The app abstains below ``threshold``. Reporting accuracy without coverage
    is meaningless -- you can hit 100% by answering one question.
    """
    keep = confidence >= threshold
    if keep.sum() == 0:
        return {"coverage": 0.0, "selective_accuracy": float("nan"),
                "threshold": threshold}
    return {
        "threshold": float(threshold),
        "coverage": float(keep.mean()),
        "selective_accuracy": float((y_true[keep] == y_pred[keep]).mean()),
        "abstain_rate": float(1.0 - keep.mean()),
    }


def per_crop_metrics(result: Dict[str, np.ndarray]) -> pd.DataFrame:
    rows: List[dict] = []
    for crop in sorted(set(result["crop"])):
        mask = result["crop"] == crop
        rows.append({
            "crop": crop,
            "n": int(mask.sum()),
            "accuracy": float((result["y_true"][mask] ==
                               result["y_pred"][mask]).mean()),
            "mean_confidence": float(result["confidence"][mask].mean()),
        })
    return pd.DataFrame(rows)


def per_class_report(y_true: np.ndarray, y_pred: np.ndarray,
                     class_names: List[str]) -> pd.DataFrame:
    from sklearn.metrics import classification_report

    labels = list(range(len(class_names)))
    report = classification_report(
        y_true, y_pred, labels=labels, target_names=class_names,
        output_dict=True, zero_division=0)

    rows = [
        {
            "class_name": name,
            "precision": report[name]["precision"],
            "recall": report[name]["recall"],
            "f1": report[name]["f1-score"],
            "support": int(report[name]["support"]),
        }
        for name in class_names if name in report
    ]
    return pd.DataFrame(rows).sort_values("f1").reset_index(drop=True)


def rejection_metrics(result: Dict[str, np.ndarray],
                      class_names: List[str]) -> Dict[str, float]:
    """How reliably does the app refuse inputs it should not diagnose?

    Reported per rejection class, plus a combined figure. The combined number
    is the one that matters for the app: a crop-disease prediction on an
    untrained crop is the failure a farmer will actually hit.
    """
    metrics: Dict[str, float] = {}
    present = [c for c in REJECTION_CLASSES if c in class_names]
    if not present:
        return metrics

    reject_indices = [class_names.index(c) for c in present]

    for name in present:
        idx = class_names.index(name)
        is_true = result["y_true"] == idx
        is_pred = result["y_pred"] == idx
        if is_true.sum() == 0:
            continue
        tp = int((is_true & is_pred).sum())
        fn = int((is_true & ~is_pred).sum())
        fp = int((~is_true & is_pred).sum())
        short = name.replace("not_a_", "not").replace("_", "")
        metrics[f"{short}_recall"] = tp / max(1, tp + fn)
        metrics[f"{short}_precision"] = tp / max(1, tp + fp)
        metrics[f"{short}_missed"] = fn

    # Combined: was a rejectable input rejected at all (by either class)?
    is_reject_true = np.isin(result["y_true"], reject_indices)
    is_reject_pred = np.isin(result["y_pred"], reject_indices)
    if is_reject_true.sum():
        metrics["rejection_recall"] = float(
            (is_reject_true & is_reject_pred).sum() / is_reject_true.sum())
        # The dangerous error: something unrejectable diagnosed as a crop disease.
        metrics["false_diagnosis_count"] = int(
            (is_reject_true & ~is_reject_pred).sum())

    return metrics


# --------------------------------------------------------------------------- #
def save_confusion_matrix(y_true: np.ndarray, y_pred: np.ndarray,
                          class_names: List[str], path: Path,
                          title: str) -> None:
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    from sklearn.metrics import confusion_matrix

    cm = confusion_matrix(y_true, y_pred, labels=list(range(len(class_names))))
    with np.errstate(invalid="ignore", divide="ignore"):
        norm = cm.astype(float) / cm.sum(axis=1, keepdims=True)
    norm = np.nan_to_num(norm)

    size = max(8, len(class_names) * 0.55)
    fig, ax = plt.subplots(figsize=(size, size * 0.85))
    im = ax.imshow(norm, cmap="magma", vmin=0, vmax=1)

    ax.set_xticks(range(len(class_names)))
    ax.set_yticks(range(len(class_names)))
    ax.set_xticklabels(class_names, rotation=90, fontsize=7)
    ax.set_yticklabels(class_names, fontsize=7)
    ax.set_xlabel("predicted")
    ax.set_ylabel("true")
    ax.set_title(title)

    for i in range(len(class_names)):
        for j in range(len(class_names)):
            if norm[i, j] > 0.01:
                ax.text(j, i, f"{norm[i, j]:.2f}", ha="center", va="center",
                        fontsize=6,
                        color="white" if norm[i, j] < 0.6 else "black")

    fig.colorbar(im, ax=ax, fraction=0.046)
    fig.tight_layout()
    path.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(path, dpi=150)
    plt.close(fig)
    log.info("Confusion matrix: %s", path)


# --------------------------------------------------------------------------- #
def evaluate(cfg: Config, model: keras.Model, manifest: pd.DataFrame,
             class_names: List[str]) -> Dict:
    run_dir = cfg.run_dir
    eval_dir = run_dir / "evaluation"
    eval_dir.mkdir(parents=True, exist_ok=True)
    cache_dir = Path(cfg.paths.cache_dir)

    num_classes = len(class_names)
    report: Dict = {"class_names": class_names}

    for split in ("test_lab", "test_field"):
        section(log, f"evaluating {split}")
        result = predict_split(model, manifest, split, cfg, num_classes,
                               cache_dir)
        if not result:
            log.warning("Split %s is empty -- skipped", split)
            continue

        metrics = basic_metrics(result["y_true"], result["y_pred"])
        metrics.update(selective_metrics(
            result["y_true"], result["y_pred"], result["confidence"],
            cfg.evaluation.confidence_threshold))
        metrics.update(rejection_metrics(result, class_names))

        log.info("%s -- accuracy %.4f | macro-F1 %.4f | n=%d",
                 split, metrics["accuracy"], metrics["macro_f1"], metrics["n"])
        log.info("%s -- at threshold %.2f: coverage %.3f, "
                 "accuracy on retained %.4f",
                 split, metrics["threshold"], metrics["coverage"],
                 metrics["selective_accuracy"])

        crops = per_crop_metrics(result)
        crops.to_csv(eval_dir / f"per_crop_{split}.csv", index=False)
        log.info("Per-crop accuracy (%s):", split)
        for row in crops.itertuples():
            log.info("    %-10s %6d imgs   %.4f", row.crop, row.n, row.accuracy)

        classes = per_class_report(result["y_true"], result["y_pred"],
                                   class_names)
        classes.to_csv(eval_dir / f"per_class_{split}.csv", index=False)
        log.info("Weakest classes (%s):", split)
        for row in classes.head(5).itertuples():
            log.info("    %-34s f1=%.3f (support %d)",
                     row.class_name, row.f1, row.support)

        save_confusion_matrix(
            result["y_true"], result["y_pred"], class_names,
            eval_dir / f"confusion_{split}.png",
            f"Confusion matrix -- {split}")

        report[split] = {
            "metrics": metrics,
            "per_crop": crops.to_dict(orient="records"),
            "per_class": classes.to_dict(orient="records"),
        }

    # ------------------------------------------------------- the headline --
    if "test_lab" in report and "test_field" in report:
        lab_acc = report["test_lab"]["metrics"]["accuracy"]
        field_acc = report["test_field"]["metrics"]["accuracy"]
        report["lab_field_gap"] = float(lab_acc - field_acc)

        section(log, "lab -> field generalisation gap")
        log.info("lab   accuracy: %.4f", lab_acc)
        log.info("field accuracy: %.4f", field_acc)
        log.info("gap           : %.4f", report["lab_field_gap"])
        log.info("")
        log.info("Report the FIELD number. The gap itself is the interesting "
                 "finding -- put both in the README.")

    (eval_dir / "report.json").write_text(
        json.dumps(report, indent=2), encoding="utf-8")
    log.info("Full report: %s", eval_dir / "report.json")

    return report
