# CLAUDE.md — Only You Survive (Godot 4.8)

## Project
Portrait, offline, single-player survivors-like for Android + iOS.
Source of truth: docs/PROJECT_HANDOFF.md (Part C = GDD; Part A §A.3 = locked decisions).
Toolchain and art pipeline: docs/toolchain.md. UI designs: Figma file linked in README.

## Tech rules
- Godot 4.8 stable (exact version in docs/toolchain.md). Mobile renderer. 1080x1920 portrait.
- GDScript only, fully statically typed (typed vars, params, returns). No C#.
- Gameplay logic never depends on UI. Cross-system communication via EventBus signals.
- All tunable numbers live in Resource (.tres) data classes. No magic numbers in scripts.
- Pool frequently spawned nodes (enemies, projectiles, pickups, damage numbers).
- One seeded RandomNumberGenerator per run (seed exposed in debug builds).
- Saves: user://profile.json, schema_version, atomic write (tmp -> rename) + .bak. Settlement idempotent via run_id.

## Art
- Made in Krita (sources in art_src/, .kra via LFS) and Figma (UI). Linear filtering; never mix with pixel art.
- Names: chr_hero_run_03.png, enm_tank_death_05.png, ico_upg_magnet.png, ui_btn_primary_pressed.png
- AI art only for moodboards/placeholders; log any AI use per asset.

## Folder layout
scenes/ scripts/{managers,player,enemies,combat,pickups,upgrades,ui}/
resources/{heroes,weapons,enemies,waves,biomes,upgrades,equipment,rewards}/
assets/ art_src/ (not exported) tests/ tools/ docs/ addons/

## Never without asking
- Edit project.godot or export presets
- Add plugins/addons, SDKs, network, ads, IAP, analytics
- Touch keystores, signing, provisioning, store credentials (never commit secrets)
- Change save schema without a migration + test

## Definition of done (every task)
1. Plan proposed and approved
2. Code typed, lint clean (make lint)
3. Tests added/updated and passing (make test)
4. Scene launched with zero errors; screenshot if UI
5. Report: files changed, behaviour, tests, assumptions, risks, manual test steps

## Git
- Plain descriptive commit messages. No AI co-author/contributor trailers.
