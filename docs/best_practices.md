# Industry Best Practices — how ONLY SURVIVE applies them

> These are the standards this project follows. Each practice links to where it is enforced. If a practice and a task conflict, raise it; don't silently skip it.
> Sources: common practice at indie and mobile studios, Game Accessibility Guidelines (gameaccessibilityguidelines.com), Google Play and Apple guidelines, Semantic Versioning, Keep a Changelog, Conventional Commits.

## 1. Production & planning

| # | Practice | What it means here | Enforced in |
|---|---|---|---|
| BP-01 | **Pillars as a decision filter** | Every feature or change must serve at least one GDD pillar (Readable chaos, Fast decisions, Short sessions, Run variety, Persistent motivation, Mobile-first, Expandable content) and harm none. If it doesn't, it goes to the backlog | decisions.md D-050; PR template |
| BP-02 | **Industry milestones** | Concept → Prototype (graybox) → Vertical slice → Alpha (feature complete) → Beta (content complete, bug fixing) → Release candidate → Gold → Live | roadmap.md §0 milestone map |
| BP-03 | **Find the fun first** | Prove the core loop with shapes before any final art or meta systems. Set kill or pivot criteria in advance | roadmap P3 stop rule |
| BP-04 | **Risk-first ordering** | Tackle the highest-uncertainty items earliest: feel, performance at density, iOS signing, save integrity | risk_register.md; roadmap order |
| BP-05 | **Timebox and buffer** | Every phase has a timebox. Plan with **20–30% buffer**. A slipping phase triggers the cut list, never crunch | roadmap §0; backlog.md cut list |
| BP-06 | **MoSCoW scope plus an ordered cut list** | Must / Should / Could / Won't. Cuts are chosen in advance, in order, so cutting is a quick lookup, not a debate | backlog.md |
| BP-07 | **Feature freeze, then content freeze** | Alpha = feature freeze. Beta = content freeze. RC = code freeze (blocker fixes only) | roadmap P7–P9 |
| BP-08 | **Retrospective at every gate** | What went well, what didn't, what we change. Three bullets each, in `docs/retros/` | roadmap §13; retro template below |
| BP-09 | **Living documents with owners** | Every doc has an owner and a last-reviewed date. The GDD changes through decisions.md, never silently | decisions.md; doc headers |
| BP-10 | **Sustainable pace** | A solo developer is the single point of failure. Protected art days, no crunch, a weekly review. Burnout is tracked as a risk | risk_register R-01 |

## 2. Design

| # | Practice | What it means here | Enforced in |
|---|---|---|---|
| BP-20 | **Data-driven tuning** | Numbers live in `.tres` files. Designers tune without touching code | architecture.md; S5 |
| BP-21 | **One variable family per balance change** | Change, measure (simulator and playtest), log. Never several at once | balance_log.md |
| BP-22 | **Game feel ("juice")** | Hit flash, hit-stop, screen shake (toggleable), squash/stretch, layered SFX, haptics. Budgeted in P7 and prototyped in P3 | roadmap 3.4, 7.3 |
| BP-23 | **First-time user experience (FTUE)** | First 60 seconds: teach move → XP → upgrade by doing, not text walls. Measure time to first level-up and whether the first run is finished | roadmap 6.5; playtest protocol |
| BP-24 | **Fair randomness** | Seeded RNG; caps on bad luck (for example, guaranteed coin drop if none in N kills, a fallback upgrade card); disclosed odds for any random reward | balance_data.md; D-032 |
| BP-25 | **Ethical monetization, even in future** | No dark patterns, no paid loot boxes, odds disclosed. Monetization only after retention is proven (post-MVP) | decisions D-002, D-032 |

## 3. Engineering

| # | Practice | What it means here | Enforced in |
|---|---|---|---|
| BP-30 | **Trunk-based development** | Short-lived `feature/<id>-<slug>` branches (≤ 2–3 days), squash-merged to `main`. `main` is always releasable | release_process.md |
| BP-31 | **Conventional Commits** | `feat:`, `fix:`, `test:`, `docs:`, `chore:`, `perf:`, `refactor:`, `art:`, `audio:`, `balance:`. Plain, descriptive, no AI trailers | CLAUDE.md; release_process.md |
| BP-32 | **CI on every PR, green main** | Import, format, lint, tests, build. Red blocks merge | roadmap §1.5 |
| BP-33 | **Tests first on rules** | Maths, economy and save code: test first. Every bug fix starts with a failing regression test | roadmap §1.4 |
| BP-34 | **Code review checklist** | The PR template lists the sanity checks S1–S9, pillar impact, performance impact and save impact | .github/pull_request_template.md |
| BP-35 | **Architecture Decision Records** | Significant technical choices are recorded with context, options and consequences | decisions.md |
| BP-36 | **Performance budgets from day one** | FPS, frame time, draw calls, memory and enemy caps, measured weekly on the lowest-end device | acceptance §E; device_log.md |
| BP-37 | **Determinism and reproducible bugs** | Build number + seed + steps in every bug report | qa_process.md |
| BP-38 | **Localization-ready from the start** | All player-facing text goes through `tr()` with keys in a CSV, even if only English ships. Retrofitting this later is costly | D-053; CLAUDE.md |
| BP-39 | **Save versioning and migrations** | `schema_version`, ordered migrations, fixture tests for every version shipped | architecture.md |
| BP-40 | **Feature flags** | Unfinished or experimental features sit behind `BalanceConfig`/`Debug` flags, never half-visible in builds | architecture.md |
| BP-41 | **Dependencies pinned** | Godot, GdUnit4, gdtoolkit, MCP servers and export templates at exact versions, upgraded only deliberately | toolchain.md |

