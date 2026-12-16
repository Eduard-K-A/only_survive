# CLAUDE.md — ONLY SURVIVE (Godot 4.8)

## Project
Portrait, offline, single-player survivors-like for Android + iOS.
Read before any task: docs/roadmap.md (what to do next, gates, sanity checks) and docs/architecture.md.
Precedence on conflict: docs/decisions.md > docs/roadmap.md > docs/gdd_mvp.md > docs/workflow.md.
Numbers: docs/balance_data.md (then .tres). Checklists: docs/acceptance.md. Tools: docs/toolchain.md.
Equipment: docs/equipment_spec.md. Practices: docs/best_practices.md (BP-xx). QA: docs/qa_process.md. Git/release: docs/release_process.md. UI designs: Figma file linked in README. Art style: docs/art_bible.md.
docs/PROJECT_HANDOFF.md is an archive. Do not load it unless asked.

## Agents and models
- Main session is locked to Opus 5.5, effort low. Spawn other agents only per docs/agent_usage.md (D-069): scope decides, cheapest model that does the job. Pool routing (Claude, cloud sessions, Codex): docs/model_budget.md (D-077).

## Tech rules
- Godot 4.8 stable (exact version in docs/toolchain.md). Mobile renderer. 1080x1920 portrait.
- GDScript only, fully statically typed (typed vars, params, returns). No C#.
- Gameplay logic never depends on UI. Cross-system communication via EventBus signals.
- All tunable numbers live in Resource (.tres) data classes. No magic numbers in scripts.
- Pool frequently spawned nodes (enemies, projectiles, pickups, damage numbers).
- One seeded RandomNumberGenerator per run (seed exposed in debug builds).
- All player-facing text via tr() keys in localization/strings.csv (D-053). No hard-coded UI strings.
- Placeholder assets use the _ph suffix (D-058).
- Saves: user://profile.json, schema_version, atomic write (tmp -> rename) + .bak. Settlement idempotent via run_id.

## Art
- All art and agent rules in one place: docs/art_rules.md.
- Style: docs/art_bible.md (D-066), hand-inked chibi dark fantasy, grayscale + meaningful accents. Plan: docs/plans/P1-art-and-animation.md.
- Every image generation and every animation pose is made with Codex image_gen (`codex exec`, references attached), never another image tool (D-081). Claude orchestrates (D-064); Krita for cleanup (sources in art_src/, .kra via LFS); Figma for UI. Linear filtering; never mix with pixel art.
- Names: chr_hero_run_03.png, enm_tank_death_05.png, ico_upg_magnet.png, ui_btn_primary_pressed.png
- Image prompts are always descriptive, detailed and accurate: follow the 8-part prompt rule in docs/plans/P1-art-and-animation.md §3 (D-070).
- Log every asset in docs/asset_ledger.md with tool and model. Never prompt with or trace other games' assets or names.
- Art first, code later (D-065): art and animation work touches only tools/art/, art_src/, assets/, docs/ and Figma. Wire a set into the game only after the developer approves it in chat. Every generated or assembled image is checked by the asset inspector on Codex, tools/art/inspect.sh (D-072, D-080); every set passes the art-reviewer agent before the developer sees it.

## Folder layout
scenes/ scripts/{managers,player,enemies,combat,pickups,upgrades,ui}/
resources/{heroes,weapons,enemies,waves,biomes,upgrades,equipment,rewards}/
assets/ art_src/ (not exported) tests/ tools/ docs/ addons/

## Never without asking
- Edit project.godot or export presets. project.godot is kept in the format Godot writes itself (its own header comment, default values omitted), so opening the editor produces no diff. Don't add comments to it; this note lives here instead
- Add plugins/addons, SDKs, network, ads, IAP, analytics
- Touch keystores, signing, provisioning, store credentials (never commit secrets)
- Change save schema without a migration + test

## Definition of done (every task): see roadmap.md §1.3 sanity checks S1-S9
1. Plan proposed and approved
2. Code typed, lint clean (make lint)
3. Tests added/updated and passing (make test)
4. Scene launched with zero errors; screenshot if UI
5. Report: files changed, behaviour, tests, assumptions, risks, manual test steps

## Git
- Branch feature/<issue>-<slug>; squash-merge to main; main always green (D-051).
- Conventional Commits: feat|fix|test|docs|chore|perf|refactor|art|audio|balance|ci(<scope>): summary.
- Commits authored by the developer. No AI co-author/contributor trailers.
- Update CHANGELOG.md in the same PR. Fill in .github/pull_request_template.md.
