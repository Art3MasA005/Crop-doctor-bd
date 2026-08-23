# ==============================================================================
# Crop Disease Detector
# ==============================================================================
CONFIG ?= configs/config.yaml
PY     ?= python

.PHONY: help setup scan prepare train resume evaluate export bundle all clean lint test

help:
	@echo "make setup     -- create venv and install dependencies"
	@echo "make scan      -- check folder->class mapping without writing anything"
	@echo "make prepare   -- build the dataset manifest"
	@echo "make train     -- two-stage training"
	@echo "make evaluate  -- lab/field metrics + Grad-CAM"
	@echo "make export    -- TFLite float32/float16/int8 + benchmark"
	@echo "make bundle    -- copy the INT8 model into app/assets/models"
	@echo "make all       -- prepare -> train -> evaluate -> export"

setup:
	$(PY) -m venv .venv
	./.venv/bin/pip install --upgrade pip
	./.venv/bin/pip install -r requirements.txt
	@echo "Activate with: source .venv/bin/activate"

scan:
	$(PY) scripts/prepare_data.py --config $(CONFIG) --scan-only

prepare:
	$(PY) scripts/prepare_data.py --config $(CONFIG)

train:
	$(PY) scripts/train.py --config $(CONFIG)

resume:
	$(PY) scripts/train.py --config $(CONFIG) --resume

evaluate:
	$(PY) scripts/evaluate.py --config $(CONFIG)

export:
	$(PY) scripts/export_tflite.py --config $(CONFIG)

bundle:
	$(PY) scripts/export_tflite.py --config $(CONFIG) --skip-benchmark --bundle app/assets/models

all: prepare train evaluate export

lint:
	ruff check src scripts

test:
	pytest tests -v

clean:
	rm -rf data/processed/cache
	@echo "Cache cleared. Manifest and runs kept."
