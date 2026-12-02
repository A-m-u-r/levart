#################################################################################
# GLOBALS                                                                       #
#################################################################################
VENV := .venv

ifeq ($(OS),Windows_NT)
   BIN=$(VENV)/Scripts
else
   BIN=$(VENV)/bin
endif

export PATH := $(BIN):$(PATH)

PROJECT_NAME = levart_web_app
PROJECT = src

#################################################################################
# COMMANDS                                                                      #
#################################################################################

.venv:
	poetry install --no-root -vv
	poetry check

## Install Python Dependencies by poetry
setup: .venv

## Delete all compiled Python files
clean:
	find . -type f -name "*.py[co]" -delete
	find . -type d -name "__pycache__" -delete
	rm -rf ".mypy_cache"
	rm -rf ".pytest_cache"
	rm -rf $(VENV)

# Format

isort_fix: .venv
	poetry run isort $(PROJECT)

black: .venv
	poetry run black $(PROJECT) $(TESTS)

## Format code using isort and black
format: isort_fix black

# Lint

isort: .venv
	poetry run isort --check $(PROJECT)

flake: .venv
	poetry run flake8 $(PROJECT)

mypy: .venv
	poetry run mypy $(PROJECT)

pylint: .venv
	poetry run pylint $(PROJECT)

# Test

.pytest:
	poetry run pytest

test: .venv .pytest

# Safety

safety: .venv
	poetry run safety check

## Lint using flake8 and other linters
lint: isort flake mypy pylint

## Run all
all: clean setup lint
