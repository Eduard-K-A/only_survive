# ONLY SURVIVE — developer commands. Override the Godot binary with: make test GODOT=/path/to/godot
GODOT ?= godot
SRC_DIRS := scripts scenes tests tools
GDUNIT := addons/gdUnit4/runtest.sh
SCENE ?= res://scenes/main.tscn

.PHONY: help import lint format format-check test smoke check hooks apk

help:
	@echo "make import        Import project headless (S1)"
	@echo "make lint          gdlint + format check (S2)"
	@echo "make format        Auto-format GDScript"
	@echo "make test          Run GdUnit4 tests headless (S3)"
	@echo "make smoke         Run SCENE headless for ~10 s, fail on errors (S4)"
	@echo "make check         import + lint + test + smoke (what CI runs)"
	@echo "make hooks         Install the git pre-commit hook"

import:
	$(GODOT) --headless --path . --import

lint: format-check
	gdlint $(SRC_DIRS)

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

apk:
	@echo "Not available yet: needs the Android export preset (roadmap task 2.8)."
	@exit 1
