# Decisions Log — ONLY SURVIVE

Every locked decision lives here. **This file overrides the GDD** (`gdd_mvp.md`) wherever the GDD says "recommended", "optional", "TBD" or conflicts.
Format: ID · decision · why · date · status. To change a decision, add a new row that supersedes the old one; never edit history.

Status: **Locked** (do not change without a new entry) · **Proposed** (Claude's proposal, awaiting developer approval) · **Open** (needs a decision by the phase named).

## Product

| ID | Decision | Why | Date | Status |
|---|---|---|---|---|
| D-001 | Title: **ONLY SURVIVE** (display uppercase; "Only Survive" in store metadata/bundle name) | Developer choice | 2026-12-13 | Locked |
| D-002 | Single-player, offline, portrait 9:16, Android + iOS. No backend, ads, IAP, analytics or accounts in MVP | Scope; store privacy simplicity | 2026-12-07 | Locked |
| D-003 | Original art only, chunky thick-outline cartoon style. Nothing copied from Brotato, Survivor.io or any other game | Legal; store review | 2026-12-07 | Superseded by D-066 (originality rule kept) |

## Engine & tooling

| ID | Decision | Why | Date | Status |
|---|---|---|---|---|
| D-010 | **Godot 4.8.stable.official.6b1d9928d**, Mobile renderer, Compatibility build as fallback test. Supersedes 4.7.x | Installed on dev Mac; no code existed yet | 2026-12-13 | Locked |
| D-011 | GDScript, fully statically typed; no C#. GDExtension only if profiling proves a need | iOS export maturity; agent readability | 2026-12-07 | Locked |
| D-012 | Art: **Krita** (all sprites, animation, environments, VFX, store art). UI: **Figma** (UI kit, icons, wireframes, styles) | Developer choice | 2026-12-13 | Amended by D-064 (AI agents produce, Krita for cleanup and touch-ups) |
| D-013 | Test framework: **GdUnit4** (pinned version, headless in CI). GUT not used | Closes "GdUnit4 or GUT"; GdUnit4 has headless CLI + rich assertions | 2026-12-13 | Locked |
| D-014 | Lint/format: gdtoolkit 4.x (`gdlint`, `gdformat`) in pre-commit and CI | Consistency for agent-written code | 2026-12-13 | Locked |
| D-015 | Balance numbers live in `docs/balance_data.md` (human source) → `.tres` Resources (runtime source). Once .tres exist, they are canonical and the doc is regenerated from them | Single source of truth; no magic numbers | 2026-12-13 | Locked |

## Gameplay (resolves GDD conflicts)

| ID | Decision | Why | Date | Status |
|---|---|---|---|---|
| D-020 | Joystick: **bottom-center**, safe-area aware, floating within a bottom zone; left-handed option shifts it. (GDD §4.1 "lower-left" is superseded by §21.3) | v2.0 UI spec is newer | 2026-12-13 | Locked |
| D-021 | Wave transition: **automatic and non-blocking** (GDD §21.6). 1.5 s toast; next wave after 1.5 s while combat continues. The §3.4 wave banner/summary is removed | Survival rhythm | 2026-12-07 | Locked |
| D-022 | Run state machine: `RUN_START → WAVE_ACTIVE ⇄ WAVE_TRANSITION`, overlays `LEVEL_UP` and `PAUSED` freeze sim + timer; `PLAYER_DEAD → RESULTS`. WAVE_TRANSITION does **not** freeze sim; it only holds spawning/timer | Merges GDD §3.2 and §22.3 | 2026-12-13 | Locked |
| D-023 | Wave timer counts **active time only**; level-up, pause and app background never consume it | GDD §3.3 | 2026-12-07 | Locked |
| D-024 | Healing pickup: **off by default** (data flag); decide in P7 playtests | Avoid luck-dependent survival | 2026-12-07 | Superseded by D-067 |
| D-025 | Upgrade rarity: **off in MVP** (all cards Common). Data field exists | GDD §6.5 says optional; reduces scope | 2026-12-13 | Locked |
| D-026 | Pause → "Return to Camp" **ends the run and settles it** exactly like death (coins/diamonds/items banked). "Restart Run" also settles first | No silent reward loss; one settlement path | 2026-12-13 | Locked |
| D-027 | Score = kills×10 + waves_completed×100 + survival_seconds×2 + coins_collected×5 (data-driven) | GDD §3.5 | 2026-12-07 | Locked |

## Economy & equipment (resolves §A.3 vs GDD Appendix A)

| ID | Decision | Why | Date | Status |
|---|---|---|---|---|
| D-030 | Equipment, inventory and item drops **are MVP** (overrides GDD Appendix A content baseline). Spec: `docs/equipment_spec.md` | §A.3 locked decision | 2026-12-07 | Locked |
| D-031 | 6 slots in data; **4 exposed**: weapon, head, body, boots | Scope | 2026-12-07 | Locked |
| D-032 | Diamond equipment boxes are **post-MVP**. In MVP diamonds are **earned, banked and displayed**, with no sink yet; the Hub shows a "coming soon" lock on the box | Keeps future sink without loot-box/odds work now | 2026-12-13 | Locked |
| D-033 | Duplicate equipment salvages into **coins** (no new currency) | Avoid a currency with no sink | 2026-12-13 | Locked |
| D-034 | Currencies are integers, validated non-negative on load | Save safety | 2026-12-07 | Locked |

## Save & platform

| ID | Decision | Why | Date | Status |
|---|---|---|---|---|
| D-040 | `user://profile.json`, `schema_version`, atomic write (tmp → flush → rename) + `.bak`; settlement idempotent via `run_id` / `last_settled_run_id` in the same write | Corruption & duplication safety | 2026-12-07 | Locked |
| D-041 | Mid-run app kill: on next launch, **recover the unbanked run wallet** (settle the snapshot); do not resume the run itself in MVP | Simpler than full run resume; never loses rewards | 2026-12-13 | Locked |
| D-042 | Android min SDK 26, **target SDK 36**, 16 KB page support verified at RC. iOS: A12+, Xcode 26+ (dev Mac has 27.1) | Store requirements | 2026-12-07 | Locked |
| D-043 | Performance: 60 FPS on ~2021 mid-range Android; 30 FPS fallback mode on low-end; live enemy cap up to 150 (the wave table ramps it from 40) | GDD/workflow budget | 2026-12-07 | Locked |

## Process & best practices (see best_practices.md)

| ID | Decision | Why | Date | Status |
|---|---|---|---|---|
| D-050 | **Pillar filter**: every feature serves ≥ 1 GDD pillar (§1.3) and harms none, or it goes to backlog.md | Scope control (BP-01) | 2026-12-13 | Locked |
| D-051 | **Trunk-based Git**: short feature branches, squash-merge, protected green `main`; Conventional Commits; SemVer + one shared build number | Releasable main, traceable bugs (BP-30/31) | 2026-12-13 | Locked |
| D-052 | **20–30% schedule buffer** and an ordered cut list (backlog.md); slips trigger cuts, never crunch | Solo sustainability (BP-05/10) | 2026-12-13 | Locked |
| D-053 | **Localization-ready**: all player-facing strings via `tr()` + `localization/strings.csv`; ship English only | Cheap now, expensive later (BP-38) | 2026-12-13 | Locked |
| D-054 | **Accessibility target**: Game Accessibility Guidelines Basic tier + left-handed, scalable joystick, reduced motion | Reach + store featuring (BP-70–75) | 2026-12-13 | Locked |
| D-055 | **Retrospective at every phase gate** in docs/retros/ | Continuous improvement (BP-08) | 2026-12-13 | Locked |
| D-056 | **Freezes**: feature freeze at Alpha (end P7), content freeze at Beta start, code freeze at RC (blockers only) | Stability before release (BP-07) | 2026-12-13 | Locked |
| D-057 | **Marketing starts at the vertical slice**: store page + pre-registration in P5–P6 | Discoverability risk R-14 (BP-86) | 2026-12-13 | Locked |
| D-058 | **Placeholders** carry the `_ph` suffix; release export fails if any are referenced | No placeholder shipped (BP-53) | 2026-12-13 | Locked |
| D-059 | **Keys & backups**: Play App Signing on; keys in password manager + offline drive; 3-2-1 for art sources | Irrecoverable-loss prevention (BP-84/85) | 2026-12-13 | Locked |

## Accounts

| ID | Decision | Why | Date | Status |
|---|---|---|---|---|
| D-060 | Google Play: **personal account**, so production access needs a closed test with **≥ 12 testers opted in for 14 consecutive days**. Recruit 20–25 testers during P6 | Developer choice (closes O-001) | 2026-12-13 | Locked |
| D-061 | Apple Developer and Play Console accounts are created **when publishing gets close**: Play Console by the start of P7 (identity verification can take days, and the 14-day test runs in P8); Apple Developer by the start of P8 (TestFlight). Until then, iPhone builds use free Apple ID signing (7-day profiles) | Defer cost until needed | 2026-12-13 | Locked |
| D-062 | `balance_data.md` starting values approved | Developer approval | 2026-12-13 | Locked |
| D-063 | **Android first.** Development and ⚑ checkpoints run on Android (emulator until a phone is available). iOS (task 2.9) is deferred, not dropped: the iOS preset stays, the code stays cross-platform, and the iPhone build must pass before the P8 TestFlight start (D-061). Narrows the P2 exit gate and stop rule to Android for now | Developer choice | 2026-12-14 | Locked |
| D-064 | **Shipped art is made by AI image agents, orchestrated by Claude.** Claude writes briefs from the art bible, runs the image agents, post-processes the results (background removal, palette lock, outline and size normalisation, frames, atlases), and logs every asset in the ledger with the tool and model used. Nothing traced or prompted with other games' assets or names. Every set passes `art-reviewer`, then the developer approves. Krita is used for cleanup and touch-ups. Replaces the "AI only for moodboards/placeholders" rule (workflow §5.5, CLAUDE.md) | Developer decision: Claude cannot hand-draw this style; developer assigns Claude as orchestrator | 2026-12-15 | Locked |
| D-065 | **Art first, code later.** Art and animation are made and reviewed on their own (`tools/art/`, `art_src/`, `assets/`, Figma, previews). Nothing is wired into the game (`scripts/`, `scenes/`, `resources/`, `tests/`) until the developer approves that art set in chat. Every set passes the `art-reviewer` agent first | Developer rule | 2026-12-14 | Locked |
| D-066 | **Art style = `docs/art_bible.md`**: hand-inked chibi dark fantasy, grayscale base with selective accent colors carrying gameplay meaning; six enemy archetypes (Speedster, Chaser, Runner, Tank, Elite, Boss); six biomes. Replaces the D-003 cartoon style and the workflow §5.1 palette. Original art only; the reference boards' made-up title is not a real game (confirmed by developer) | Developer decision | 2026-12-15 | Locked |
| D-067 | **Healing pickup is in the game** (art bible §5 look). Drop rate and heal amount go in `balance_data.md` for approval at Stage B; until then balance stays frozen | Developer decision; replaces D-024 | 2026-12-15 | Locked |
| D-068 | **Style test v2 approved; look locked.** Locked designs for hero, Speedster, Chaser, Runner, Tank, Elite (art_bible §4b). Warm orange = the player; Boss core uses harsher red-orange with a jagged shape. Production image model: Figma `generate_image` with `gemini-3.1-flash-image` (Figma AI credits), reference images from the approved set; a trained style model (Scenario) only if drift appears | Developer approval in chat | 2026-12-15 | Locked |

## Open (must be decided by the phase shown)

| ID | Question | Needed by |
|---|---|---|
| ~~O-001~~ | Closed by D-060 (personal account) | Closed |
| O-002 | Hero and weapon names/designs (original) | P1 style lock |
| O-003 | Store/domain availability check for "Only Survive" | End of P0 |
| O-004 | Test devices actually owned (low-end Android, iPhone model) | P2 smoke test |
| ~~O-005~~ | All Proposed rows approved by developer 2026-12-13 | Closed |

## D-069 Agent and model usage (Locked, 2026-12-15)
Main session Opus 5.5 at low effort. Other agents only when scope needs them, with the model and effort in docs/agent_usage.md. Codex exec has no image tool on this plan yet; image work stays on Figma (D-068).

## D-070 Image prompts are descriptive, detailed and accurate (Locked, 2026-12-15)
Every image request follows the 8-part prompt rule in docs/plans/P1-art-and-animation.md §3 (purpose, references, subject, pose, style, colour, constraints, output), using only facts from the bible, plan or approved references.

## D-071 Codex image_gen for characters (Locked, 2026-12-15)
Characters, enemies and animation parts are generated with Codex built-in image_gen from the approved references; Figma generate_image stays for props, tiles, icons and backgrounds. Amends D-068.

## D-072 Asset inspector after every generation and assembly (Locked, 2026-12-15)
After every image generation and every assembly step, the asset-inspector agent (UI/UX and 2D design) checks the right character, part placement, design details, readability, cutout and AI faults. FIX items are fixed before the next step; art-reviewer still reviews each finished set.

## D-073 Misaligned body parts are redrawn, not forced (Locked, 2026-12-15)
If a part cannot be placed correctly within its natural joint range, Codex regenerates that one part at the correct angle and placement from the reference and the current assembly; then reassemble and inspect.

## D-074 Humanoid characters start as a stickman (Locked, 2026-12-15)
Every humanoid character is first built as a plain stickman (joints, bone lengths, pivots, draw order, base pose from the reference) and inspected; body parts and assets are then generated and fitted to it in correct placement, angle, size and colour. The stickman is the animation rig.

## D-075 Inspections are comprehensive critiques with fixes (Locked, 2026-12-15)
The asset-inspector (and the art-reviewer) give a full, critical evaluation of every frame, not a
pass/fail list. Each issue states the problem, an exact fix, a workaround when the fix is not
possible, and optional improvements toward shipped-game quality. Animations are checked frame by
frame at full and in-game size for motion principles, seams revealed by motion, loops and
registration. Developer request 2026-12-15.

## D-077 Three model pools, routed by task (Locked, 2026-12-15)
Work is routed across the Claude main session, Claude cloud sessions (bonus credits) and Codex per
docs/model_budget.md. Codex is no longer limited to images: it also does cross-model review, tests,
sweeps, translations and audits, but never commits. Cloud sessions take self-contained tasks that
end in a branch or PR. Supersedes the "Codex only for images" line of D-069. Developer request
2026-12-15.

## D-078 Elite is its own character (Locked, 2026-12-15)
The Elite is the horned spear knight from art_bible §4b, not "any base type with an aura". An
elite roll (same chance as today) spawns the Elite character, keeping the spawn telegraph, purple
aura and guaranteed rewards. New behaviour: a telegraphed spear lunge (spear raise, then a short
straight dash) so its danger reads before it hits. Starting values in balance_data.md "Elite".
Replaces the Elite column rule of GDD §5.2 once approved. Developer request 2026-12-15; values approved 2026-12-15 ("approved: elite and boss values").

## D-079 Boss at the end of each biome (Locked, 2026-12-15)
Moves "one boss or elite wave event" (GDD §19) into the MVP: the corrupted warlord from
art_bible §4b appears at the start of the last wave of each biome (waves 3, 6, 9, ...). Two
telegraphed attacks (chain slam, charge) and a second phase below 50 % HP. The wave does not end
until the boss dies; common spawns are halved meanwhile. A boss HP bar shows at the top of the
HUD. Starting values in balance_data.md "Boss". Replaces the "Boss encounters" line of GDD §14.3.
Developer request 2026-12-15; values approved 2026-12-15 ("approved: elite and boss values").

## D-080 Asset inspector runs on Codex (Locked, 2026-12-16)
The asset inspector (D-072, D-075) runs on Codex instead of a Claude Sonnet agent: `tools/art/inspect.sh` sends the prompt in `tools/art/inspector.md` plus the images to `codex exec` (gpt-6-sol, low effort, read-only sandbox). Checks and output format are unchanged; the art-reviewer stays a Claude agent, so every set still gets a second model's opinion. Developer request 2026-12-16, to rebalance model use. Amends D-072 and D-077.

## D-081 Codex makes every image and every animation (Locked, 2026-12-16)
All image generation (characters, bosses, references, props, tiles, icons, backgrounds, UI images) and every animation pose or frame is made with Codex image_gen via `codex exec`, with the reference and, for animation, the previous frame attached. The rig tools only register, fit and assemble Codex frames; rig deformation alone does not count as animation. Walk cycles are real stepping cycles with the torso registered. Figma generate_image is no longer used for art. Cloud sessions, which cannot run Codex, do not make art. Developer request 2026-12-16. Replaces the tool split in D-068 and D-071.

## D-082 Boss follows the 12-15 plan (Locked, 2026-12-17)
The every-fifth-wave variant built on 2026-12-16 is dropped: the Boss uses D-079 and the approved
balance_data.md "Boss" values (waves 3, 6, 9; separate slam and charge cooldowns; invulnerable
roar). Developer choice in chat 2026-12-17 ("Use 12-15 plan").

## D-083 Four biomes in the MVP (Locked, 2026-12-17)
The Haunted Forest is done; three more biome kits must be designed: Desert Wasteland and Ruined
Kingdom (the planned restyles of Pyramid and Graveyard) and Frozen Tundra as a new 4th biome
(palette and variants in art_bible.md). The run cycles 4 biomes, one every 3 waves, so the Boss
(D-079) still closes each biome. Art first (D-065); the Tundra biome resource, schedule and
tests follow in Stage B after approval. Volcanic Depths and Shadow Realm stay post-MVP.
Developer choice in chat 2026-12-17.
