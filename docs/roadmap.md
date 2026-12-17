# Roadmap — ONLY SURVIVE (MVP)

> **The execution plan.** It says what to build, in what order, how to check it, and when a phase is done.
> What the game is: `gdd_mvp.md` · decisions: `decisions.md` · numbers: `balance_data.md` · code structure: `architecture.md` · checklists: `acceptance.md` · tools: `toolchain.md` · background: `workflow.md`.
> Precedence on conflict: **decisions.md > roadmap.md > gdd_mvp.md > workflow.md**.
> Practices: `best_practices.md` (BP-xx). Process: `qa_process.md`, `release_process.md`. Live trackers: `risk_register.md`, `backlog.md`, `asset_ledger.md`, `device_log.md`, `balance_log.md`, `CHANGELOG.md`. Business: `legal_and_store.md`.

---

## 0. How to use this roadmap

- Work **one phase at a time** and **one task at a time**. A task is an issue-sized unit (≤ ~300 changed lines).
- Every phase has the same seven parts: **Goal · Entry criteria · Tasks · Tests · Sanity checks · Evaluation · Exit gate**, plus **Stop rules**.
- A phase is **done only when its exit gate passes**. Write the result in the Phase Log (§13) with the date, evidence and decision (pass / pass-with-follow-ups / fail).
- If an exit gate fails, **do not start the next phase.** Apply the phase's stop rule.
- Phases may overlap only where marked **∥** (for example, art P1 alongside code P2/P3). Code never waits on final art; it uses shapes or placeholders.

### Milestone map (industry terms, BP-02)

| Industry milestone | Our gate | Tag |
|---|---|---|
| Concept / pre-production | P0 exit | — |
| Prototype ("find the fun") | P3 exit | `v0.3.0-graybox` |
| Vertical slice | P1 + P4 exit (one biome fully playable with final art) | `v0.5.0-slice` |
| Alpha (feature complete, **feature freeze**) | P7 exit | `v0.8.0-alpha` |
| Beta (content complete, **content freeze**, bug fixing) | P8 | `v0.9.0-beta.N` |
| Release candidate (**code freeze**) | P9 | `v1.0.0-rc.N` |
| Gold / launch | P9 exit → P10 | `v1.0.0` |

### Timeboxes

The week estimates include a **20–30% buffer** (D-052). If a phase runs past 120% of its timebox, apply the cut list in `backlog.md` top-down and record it in `decisions.md`. Never crunch.

### Every phase gate also requires

- [ ] Retrospective written in `docs/retros/` (D-055)
- [ ] `risk_register.md` reviewed; every risk scoring ≥ 6 has a mitigation task
- [ ] `CHANGELOG.md` updated and the milestone tag pushed (where listed)

### Status board

