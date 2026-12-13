# ONLY SURVIVE — developer commands. Override the Godot binary with: make test GODOT=/path/to/godot
GODOT ?= godot
SRC_DIRS := scripts scenes tests tools
GDUNIT := addons/gdUnit4/runtest.sh
SCENE ?= res://scenes/main.tscn

.PHONY: help import lint format format-check test smoke check check-release hooks sim apk

help:
	@echo "make import        Import project headless (S1)"
	@echo "make lint          gdlint + format check (S2)"
	@echo "make format        Auto-format GDScript"
	@echo "make test          Run GdUnit4 tests headless (S3)"
	@echo "make smoke         Run SCENE headless for ~10 s, fail on errors (S4)"
	@echo "make check         import + lint + test + smoke (what CI runs)"
	@echo "make check-release check + fail on placeholder (_ph) assets"
	@echo "make hooks         Install the git pre-commit hook"
	@echo "make sim RUNS=200  Balance simulator summary + reports/sim.csv"

import:
	$(GODOT) --headless --path . --import

lint: format-check
	gdlint $(SRC_DIRS)
	python3 tools/check_strings.py
	python3 tools/check_assets.py

# Release-only checks: also fails on placeholder (_ph) assets referenced anywhere (D-058).
check-release: check
	python3 tools/check_assets.py --release

format:
	gdformat $(SRC_DIRS)

format-check:
	gdformat --check $(SRC_DIRS)

test:
	GODOT_BIN="$$(command -v $(GODOT) || echo $(GODOT))" bash $(GDUNIT) --headless --ignoreHeadlessMode -a res://tests

smoke:
	@out="$$($(GODOT) --headless --path . $(SCENE) --quit-after 600 2>&1)"; \
	if echo "$$out" | grep -E "ERROR|WARNING"; then echo "Smoke test failed: $(SCENE)"; exit 1; else echo "Smoke OK: $(SCENE)"; fi

check: import lint test smoke

hooks:
	git config core.hooksPath .githooks
	@echo "Pre-commit hook installed (.githooks/pre-commit)"

RUNS ?= 200
SEED ?= 1

sim:
	$(GODOT) --headless --path . -s res://tools/sim_run.gd -- --runs $(RUNS) --seed $(SEED)

apk:
	@echo "Not available yet: needs the Android export preset (roadmap task 2.8)."
	@exit 1