## 4. Art & audio

| # | Practice | What it means here | Enforced in |
|---|---|---|---|
| BP-50 | **Art bible before production** | Style is locked on a vertical slice and tested on device | roadmap P1 |
| BP-51 | **Asset pipeline and naming** | Fixed sizes, naming, export presets, automated asset lint | toolchain.md; roadmap 1.6 |
| BP-52 | **Asset ledger** | Every asset: source, author, licence, AI use, status. Needed for legal review and store questionnaires | asset_ledger.md |
| BP-53 | **Placeholder discipline** | Placeholders are visibly marked (magenta outline or `_ph` suffix) and a CI check blocks them in release builds | qa_process.md; RC checklist |
| BP-54 | **Audio standards** | OGG, loudness about −16 LUFS for music, mixer buses, cap on duplicate SFX, everything mutable | workflow §8 |

## 5. QA

| # | Practice | What it means here | Enforced in |
|---|---|---|---|
| BP-60 | **Severity × priority triage** | S1 Blocker / S2 Critical / S3 Major / S4 Minor / S5 Polish, with P1–P3 priority. Triaged daily in beta | qa_process.md |
| BP-61 | **Standard bug report** | Title, build, device/OS, seed, steps, expected, actual, frequency, evidence | .github/ISSUE_TEMPLATE/bug.md |
| BP-62 | **Device matrix** | Lowest supported, mid-range, flagship, older iPhone, Dynamic Island iPhone, 3 aspect ratios | acceptance; workflow §10 |
| BP-63 | **Regression and smoke suites** | Automated suite on every PR; a 15-minute manual smoke checklist before every external build | qa_process.md |
| BP-64 | **Structured playtests** | Same script and same questions each time, results kept for comparison | roadmap §12 |

## 6. Accessibility (target: Game Accessibility Guidelines **Basic** tier, plus selected Intermediate)

| # | Practice | Enforced in |
|---|---|---|
| BP-70 | Never use colour alone; add shape and label (colour-blind safe) | acceptance §C |
| BP-71 | Readable text sizes; high-contrast UI; scalable joystick | acceptance §C |
| BP-72 | Reduce or disable shake, flash and damage numbers; no flashing above 3 Hz | acceptance §C |
| BP-73 | Separate volume sliders; subtitles/captions are not needed (no dialogue) | settings task 6.3 |
| BP-74 | One-thumb play; left-handed option; pause anywhere | D-020 |
| BP-75 | Remappable or scalable touch controls; generous touch targets (≥ 48 dp) | acceptance §C |

## 7. Legal, store & business

| # | Practice | Enforced in |
|---|---|---|
| BP-80 | **Trademark and name check** before committing to a title (stores, USPTO/WIPO search, domain) | legal_and_store.md; O-003 |
| BP-81 | **Licence hygiene**: every font, asset and library has its licence recorded; third-party notices screen in Settings | asset_ledger.md; legal_and_store.md |
| BP-82 | **Privacy by design**: collect nothing. The privacy policy and store forms state that truthfully | D-002 |
| BP-83 | **Age rating** (IARC on Play, Apple questionnaire) answered honestly; avoid "child-directed" unless intended | legal_and_store.md |
| BP-84 | **Signing keys**: upload key and keystore backed up in 2 places off-repo, documented recovery | release_process.md |
| BP-85 | **3-2-1 backups** for art sources and keys: 3 copies, 2 kinds of media, 1 off-site (GitHub LFS counts as one) | release_process.md |
| BP-86 | **Market early**: store page and pre-registration once the vertical slice is ready; devlog or short gameplay clips; press kit before launch | legal_and_store.md marketing track |
| BP-87 | **App Store Optimization (ASO)**: keyword research, icon A/B tests (Play store listing experiments), screenshots from real gameplay | legal_and_store.md |

## Retrospective template (`docs/retros/YYYY-MM-DD-<phase>.md`)

```
# Retro: <phase> (<date>)
Gate result: pass | pass-with-follow-ups | fail
Went well: (3 bullets)
Didn't go well: (3 bullets)
Change for next phase: (max 3, each becomes a task or a decision row)
Estimate vs actual: planned X weeks, took Y weeks
```
