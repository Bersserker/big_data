PYTHON ?= python3.13
VENV ?= .venv
VENV_PYTHON = $(VENV)/bin/python
NOTEBOOK = analysis.ipynb
export PYSPARK_PYTHON := $(abspath $(VENV_PYTHON))

.DEFAULT_GOAL := help
.PHONY: help venv install notebook execute

help:
	@echo "make install   — создать окружение и установить зависимости"
	@echo "make notebook  — открыть ноутбук в JupyterLab"
	@echo "make execute   — выполнить ноутбук и сохранить результаты"

venv:
	@test -x "$(VENV_PYTHON)" || "$(PYTHON)" -m venv "$(VENV)"
	"$(VENV_PYTHON)" -m ensurepip --upgrade

install: venv
	"$(VENV_PYTHON)" -m pip install -e '.[notebook]'
	"$(VENV_PYTHON)" -m ipykernel install --sys-prefix --name inframl --display-name "Python (InfraML)"

notebook:
	"$(VENV_PYTHON)" -m jupyterlab "$(NOTEBOOK)"

execute:
	"$(VENV_PYTHON)" -m jupyter nbconvert --to notebook --execute --inplace \
		--ExecutePreprocessor.kernel_name=inframl \
		--ExecutePreprocessor.timeout=600 "$(NOTEBOOK)"