| Phase | Name | Weeks (est.) | Status |
|---|---|---|---|
| P0 | Pre-production & scope lock | 1–2 | **In progress** |
| P1 | Style lock & vertical-slice art ∥ | 2–4 | **In progress** (style, hero, Chaser, Runner in game; Speedster art approved) |
| P2 | Foundation, tooling & CI | 2–4 | Partially done (skeleton) |
| P3 | Graybox core loop | 5–8 | Built (#1); exit gate (playtest) pending |
| P4 | Run flow, economy, save, equipment | 8–12 | Built (#1); exit gate pending |
| P5 | Full assets & audio ∥ | 9–16 | Not started |
| P6 | UI integration & art pass | 13–17 | Partly done (6.3–6.5 in #1) |
| P7 | Alpha: balance, performance, polish | 17–20 | Partly done (7.2–7.5 in #1) |
| P8 | Beta | 20–24 | Not started |
| P9 | Release candidate & store submission | 24–26 | Not started |
| P10 | Launch & live ops | 26+ | Not started |

---

## 1. Quality system (applies to every task in every phase)

### 1.1 Definition of Ready (before a task starts)

A task brief (GitHub issue) has all of these:
- **Goal**: one system or feature.
- **Context**: the modules, signals and data classes it touches (by name).
- **Files allowed to change**, and **non-goals**.
- **Acceptance criteria**: testable bullets.
- **Tests to add**: named.
- **Verification**: which scene to launch and what to look at.
- **Dependencies** done (task IDs).

Template: `workflow.md` §7.2.

### 1.2 Task loop

1. Claude reads `CLAUDE.md`, the brief and the relevant files, then **proposes a plan**. The developer approves.
2. Claude writes **tests first** for any maths, economy or save logic (red → green).
3. Claude implements on a feature branch.
4. Claude runs the **sanity checks (§1.3)** and reports.
5. The developer reviews, playtests, then squash-merges. Review is mandatory for economy, save and gameplay feel.

### 1.3 Sanity checks — every task, before asking for review

| # | Check | Command / method |
|---|---|---|
| S1 | Project imports with zero errors | `make import` (headless) |
| S2 | Lint and format clean | `make lint` |
| S3 | All tests pass | `make test` |
| S4 | Touched scene launches with zero errors or warnings for 10 s | `make smoke SCENE=…` |
| S5 | No new magic numbers (values come from Resources) | review plus grep |
| S6 | Typed: no untyped `var`, parameters or returns | gdlint rule plus review |
| S7 | Gameplay does not reference UI nodes | review |
| S8 | Diff ≤ ~300 lines, or split | `git diff --stat` |
| S9 | Report written: files, behaviour, tests, assumptions, risks, manual steps | task report |
| S10 | Player-facing text goes through `tr()` keys (D-053) | review |
| S11 | Serves at least one pillar (D-050); CHANGELOG updated | PR template |

### 1.4 Test pyramid

| Level | What | Where | Runs |
|---|---|---|---|
| **Unit** (most) | Maths and rules: stats, damage, XP curve, upgrade generation, drops, rewards, settlement, save/migrate, purchases | `tests/unit/` | Every commit (CI) |
| **Integration** | A headless Run scene with a fixed seed for N simulated seconds; assert waves advanced, rewards once, no errors | `tests/integration/` | Every PR (CI) |
| **Simulation** | `tools/sim_run.gd`: 200 seeded bot runs → death wave, level timing, coins per run | `tools/` | Nightly or on balance PRs, from P4 |
| **Visual** | Screenshots at 16:9, 19.5:9, 20:9 | `tests/visual/` | UI PRs, from P6 |
| **Manual device** | Feel, readability, thermals, interruptions | Physical phones | Weekly, and at every gate |

**Regression suite:** every bug fix adds a failing test first. CI runs the whole suite on every PR, and **main must always be green.**

### 1.5 CI gates (GitHub Actions, from P2)

Every PR: LFS checkout → headless import → `gdformat --check` → `gdlint` → GdUnit4 unit + integration → debug APK artifact. A red CI blocks merge.

### 1.6 Evaluation cadence

| When | What | Output |
|---|---|---|
| Every task | Sanity checks S1–S9 | Task report |
| Weekly | Device check on the lowest-end phone: FPS at peak, a 10-minute play | `docs/device_log.md` row |
| Every phase end | Exit gate review against this roadmap | Phase Log entry (§13) |
| Every playtest | Protocol in §12 | `docs/playtests/YYYY-MM-DD.md` |

### 1.7 Metrics we track

| Metric | Source | Target |
|---|---|---|
| Time to first level-up | Debug overlay / sim | 15–20 s |
| Average death wave (new player) | Playtests / sim | 4–6 |
| FPS at 150 enemies (mid / low device) | Debug overlay | 60 / 30 stable |
| Frame time p95 | Godot profiler | < 16.6 ms |
| Memory over 20 min | Monitors | < 400 MB, flat |
| "Want another run?" | Playtest question | ≥ 4 of 5 testers say yes |
| CI pass rate on main | GitHub | 100% |
| Open blockers | Issues labelled `blocker` | 0 at each gate from P7 |

---

## P0 — Pre-production & scope lock

**Goal:** No open questions about the core loop. Numbers, screens and asset list are written down.

**Entry criteria:** ✅ Handoff read; tools installed (Godot 4.8, Krita, Git LFS, Xcode 27.1, adb); repo skeleton pushed.

**Tasks**

| ID | Task | Owner | Depends on |
|---|---|---|---|
| 0.1 | Split the handoff into `gdd_mvp.md`, `workflow.md`, `architecture.md`, `acceptance.md`, `decisions.md` | Claude | — ✅ |
| 0.2 ✅ | Approve or edit every **Proposed** decision (O-005), including `equipment_spec.md` | Dev | 0.1 |
| 0.3 ✅ | Approve or edit `balance_data.md` starting values | Dev | 0.1 |
| 0.4 ✅ | Decide the Play account type: personal (D-060) | Dev | — |
| 0.5 | Check store and domain availability for "Only Survive" (O-003) | Dev | — |
| 0.6 | Wireframes at 1080×1920 in Figma: Hub, Inventory, Item detail, HUD, Level-Up, Pause, Wave toast, Results, Permanent Upgrades, Stats, Settings, Tutorial overlay | Dev (Claude reviews with ui-review skills) | — |
| 0.7 | Screen-flow diagram: Boot → Hub ↔ (Inventory, Upgrades, Stats, Settings) → Run (HUD ↔ Level-Up ↔ Pause) → Results → Hub / Run Again | Dev / Claude | 0.6 |
| 0.8 | Asset list and ledger (`docs/asset_ledger.md`): id, type, states, size, status, author, licence, AI use | Claude drafts, Dev owns | — |
| 0.9 | Create accounts: deferred by D-061 (Play Console by the start of P7, Apple by the start of P8) | Dev | — |
| 0.10 | Trademark and store name search for "Only Survive" (legal_and_store.md) | Dev | — |
| 0.11 | Set GitHub branch protection on `main` (PR + CI required) and labels (sev, prio, area) | Dev | — |
| 0.12 | Fill in `asset_ledger.md` from workflow §5.3; first pass of `risk_register.md` scores | Claude drafts, Dev approves | 0.8 |

**Tests:** none (no code yet).

**Sanity checks**
- Every doc's internal links resolve, and no doc contradicts `decisions.md`.
- Every GDD §20 item maps to a phase in `acceptance.md`.

**Evaluation:** Claude reviews the wireframes against GDD §21 and `acceptance.md` §C (touch targets, safe areas, pause placement) and lists the issues found.

**Exit gate (all must pass)**
- [ ] No **Proposed** or **Open** rows remain except O-002 and O-004 (owned by P1/P2).
- [ ] `balance_data.md` approved.
- [ ] Wireframes for all 12 screens exist and pass the review.
- [ ] Asset ledger exists.
- [ ] Must / Should / Won't frozen. Anything new goes to `docs/backlog.md`.

**Stop rule:** if a core-loop question is still open, P3 does not start. P1 and P2 may continue.

---

## P1 — Style lock & vertical-slice art ∥ (runs alongside P2/P3)

**Goal:** One readable, original art style proven on a real phone.

**Entry criteria:** P0 tasks 0.2 and 0.3 done (sizes and roles known).

**Tasks**

| ID | Task | Owner |
|---|---|---|
| 1.1 ✅ (art_bible.md, D-066/D-068) | One-page style bible (workflow §5.1): palette, 6 px outline at 256 px, flat + 1 shadow + 1 highlight, top-left light, proportions | Dev |
| 1.2 | Figma: colour and text styles, the base UI-kit primitives (panel, button ×3 states, card, bar) | Dev (Claude can scaffold via Figma tools) |
| 1.3 | Hero design: 4–6 thumbnails → silhouette test at 64 px → final (O-002) | Dev |
| 1.4 | Chaser and Runner designs (silhouette-distinct) | Dev |
| 1.5 | Slice set: hero idle and run, Chaser and Runner move/hit/death, XP gem, coin, Jungle A ground and 4 props, HP/XP bars, joystick, one upgrade card | Dev |
| 1.6 | Krita export preset and naming check script (`tools/check_assets.gd`, or a Python lint for names and sizes) | Claude |
| 1.7 ⚑ (scene built; device gate pending) | `test_density.tscn`: 100+ animated enemies on Jungle A | Claude |
| 1.8 | Elite knight (D-078): animation set (walk, telegraph, attack, hit, death), then lunge behaviour after the values are approved | Claude (art), Dev approves |
| 1.9 | Boss (D-079): design sheet and animation set (idle, walk, 2 telegraphs, slam, phase change, death), then boss wave, attacks and HUD bar after the values are approved | Claude (art), Dev approves |

**Tests:** the asset-naming and size lint passes on `assets/` (runs in CI once P2 is done).

**Sanity checks:** each asset passes the silhouette test, uses the outline rule, exports at 2× size, and is logged in the ledger (including any AI use).

**Evaluation**
- Install on the **low-end phone**. Play the density scene at arm's length for 2 minutes.
- Can you spot the player within 0.5 s? Can you tell Chaser from Runner? Can you see pickups against the ground?
- Ask 2 people with no context the same three questions.

**Exit gate**
- [ ] Style bible approved.
- [ ] Slice readable on the low-end phone (all 3 questions: yes, for at least 2 of 3 people).
- [ ] FPS ≥ 55 in the density scene on the mid-range phone.

**Stop rule:** if the slice is not readable, revise the style (outline, contrast, ground value) **before** making any more assets. Never mass-produce an unproven style.

---

## P2 — Foundation, tooling & CI

**Goal:** A project that is tested, linted and built by CI, with a blank build running on Android and iPhone.

**Entry criteria:** ✅ Skeleton (project.godot, folders, LFS, CLAUDE.md).

**Tasks (in order)**

| ID | Task | Depends on |
|---|---|---|
| 2.1 ✅ | Pin and install **GdUnit4** in `addons/` (needs approval, D-013); one passing sample test | — |
| 2.2 ✅ | `Makefile`: `import`, `lint`, `format`, `test`, `smoke`, `apk`; a pre-commit hook (gdformat, gdlint); gdtoolkit pinned | 2.1 |
| 2.3 ✅ | GitHub Actions CI (§1.5) with a pinned Godot 4.8 headless build and export templates | 2.2 |
| 2.4 ✅ | Autoload stubs: `EventBus` (signals from architecture.md), `GameFlow`, `Profile`, `Economy`, `Audio`, `Debug` (needs approval: edits project.godot) | 2.1 |
| 2.5 ✅ | Data classes and wave-1 `.tres` files from `balance_data.md` | 2.4 |
| 2.6 ✅ | `Pool` utility plus tests | 2.4 |
| 2.7 ✅ | **Debug overlay early**: FPS, frame time, enemy count, node count, seed, and buttons for god mode, skip wave and add currency (dev builds only) | 2.4 |
| 2.8 ◐ | Android export preset (debug keystore only, outside Git) → APK on phone via adb | 2.3 |
| 2.9 | iOS export → Xcode → run on iPhone (dev signing) | 2.3 |
| 2.11 ✅ | Localization scaffolding: `localization/strings.csv`, `tr()` helper, lint check for hard-coded UI strings | 2.4 |
| 2.12 ✅ (build-number stamping moves to 2.8, with the export presets) | CI: build number stamping; `_ph` placeholder check on release export; asset-name lint | 2.3 |
| 2.10 | Godot MCP server proposal (pinned version, project-only scope) → developer approval → `.mcp.json` | — |

**Tests**
- Sample test.
- Pool acquire/release/reuse.
- Every `.tres` loads and validates its ranges (`test_data_validity`).
- `EventBus` declares every signal in architecture.md.

**Sanity checks:** S1–S9 on every task. CI passes on a PR that only changes a comment, which proves the pipeline works end to end.

**Evaluation**
- Time the loop: commit → CI result. Target under 10 minutes.
- Cold-start the blank build on both phones.

**Exit gate**
- [ ] CI is green on main and **blocks a deliberately failing test** (prove it once).
- [ ] Blank build runs on a physical Android phone **and** iPhone, in portrait, inside safe areas.
- [ ] Debug overlay shows FPS on device.
- [ ] `toolchain.md` has every exact version filled in.

**Stop rule:** iOS signing problems found here are cheap. Do not move to P3 with iOS unverified; plan risk §14 says to smoke test by week 3–4.

---

## P3 — Graybox core loop (shapes only)

**Goal:** Moving, shooting, spawning, levelling, and waves with coloured shapes. **Is it fun?**

**Entry criteria:** P2 exit passed; P0 decisions approved; balance data approved.

**Legend:** ✅ done · ◐ logic = rules done and unit-tested; the scene/node part still needs building and phone feel-testing.

**Tasks.** This is the reordered build order. Each task has its own tests and a ⚑ marks a checkpoint you play on the phone.

| ID | System | Acceptance criteria | Tests | Depends on |
|---|---|---|---|---|
| 3.1 ✅ | **StatAggregator** | base + permanent + equipment + run layers; add within a layer, multiply between layers; clamps | Table-driven stat tests | 2.5 |
| 3.2 ✅ (emulator; phone ⚑ pending, D-063) | **Joystick + PlayerController** ⚑ | Bottom-center floating zone, safe-area aware, analog, dead zone and radius from data, left-handed hook; camera follow; arena bounds | Vector maths, dead zone, clamp | 3.1 |
| 3.3 ✅ (emulator; phone pending, D-063) | **WeaponSystem** | Nearest target in range (squared distance), cooldown, pooled projectiles, pierce, spread for count > 1 | Targeting, cooldown timing | 3.1, 2.6 |
| 3.4 ✅ (emulator; phone ⚑ pending, D-063) | **EnemyController ×4** ⚑ | Steering to player, contact damage + player i-frames, hit flash, death → `enemy_killed`; Elite aura + telegraph | HP/damage, i-frames, elite multipliers | 3.1 |
| 3.5 ✅ (spawner node added with 3.4) | **EnemySpawner + WaveConfig** | Off-screen ring ≥ 600 px, interval clamp, mix weights, live cap, pooling, HP/damage scaling | Spawn distance, cap never exceeded, mix distribution (seeded) | 3.4 |
| 3.6 ✅ (emulator; phone pending, D-063) | **PickupSystem** | XP, coin, diamond, item pickups; magnet radius; pooled; seeded drop tables | Drop rates within ±1% over 100k rolls | 3.5 |
| 3.7 ✅ (emulator; phone ⚑ pending, D-063) | **RunManager state machine** ⚑ | D-022 states; exactly 45.0 active s; frozen on pause and level-up; transition non-blocking | Timer exactness, transitions, freeze | 3.5 |
| 3.8 ✅ (emulator; phone ⚑ pending, D-063) | **XP + UpgradeManager + Level-Up (graybox UI)** ⚑ | XP curve; 3 distinct eligible cards; stack caps; fallback card; queued multi-level-ups; same choices after pause | Candidate generation, caps, fallback, queue | 3.1, 3.7 |
| 3.9 ✅ (emulator; phone pending, D-063) | **Graybox HUD** | HP, timer, wave, coins, diamonds, pause button (functional) | — (visual) | 3.7 |
| 3.10 ✅ | **Integration test: seeded 3-wave run** | Headless, fixed seed: 3 waves advance, no errors, deterministic kill count | Integration | 3.1–3.9 |

**Sanity checks:** S1–S9; FPS on the debug overlay ≥ 55 on the mid-range phone with the wave cap reached (shapes only).

**Evaluation: graybox playtest (protocol §12)**
- 3–5 testers, 3 runs each, on your phone, graybox only.
- Measured: time to first level-up, death wave, runs played voluntarily.
- Asked: "Do you want another run?", "What felt bad?", "Which upgrade felt best and worst?"

**Exit gate**
- [ ] Every 3.x test passes in CI, and the seeded integration run is deterministic.
- [ ] Acceptance §A items marked [P3] ticked.
- [ ] **≥ 4 of 5 testers want another run.**
- [ ] First level-up 15–25 s; median death wave 3–7.
- [ ] 60 FPS mid-range with 150 shapes.

**Stop rule:** if fewer than 4 of 5 want another run, do **up to 2 tuning passes**, one variable family at a time (feel first: speed, i-frames, weapon cooldown, spawn rate). If it is still not fun after 2 passes, hold a design review of the core loop before P4. No art or economy work hides an unfun loop.

---

## P4 — Run flow, economy, save, equipment

**Goal:** The full meta loop survives an app kill at any moment without losing or duplicating anything.

**Entry criteria:** P3 exit passed.

**Tasks.** Save comes first, before anything that writes to it. ★ means tests come first and the developer must review.

| ID | System | Acceptance criteria | Tests | Depends on |
|---|---|---|---|---|
| 4.1 ✅ (pending dev review) | **Profile save** ★ | Schema v1 (architecture.md); atomic tmp → rename + `.bak`; corrupt → `.bak` → defaults; migration framework; integer currencies validated | Save/load round-trip, corrupt file, missing file, migration fixture, negative values rejected | P3 |
| 4.2 ✅ (pending dev review) | **Economy: run wallet + settlement** ★ | Run wallet (coins, diamonds, pending items); `settle(run_id)` banks everything and sets `last_settled_run_id` in the same write; repeat call is a no-op | Double settlement, settle-after-crash, every exit path (death, camp, restart, run-again) | 4.1 |
| 4.3 ✅ (emulator; phone pending, D-063) | **Wave-clear reward + toasts** | Once per wave; non-blocking; separate rare-drop toast | No duplicate on pause/resume or restart | 4.2, 3.7 |
| 4.4 ✅ (graybox; art in P5) | **BiomeManager** | A/B/C variant per wave; biome every 3 waves; rotation after 9; deterministic | Schedule table test | 3.7 |
| 4.5 ✅ (emulator; phone pending, D-063) | **Results screen + score + records** ★ | Score formula; best and lifetime stats updated; Bank/Return and Run Again both settle first | Records update, score maths | 4.2 |
| 4.6 ✅ (emulator; phone pending, D-063) | **Lifecycle & recovery** ★ | Auto-pause on focus loss; snapshot `pending_run` at wave clear and on background; recover on launch (D-041) | Kill-before/after-settle fixtures | 4.2 |
| 4.7 ✅ (emulator; phone pending, D-063) | **Permanent upgrade shop** ★ | Validate wallet and cap; atomic deduct + level + save; max-level state | No mutation on failure, cost curve, persistence | 4.1, 3.1 |
| 4.8 ✅ (emulator; phone pending, D-063) | **Equipment & inventory** ★ | `equipment_spec.md` in full | All spec tests | 4.2, 3.1 |
| 4.9 ✅ | **Hub (graybox)** | Stats strip shows aggregated values; Play; tabs navigate; slots open equip list | Navigation smoke | 4.7, 4.8 |
| 4.10 ✅ (emulator; phone pending, D-063) | **Pause overlay + run summary** | Freezes sim; restores level-up choices; Restart and Return confirm and settle (D-026) | Pause during level-up | 4.2 |
| 4.11 ✅ | **Simulator `tools/sim_run.gd`** | N seeded bot runs → CSV: death wave, level times, coins per run, upgrade picks | Runs headless in CI (small N) | 4.5 |

**Sanity checks:** S1–S9. For every ★ task, the developer reads the diff line by line.

**Evaluation**
- **Kill test matrix** (manual, on both phones): force-quit during a wave, during level-up, during pause, on the results screen before Bank, during Bank, and right after Bank. Relaunch each time and confirm the wallet is correct with no duplication. Record results in `docs/device_log.md`.
- Simulator baseline: run 200 sims and record the numbers in `balance_log.md`.

**Exit gate**
- [ ] Kill test matrix passes 6/6 on Android **and** iOS.
- [ ] Every ★ test in CI; acceptance §A [P4] items and §D ticked.
- [ ] Simulator baseline recorded.

**Stop rule:** any duplication or loss of currency or items is a **blocker**. Fix it (with a regression test) before anything else.

---

## P5 — Full assets & audio ∥ (overlaps P4–P6)

**Goal:** 100% of the asset ledger delivered, licensed and imported.

**Entry criteria:** P1 exit passed (style proven).

**Marketing (D-057):** once one biome has final art, set up the Play pre-registration and App Store pre-order pages and the press kit (`legal_and_store.md`).

**Order:** enemies + biome tints → pickups and icons → biome grounds, props, A/B/C layouts → UI kit (Figma) → VFX → hub character and camp → audio → store art (last, from real gameplay).

**Tasks:** one ledger row = one task. Claude builds `SpriteFrames`, atlases (max 2048), import presets, and audio buses with a duplicate-SFX cap.

**Tests:** asset lint (naming, size, power-of-two atlases, linear filter); every `SpriteFrames` has its required animations (`test_asset_completeness`); audio files are OGG at the correct sample rate.

**Sanity checks:** the density scene after every enemy or biome batch, on the phone; atlas count and memory checked in Godot Monitors.

**Evaluation:** a weekly readability check (the P1 questions) in a dense wave on each biome.

**Exit gate**
- [ ] Ledger 100% delivered, with licence and AI-use columns filled.
- [ ] All three biomes readable in a dense wave on the low-end phone.
- [ ] Memory and draw calls still within budget.

**Stop rule:** if the art falls more than 2 weeks behind, cut variants (for example, two biome layouts instead of three) before cutting quality. Log the cut in `decisions.md`.

---

## P6 — UI integration & art pass

**Goal:** Every screen finished, themed, safe-area correct, with no dead buttons.

**Entry criteria:** P4 exit passed; Figma UI kit done.

**Tasks**

| ID | Task |
|---|---|
| 6.1 | Shared Godot `Theme` from the Figma styles; reusable `Panel`, `PrimaryButton`, `UpgradeCard`, `StatRow`, `Toast`, `CurrencyChip`, `EquipSlot`, `ConfirmDialog`, `TabBar` |
| 6.2 | Implement the screens from Figma (Claude reads them via the Figma tools): Hub, Inventory, Item detail, HUD, Level-Up, Pause, Toasts, Results, Permanent Upgrades, Stats, Settings |
| 6.3 ✅ (emulator; phone pending, D-063) | Settings: volumes, vibration, damage numbers, shake, joystick size and side, reset save (with confirmation); all persist |
| 6.4 ✅ (emulator; phone pending, D-063) | Safe areas via `DisplayServer.get_display_safe_area()`; 16:9, 19.5:9, 20:9, Dynamic Island |
| 6.5 ✅ (emulator; phone pending, D-063) | First-run tutorial overlay: move, collect XP, pick an upgrade |
| 6.6 | Swap the graybox shapes for real art |

**Tests:** navigation test (every button leads somewhere); settings persistence; visual screenshots at 3 aspect ratios.

**Sanity checks:** S1–S9 plus a screenshot of every changed screen in the task report.

**Evaluation:** run `ui-design-review:review`, `ui-ux-behaves:review` and `design:accessibility-review` on each screen and fix everything rated high. Then a newcomer walkthrough of the full flow (`ui-ux-behaves:walkthrough`).

**Exit gate**
- [ ] Acceptance §C ticked on both phones.
- [ ] Zero dead buttons; the navigation test passes.
- [ ] Every screen reviewed, with no open high-severity UI issues.

**Stop rule:** none specific. Follow the quality system.

---

## P7 — Alpha: balance, performance, polish → feature freeze

**Goal:** Meets every acceptance criterion and the performance budget. Feature freeze at the end.

**Entry criteria:** P5 and P6 exit passed.

**Tasks**

| ID | Task |
|---|---|
| 7.1 | Balance passes with the simulator and playtests, **one variable family at a time**, each logged in `balance_log.md` |
| 7.2 | Profile on the low-end phone: pooling audit, atlases, off-screen processing disabled, damage-number cap; 30 FPS fallback mode |
| 7.3 ✅ (emulator; phone pending, D-063) | Feel polish: hit-stop on elite kills, toggleable shake, squash/stretch, damage flash, haptics |
| 7.4 ✅ (emulator; phone pending, D-063) | Accessibility: reduced shake/flash, shape + label rarity, left-handed joystick |
| 7.5 ✅ (emulator; phone pending, D-063) | Interruption handling: calls and notifications pause the game and resume cleanly |
| 7.6 | Tune the healing pickup (D-067) from playtest data |
| 7.7 | 20-minute thermal soak on each phone |

**Tests:** performance regression test: a seeded 150-enemy scene must stay under a frame-time threshold in CI (headless timing, used only as a trend). All earlier suites still green.

**Evaluation**
- Simulator: 200 runs per balance change, compared with the targets in balance_data.md.
- Playtest (§12) with 5 fresh testers.
- Profiler captures saved to `docs/perf/`.

**Exit gate**
- [ ] Every acceptance §A–§E box ticked.
- [ ] Balance targets met (first level-up, death wave, first purchase after 2–3 runs).
- [ ] Performance budget met on the mid-range phone (60) and the low-end phone (30), with a 20-minute soak.
- [ ] Zero open blockers. **Feature freeze declared**; anything new goes to the backlog.

**Stop rule:** if the performance budget is missed, lower the caps or simplify VFX before adding anything. Never ship below budget.

---

## P8 — Beta

**Goal:** Real players on real devices, no blockers, and the Play 14-day test if required.

**Entry criteria:** P7 exit passed. Testers recruited during P6 (20–25 if the Play account is personal).

**Tasks:** feedback form and in-game Feedback link; build number and seed on Results; internal tracks → closed/external (TestFlight Beta App Review); push 2–3 builds over 14 days; daily triage (Blocker / Major / Minor / Polish).

| Round | Length | Testers | Focus |
|---|---|---|---|
| Beta 1 | 1 week | 5–10 | Crashes, onboarding, controls, saves |
| Beta 2 | ≥ 14 days | 20–50 | Balance, economy, device spread, "one more run" |
| RC soak | 3–5 days | Core testers | Regression on the frozen build |

**Tests:** every reported bug gets a regression test before it is fixed.

**Evaluation:** crash-free sessions; an end-of-beta survey ("would you keep playing?" ≥ 60% yes); median session length and runs per session.

**Exit gate**
- [ ] Zero blockers; every acceptance box re-verified on physical Android **and** iOS.
- [ ] Play: ≥ 12 testers opted in for 14 consecutive days (personal accounts only); notes kept for the production-access form.

---

## P9 — Release candidate & store submission

**Goal:** Approved on both stores.

**Entry criteria:** P8 exit passed.

**Tasks:** follow workflow §12. In short: version 1.0.0 and tag `v1.0.0-rc1`; release presets strip debug; verify target SDK 36 and 16 KB pages; Xcode 26+ build; signed AAB with the upload key (outside Git, backed up twice); listings, privacy and rating forms; staged and phased rollout.

**Tests:** fresh install; upgrade over the beta build (migration); airplane mode; low storage; force-quit mid-settlement; iPad compatibility mode.

**Exit gate**
- [ ] Acceptance §F ticked (re-verified this week).
- [ ] Approved on both stores; known-good build and symbols archived.

---

## P10 — Launch & live ops

Follow workflow §13: watch vitals daily; halt the rollout on spikes; hotfix from the release tag; patch in 1–2 weeks; never ship SDK changes together with gameplay changes. Post-MVP order is in workflow §13.

---

## 12. Playtest protocol (P1, P3, P7, P8)

1. **Setup:** your phone, the build number and seed noted, and the tester has seen nothing before.
2. **Say only:** "Move with your thumb. Survive." No other help.
3. **Watch:** where they hesitate, what they tap that does nothing, and when they first understand levelling up.
4. **Measure:** time to first level-up, death wave, runs played, and whether they asked for "one more".
5. **Ask (in this order):** "Do you want another run?" (yes/no) · "What felt bad?" · "What was confusing?" · "Best and worst upgrade?"
6. **Record** in `docs/playtests/YYYY-MM-DD.md` using the same headings every time, so results can be compared.

## 13. Phase Log

| Date | Phase | Result | Evidence | Follow-ups |
|---|---|---|---|---|
| 2026-12-17 | P1 (partial) | **Pass with follow-ups:** developer tested the Boss and Tank on the Android emulator and reported all good for now | Developer confirmation in chat; Boss rules merged in #22 | Real phone check remains pending; Speedster (#2), Haunted Forest kit and density scene 1.7 device gate remain |
| 2026-12-15 | P1 | Hero, Chaser and Runner animation sets in the game; developer checked them on the Android emulator: good | #4, #5, #7, #8 | Tank, Elite, Boss; Speedster after GDD (#2); Haunted Forest kit; density scene 1.7 |
| 2026-12-14 | P2 | Android-first (D-063): Gradle debug APK (min 26, target 36) runs on the Pixel_10a emulator with zero errors; iOS 2.9 deferred | `make apk`, commit ad686dd | Real Android phone for the 2.8 gate |
| 2026-12-13 | P2 → P3 | **Deviation (approved by dev):** P3/P4 logic started while the P2 exit gate (device builds 2.8/2.9) is pending; no Mac access this week. All logic is unit-tested in CI | 108 tests green | Device builds before any P3 ⚑ checkpoint |
| 2026-12-13 | P0 | Best-practice process adopted (best_practices.md, D-050–D-059) | this commit | Dev approval |
| 2026-12-13 | P2 (partial) | Skeleton imported headless with zero errors (Godot 4.8) | commit "Add Godot 4.8 project skeleton…" | GdUnit4, CI, autoloads |
| 2026-12-13 | P0 0.1 | Docs split; contradictions resolved in decisions.md | this commit | Dev approval O-005 |

## 14. Change control

- Scope changes: add them to `docs/backlog.md` (Should / Won't), **never** mid-phase into the current task.
- Decision changes: a new row in `decisions.md` that supersedes the old one.
- Roadmap changes: edit this file in its own commit titled "Roadmap: …".
