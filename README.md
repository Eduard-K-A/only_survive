# ONLY SURVIVE

Portrait, offline, single-player survivors-like for Android and iOS, built with Godot 4.8.

## Setup

1. Install Godot 4.8 stable (exact version in `docs/toolchain.md`), Git LFS, Krita.
2. `git lfs install` then clone this repo.
3. Godot Project Manager → **Import** → select `project.godot`.

## Docs

- `docs/roadmap.md`: phase-by-phase plan, gates, tests, sanity checks (**start here**)
- `docs/decisions.md`: locked/proposed/open decisions (overrides the GDD)
- `docs/gdd_mvp.md`: game design document · `docs/balance_data.md`: numbers · `docs/equipment_spec.md`
- `docs/architecture.md`: modules, autoloads, signals, save schema · `docs/acceptance.md`: checklists
- `docs/best_practices.md`: industry practices we follow · `docs/qa_process.md` · `docs/release_process.md` · `docs/legal_and_store.md`
- Trackers: `docs/risk_register.md`, `docs/backlog.md`, `docs/asset_ledger.md`, `docs/device_log.md`, `docs/balance_log.md`, `CHANGELOG.md`
- `docs/toolchain.md`: pinned versions · `docs/workflow.md`: production background · `docs/PROJECT_HANDOFF.md`: original archive
- `CLAUDE.md` — rules for AI agents working in this repo
- Figma: https://www.figma.com/design/HQE9LqTSW5MWAe69Km0LXK/only-you-survive

## Layout

`scenes/` `scripts/` `resources/` (.tres data) `assets/` (exported art/audio) `art_src/` (Krita sources, not exported) `tests/` `tools/` `docs/` `addons/`
