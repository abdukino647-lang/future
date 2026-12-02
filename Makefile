SHELL := /usr/bin/env bash
export PATH := $(HOME)/.local/bin:$(PATH)
PY := $(if $(wildcard .venv/bin/python),.venv/bin/python,python3)
RUFF := $(if $(wildcard .venv/bin/ruff),.venv/bin/ruff,ruff)
PYTEST := $(if $(wildcard .venv/bin/pytest),.venv/bin/pytest,pytest)

.PHONY: check setup test diag

check:
	@bash scripts/check.sh

setup:
	@echo "[Mode A: Develop] Setting up Python 3.11 virtual environment..."
	uv venv --python 3.11 .venv
	uv pip install --python .venv/bin/python -r requirements.txt
	uv pip install --python .venv/bin/python torch --index-url https://download.pytorch.org/whl/cpu
	.venv/bin/python -c "import numpy, pandas, pyarrow, sklearn, xgboost, scipy, statsmodels, matplotlib, yaml, dotenv, tqdm, joblib, torch; print('All Phase 0 imports OK; torch:', torch.__version__)"

test:
	@echo "[Mode A: Develop] Running ruff and pytest..."
	$(RUFF) check src tests
	$(PYTEST) -q

diag:
	@bash scripts/diag.sh
