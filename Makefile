BIN := $(CURDIR)/.venv/bin
FIRST := User_Analytics_Solution_Generating_the_Synthetic_Month.ipynb
REST = $$(ls *.ipynb | grep -v $(FIRST))

.PHONY: help setup install hooks lint format notebooks run-notebooks check

help:
	@grep -E '^[a-z-]+:' $(MAKEFILE_LIST) | cut -d: -f1

setup: install

install:
	uv sync --locked

hooks:
	$(BIN)/pre-commit install

lint:
	$(BIN)/ruff check .
	$(BIN)/ruff format --check .

format:
	$(BIN)/ruff check --fix .
	$(BIN)/ruff format .

notebooks:
	cd notebooks && $(BIN)/jupyter execute --inplace $(FIRST) && $(BIN)/jupyter execute --inplace $(REST)

run-notebooks:
	cd notebooks && $(BIN)/jupyter execute $(FIRST) && $(BIN)/jupyter execute $(REST)

check: lint run-notebooks
