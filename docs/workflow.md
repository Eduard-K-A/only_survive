# Production Workflow v2.0

> Split from PROJECT_HANDOFF.md Part B. Execution order, gates and tests are now governed by **docs/roadmap.md**; where they differ, roadmap.md wins.


## 0. Summary & key decisions

**What this is:** a gated, step-by-step pipeline from asset creation to a live launch on Google Play and the App Store, derived from GDD MVP v2.0. Each phase lists tasks, AI-agent prompts, deliverables and an exit gate.

**Core principle (GDD §15.1):** prove the graybox loop is fun before producing final art.

**Locked MVP baseline:** portrait 9:16, single-player offline, Godot 4.8 + typed GDScript, bottom-center joystick, auto-attack, 45 s waves, biome every 3 waves with A/B/C variants, level-up 1-of-3, coins + diamonds banked at settlement, equipment hub main menu, 1 hero, 1 weapon, 3 enemies + elite, 3 biomes.

(Decisions on the GDD's open items: see Part A §A.3.)

## 1. Solo-dev + AI-agent operating model

**You are the director, reviewer and playtester; agents draft code, data, tests and docs; you approve every merge.**

| Work | Who does it | Your role |
|---|---|---|
| GDScript systems, tests, data resources | Claude Code agent | Write briefs, review diffs, playtest |
| Scene wiring, node setup | Agent via Godot MCP | Inspect scene tree, fix layout by hand |
| Concept & final sprites | You (Krita); AI for moodboards only | Own the style |
| SFX & music | jsfxr/LMMS or licensed packs | Curate, mix, normalize |
| UI layout | Figma mockups (project file) → agent builds Control scenes | Tune on a real phone |
| Balance | Agent builds sim tools | Tune numbers by feel + data |
| Store listing copy | Agent drafts | Edit & approve |

**Weekly rhythm**

- Mon: write 3–5 task briefs; update the board.
- Tue–Thu: agent loop, 2–4 merges per day at most.
- Fri: build to phone, 30-minute playtest, triage, art time, devlog note.
- Protect one day (or two half-days) per week for art; art is the usual solo bottleneck.

**Context files the agent always reads** (repo root):

- `CLAUDE.md`: Godot version, typed GDScript, folder layout, naming, "never edit project.godot/export presets without asking", test command, definition of done.
- `docs/architecture.md`: module map, autoloads, signals, data schemas.
- `docs/gdd_mvp.md`: the GDD in Markdown.
- `docs/acceptance.md`: GDD §20 criteria as a checklist.
- `docs/toolchain.md`: pinned versions of Godot, MCP servers, plugins.

## 2. Tech stack & tooling

### 2.1 Runtime stack (what ships)

| Layer | Choice | Why |
|---|---|---|
| Engine | Godot 4.8 stable, pinned | Light runtime, strong 2D, text scenes agents can read and diff |
| Renderer | **Mobile** (Vulkan/Metal); Compatibility (GLES3) as fallback test build | Tuned for phones |
| Language | GDScript, fully statically typed | Faster, errors caught at parse time |
| Hot paths | GDScript first; GDExtension (C++) only if profiling proves it | Avoids native build complexity |
| Data | Custom `Resource` classes (.tres); JSON saves | Editable, diff-friendly |
| Physics | 2D physics + collision layers; simple steering, no navmesh | Cheap at high enemy counts |
| Rendering | Texture atlases, pooled `Sprite2D` or `MultiMeshInstance2D` for crowds, one UI `Theme` | Fewer draw calls |
| Input | Joystick on `_input`; movement in `_physics_process` with physics interpolation | Low touch latency, smooth at 90/120 Hz |
| Audio | Preloaded short OGG SFX on a player pool; streamed music | No hitching |
| Save | `user://profile.json` + `.bak`, schema-versioned | Crash-safe, migratable |
| Backend | None for MVP | Zero network latency, simpler privacy forms |
| Crash reports (optional) | Upload Godot's Android debug symbols to Play; Sentry if wanted | Readable crash logs |

### 2.2 Development tools

| Purpose | Tool | Notes |
|---|---|---|
| AI coding agent | Claude Code (terminal + VS Code) | Launch from project root to load `CLAUDE.md` and `.mcp.json` |
| Godot ↔ agent bridge | One community Godot MCP server (e.g. Coding-Solo/godot-mcp or a maintained fork) | Pin version; project folder only |
| Test runner via MCP | A server that runs GdUnit4 headless and returns results | Agent verifies its own work |
| Repo/PR bridge | GitHub MCP server | Issues, PRs |
| Editor | VS Code + godot-tools | LSP + debugger |
| Version control | Git + Git LFS + private GitHub repo | LFS for .png .kra .wav .ogg |
| Unit tests | GdUnit4 (or GUT) | Pick one |
| CI/CD | GitHub Actions + headless Godot | Lint → test → export APK per PR |
| Lint/format | gdtoolkit (`gdlint`, `gdformat`) | CI + pre-commit |
| Art & animation | Krita | Concepts, painted sprites, frame-by-frame animation (timeline), PNG export |
| UI, icons, wireframes | Figma (project file, see A.3) | 9-slice panels, icons, screen mockups; readable by agent via Figma MCP |
| Audio | jsfxr/jfxr, ChipTone, Audacity, LMMS/BeepBox | Loop and normalize |
| Task tracking | GitHub Projects | Agent reads/writes via MCP |
| Android | Android SDK (platform 36), ADB, scrcpy | Godot 4.6+ can run to device via scrcpy |
| iOS | Apple Silicon Mac, Xcode 26+, real iPhone | Required for iOS builds |
| Profiling | Godot Profiler/Monitors, Android GPU Inspector/Perfetto, Xcode Instruments | Frame time, memory, thermals |
| Feedback | Google Form + in-game link | Feeds GitHub issues |

### 2.3 Hardware & accounts

| Item | Cost (planning) |
|---|---|
| Apple Silicon Mac (Mac mini is enough) | One-time; required for iOS |
| Test phones: low/mid Android (~2020–21), recent Android, A12/A13 iPhone, Dynamic Island iPhone | Buy used |
| Apple Developer Program | US$99/year |
| Google Play account | US$25 one-time |
| AI coding subscription | Monthly |
| Domain/site for privacy policy & support | ~US$15/year or free GitHub Pages |

## 3. Timeline (solo, ~24–28 weeks)

| Phase | Weeks | Exit gate |
|---|---|---|
| P0 Pre-production | 1–2 | Data workbook, wireframes, CLAUDE.md, accounts |
| P1 Style lock & slice art | 2–4 | Slice readable in 100-enemy scene on phone |
| P2 Foundation & agent setup | 3–4 | CI green; blank build on Android + iPhone |
| P3 Graybox core loop | 5–8 | Loop judged fun by 3–5 testers |
| P4 Run flow, economy, save | 8–12 | Loop survives app restart; economy tests pass |
| P5 Full assets & audio | 9–16 | Asset list 100% delivered |
| P6 UI integration & art pass | 13–17 | All screens work; safe areas verified |
| P7 Balance, perf, polish (alpha) | 17–20 | §20 criteria pass; feature freeze |
| P8 Beta (incl. 14-day Play test) | 20–24 | Zero blockers; perf budget met |
| P9 RC & submission | 24–26 | Approved on both stores |
| P10 Launch & live ops | 26+ | Rollout at 100% |

**Critical path:** recruit closed testers during P6. A personal Play account can't reach production until the 14-day test passes.

## 4. Phase P0 — Pre-production & scope lock

1. Convert the GDD to `docs/gdd_mvp.md`; apply the Part A §A.3 decisions.
2. **Game Data Workbook** (spreadsheet; a script later turns it into .tres):
   - Hero: HP 100, ATK 10, DEF 0, move 220 px/s, pickup radius 60 px, i-frames 0.5 s (starting values).
   - Weapon: damage, cooldown (~0.6 s), range, projectile speed, pierce, count.
   - Enemies (Chaser/Runner/Tank/Elite): HP, speed, contact damage, XP, coin %, diamond %, item %, size.
   - Waves 1–15: spawn interval, mix weights, elite chance, live cap, HP/damage scaling.
   - XP curve: `round(base × growth^(level−1))`, start base 5, growth 1.25.
   - 8 run upgrades and 5 permanent upgrades; cost `base × (1+level)^exp`.
   - Rewards: 8–15 coins/wave, 0–1 diamonds, 10–20% item chance; enemy drop tables.
   - Equipment: ~12 items × 3 rarities, stat ranges, salvage value.
   - Score: kills×10 + waves×100 + seconds×2 + coins×5.
3. **Wireframes** at 1080×1920: Hub, Inventory, Item detail, HUD, Level-Up, Pause, Wave toast, Results, Permanent Upgrades, Stats, Settings, tutorial overlay.
4. **Screen flow:** Boot → Hub ↔ (Inventory, Upgrades, Stats, Settings) → Run (HUD ↔ Level-Up ↔ Pause) → Results → Hub / Run Again.
5. **Asset list + ledger** (id, type, states, size, status, author, license, source, AI use).
6. **Accounts:** Play Console (personal vs organization; organizations need a D-U-N-S number but skip the 12-tester rule), Apple Developer, GitHub.
7. Working title: check store and domain availability.

**Gate:** no open core-loop questions; Must/Should/Won't frozen.

## 5. Phase P1 — Game asset creation & style lock

### 5.1 Style bible (one page, first)

- **Palette:** charcoal #2B2A2E outline/UI, cream #F3E6C8 text, danger red, XP green, coin gold, diamond cyan, rare purple, enemy plum; biome sets Jungle (olive/brown), Pyramid (sandstone/gold), Graveyard (charcoal/slate/fog teal).
- **Outline:** charcoal, 6 px at 256 px source; UI panels 4 px at 1080-wide.
- **Shading:** flat + one shadow + one highlight; light from top-left.
- **Proportions:** chunky, big head (~40% of height), short limbs, big eyes.
- **Readability:** player warm with rim light; enemies cool/plum; pickups saturated + glow; ground low-contrast.
- **Silhouette test:** recognisable as a black shape at 64 px.
- **Fonts:** condensed display + legible sans, both SIL OFL.

### 5.2 Technical specs

| Spec | Value |
|---|---|
| Reference resolution | 1080×1920; stretch `canvas_items`, aspect `expand` |
| Source size | 2× in-game size (draw hero at 256, show ~128) |
| Format | PNG RGBA, sRGB |
| Filtering | Linear for painted style (Nearest only if pixel art; never mix) |
| Atlases | Max 2048×2048 |
| Frame rates | Run 10–12 fps, idle 6–8, death 6–10 frames |
| Pivot | Feet for characters; center for pickups/projectiles |
| Naming | `chr_hero_run_03.png`, `enm_tank_death_05.png`, `ico_upg_magnet.png`, `ui_btn_primary_pressed.png`, `bio_jungle_prop_rock_02.png` |
| Folders | `assets/{characters,enemies,pickups,icons,environments/<biome>,ui,vfx,audio,fonts}` + `art_src/` (layered sources, LFS) |

### 5.3 MVP asset inventory

| Category | Items | States / variants | Est. count |
|---|---|---|---|
| Hero | 1 mascot | idle, run, hit, death, hub idle, store pose | ~40 frames |
| Weapon | weapon + projectile | muzzle, loop, impact | ~10 |
| Enemies | Chaser, Runner, Tank, Elite | move, hit, death; Elite aura; 3 biome tints | ~120 |
| Pickups | XP S/M/L, coin, diamond, item, heart (opt.) | pulse | ~25 |
| Equipment icons | ~12 in 4 slots | + 3 rarity frames | 15 |
| Upgrade icons | 8 run + 5 permanent | — | 13 |
| UI icons | coin, diamond, ATK, HP, DEF, speed, pause, settings, back, lock, check | — | ~15 |
| Biomes | Jungle, Pyramid, Graveyard | 512 px tile + 4–6 props + A/B/C layouts | ~25 images, 9 layouts |
| UI kit | 9-slice panels, buttons (3 states), cards, bars, toast, joystick, slots, tabs, dialogs | — | ~30 |
| VFX | hit spark, death poof, level-up, sparkle, biome wipe, elite telegraph | 4–8 frames | ~40 |
| Store | logo, 1024 icon + Android adaptive layers, 1024×500 feature graphic, screenshots, optional video | — | ~15 |

### 5.4 Per-asset pipeline

1. Brief: role, silhouette, palette, size, states.
2. 4–6 thumbnails; silhouette test at 64 px.
3. Lines + flats at 2× with outline rule.
4. Shading.
5. Animate; check loops.
6. Export with naming; keep source in `art_src/`.
7. Import with the shared preset; build `SpriteFrames`.
8. Check in `test_density.tscn` (100+ enemies, each biome) on a real phone.
9. Review against style bible; complete ledger row; commit.

### 5.5 AI for art — rules

- Fine for moodboards, color tests, silhouette ideas and graybox placeholders.
- Shipped art: hand-made or substantially reworked by the developer.
- Never prompt with or trace Brotato, Survivor.io or other games' assets or names.
- Log AI use per asset in the ledger.

**Gate:** vertical slice (hero, Chaser, Runner, XP gem, coin, Jungle A, HP/XP bars, joystick, one card) readable on the low-end phone in the density scene.

## 6. Phase P2 — Project foundation & agent setup

### 6.1 Godot project

- Godot 4.8, **Mobile** renderer, 1080×1920 portrait, `canvas_items` / `expand`.
- 60 physics ticks, **physics interpolation on**, vsync on, max FPS 60 (30 option in settings).
- Autoloads (4 max): `EventBus`, `GameFlow`, `Profile`, `Audio`.
- Collision layers: world, player, enemy, player_projectile, pickup, pickup_magnet.
- Resources: `HeroData`, `WeaponData`, `EnemyData`, `WaveConfig`, `BiomeData`, `UpgradeData`, `PermanentUpgradeData`, `EquipmentData`, `RewardTable`, `BalanceConfig`.
- Export presets: Android (Gradle, arm64-v8a + armeabi-v7a, min SDK 26, **target SDK 36**); iOS (bundle ID, portrait). Release presets exclude `tools/`, `tests/`, `art_src/`.

### 6.2 Repo & CI

- Private GitHub repo; `main` always releasable; `feature/<issue>-<slug>`; squash merges.
- LFS `.gitattributes`; `.gitignore` for `.godot/`, `export/`, keystores, `.env`.
- Pre-commit: `gdformat --check`, `gdlint`, parse check.
- GitHub Actions: checkout with LFS → cache Godot + templates → `godot --headless --import` → lint → GdUnit4 → debug APK on PRs → signed AAB on tags (keystore from Secrets only).

### 6.3 Agent setup

- `CLAUDE.md` rules: typed GDScript, signals over hard references, no new plugins/SDKs without approval, never touch export presets or `project.godot` unasked, always add tests, run `make test` before reporting.
- `.mcp.json`: Godot MCP (pinned) + GitHub MCP; project folder only; never expose keystores or store credentials.
- Optional `.claude/` commands: `/brief`, `/verify` (tests + launch + screenshot), `/balance-report`.
- `Makefile`: `make test`, `make lint`, `make apk`, `make run-scene SCENE=...`.

### 6.4 Early device smoke test

In week 3–4, run the empty project on an Android phone (ADB/scrcpy) and an iPhone via Xcode. Finding signing/export issues now saves weeks later.

**Gate:** baseline committed, CI green, blank app runs on both platforms.

## 7. Phases P3–P4 — Code generation workflow

### 7.1 Architecture

- **Gameplay layer** (no UI knowledge): `RunManager`, `PlayerController`, `WeaponSystem`, `EnemySpawner`, `EnemyController`, `PickupSystem`, `UpgradeManager`, `BiomeManager`, `StatAggregator`.
- **Meta layer:** `Profile` (save), `Economy` (wallets, purchases, settlement), `Inventory`.
- **Presentation:** screens/HUD listen to `EventBus` and call managers; they own no rules.
- **Data:** every number lives in Resources.
- **Determinism:** one seeded RNG per run; seed shown in dev builds.

**Key signals:** `player_damaged`, `player_died`, `enemy_killed`, `xp_gained`, `level_up`, `upgrade_chosen`, `wave_started`, `wave_cleared`, `biome_changed`, `run_ended`, `currency_changed`.

### 7.2 Agent loop (every feature)

1. Brief as a GitHub issue (template below).
2. Agent reads `CLAUDE.md` + relevant files and **proposes a plan**; the developer approves.
3. Agent implements one system on a feature branch.
4. Agent runs lint + tests headless, launches the scene via MCP, screenshots, reads errors.
5. Agent reports changed files, assumptions, tests, risks, manual test steps.
6. Developer reviews (mandatory for economy/save/gameplay), playtests, squash-merges.
7. Over ~300 changed lines → split into another brief.

```
Task: <one system/feature>
Context: <modules, signals, data classes>
Files allowed to change: <paths>
Acceptance criteria: <testable bullets>
Non-goals: <what not to touch>
Constraints: Godot 4.8, typed GDScript, mobile perf, save compatibility
Tests to add/run: <unit/integration>
Verification: launch <scene>, screenshot, zero errors
Report: files changed, behaviour, tests, risks, follow-ups
```

**Prompting tips:** name the data classes and signals explicitly; write tests first on math (damage, XP, rewards, settlement); open new scenes in the editor to check them; for recurring bugs, write a failing test before the fix.

### 7.3 Build order

| # | System | Acceptance criteria | Tests |
|---|---|---|---|
| 1 | Joystick + PlayerController | Bottom-center, safe-area aware; analog; dead zone/radius config; left-handed hook | vector math |
| 2 | StatAggregator | Base + permanent + equipment + run mods; additive then multiplicative; clamps | stat tables |
| 3 | WeaponSystem | Nearest target in range; cooldown; pooled projectiles; spread | targeting |
| 4 | EnemyController (4 types) | Steering; contact damage + player i-frames; hit flash; Elite telegraph | HP/damage |
| 5 | EnemySpawner + WaveConfig | Off-screen spawn ring; min radius; interval clamp; wave mix; live cap; pooling | spawn distance, cap |
| 6 | PickupSystem | XP/coin/diamond/item tables; magnet; pooling | seeded drop rates |
| 7 | RunManager state machine | RUNNING → WAVE_REWARD_RESOLVE → NEXT_WAVE_START; exactly 45 s active; frozen on pause/level-up | timer, transitions |
| 8 | UpgradeManager + Level-Up | 3 distinct eligible cards; stack caps; <3 fallback; queued level-ups; same choices after pause | candidate gen |
| 9 | Wave reward + toast | Once per wave; non-blocking; separate rare-drop toast | no duplicates |
| 10 | BiomeManager | A/B/C per wave; biome every 3; rotation after 9; deterministic; run state kept | schedule |
| 11 | Results + settlement | `run_id`; settled marker; one-transaction banking; Run Again settles first | double settlement |
| 12 | Profile save | Versioned JSON; atomic write + .bak; corrupt → .bak/defaults; migrations | save/corrupt/migrate |
| 13 | Permanent shop | Validate wallet & cap; atomic deduct + level + save | no mutation on fail |
| 14 | Equipment & inventory | Equip updates hub stats; duplicates → salvage | equip stats |
| 15 | Pause overlay | Freezes sim; restores level-up choices; confirms | pause during level-up |
| 16 | Settings | Volumes, vibration, damage numbers, shake, joystick size/side, reset save; persist | persistence |
| 17 | Lifecycle & recovery | Auto-pause on focus loss; snapshot on background; recover unbanked wallet | manual kill test |
| 18 | Debug tools (dev builds) | Jump wave, add currency, god mode, FPS/enemy/node counts, seed | — |

**Gate P3 (#1–8):** shapes-only graybox; most of 3–5 testers want another run. Otherwise tune feel first.

**Gate P4 (#9–18):** full loop survives an app kill at any point.

### 7.4 Save & economy safety

- Write `profile.tmp` → flush → rename to `profile.json`; previous file kept as `.bak`.
- Settlement stores `last_settled_run_id` in the same write; repeating it is a no-op.
- Integer currencies; validate non-negative on load.
- `schema_version` + ordered migrations, each tested against fixture saves.

## 8. Phases P5–P6 — Asset production & integration

**Art order:** enemies + biome tints → pickups & icons → biome grounds, props, A/B/C layouts → UI kit → VFX → hub character + camp → store art from real gameplay.

**Audio:**

- SFX: shoot, enemy hit/death, XP (pitch-varied), coin, diamond, item drop, level-up, card select, wave clear, biome change, player hurt/death, UI click/back/confirm/error, purchase.
- Music: loop per biome (60–90 s), hub theme, results sting.
- Specs: OGG; SFX mono 44.1 kHz; music streamed; buses Master/Music/SFX/UI; cap duplicate SFX (e.g. 4 hit sounds at once); music around −16 LUFS.
- Haptics: damage, level-up, rare drop; respect setting.

**UI integration:**

- One shared `Theme`; reusable `Panel`, `PrimaryButton`, `UpgradeCard`, `StatRow`, `Toast`, `CurrencyChip`, `EquipSlot`, `ConfirmDialog`, `TabBar`.
- HUD: HP + pause upper-left, wave/timer center, currencies right, joystick bottom-center; pause stays tappable on Level-Up.
- Safe areas via `DisplayServer.get_display_safe_area()`; test 16:9, 19.5:9, 20:9, Dynamic Island.
- Touch targets ≥ 44 pt / 48 dp; body text ≥ ~28 px at 1080 wide; 100–180 ms transitions.

**Gate:** every screen works, no dead buttons, art verified in dense play on both platforms.

## 9. Phase P7 — Balance, performance & polish (alpha)

### 9.1 Balance

- Agent writes a headless simulator (`tools/sim_run.gd`): N seeded runs with a simple bot → average death wave, level timing, coins/run.
- Targets: first level-up ~15–20 s; new players die around waves 4–6; first permanent purchase after 2–3 runs.
- One variable family at a time; log in `docs/balance_log.md`.

### 9.2 Performance budget

| Metric | Target |
|---|---|
| Frame rate | 60 FPS mid-range; stable 30 FPS mode on low-end |
| Frame time | < 16.6 ms at peak, 2–3 ms headroom |
| Live enemies | Start cap ~150; raise only after profiling |
| Projectiles | Pooled; cap ~200 |
| Draw calls | < ~150 at peak |
| Memory | < ~400 MB low-end; flat over 20 min |
| Cold start | < ~5 s to hub |
| AAB size | < ~150 MB |
| Thermals | 20-min session without throttling below target |

**Techniques:** pool enemies/projectiles/pickups/damage numbers; atlases; no per-frame allocations or `get_node` in loops; distance-squared checks; spatial buckets for targeting if needed; flipbook or `CPUParticles2D` VFX; cap damage numbers; disable off-screen processing.

### 9.3 Polish & accessibility

- Feel: hit-stop 30–50 ms on elite kills, toggleable shake, squash/stretch, damage flash.
- First-run tutorial: move, collect XP, pick upgrade.
- Accessibility: reduced shake/flash, shape + label rarity, damage-number toggle, left-handed joystick.
- Interruptions: pause on calls/notifications, clean resume.

**Alpha gate:** all GDD §20 criteria pass; feature freeze.

## 10. Testing strategy

- **Unit (most):** stats, damage, XP curve, upgrade generation, rewards, settlement idempotence, save/migration, purchases.
- **Integration:** run scenes headless with a fixed seed for N seconds; assert waves advanced, rewards once, no errors.
- **Visual:** agent captures MCP screenshots at several aspect ratios.
- **Manual:** weekly on real phones — feel, readability, thermals.

| Device class | Coverage |
|---|---|
| Android low/mid | 2020–21 mid-range, 3–4 GB RAM |
| Android modern | Recent Pixel/Samsung + 16 KB page-size emulator |
| iPhone older | A12/A13 (Godot Metal minimum) |
| iPhone modern | Dynamic Island model |
| Aspect ratios | 16:9, 19.5:9, 20:9; tablet sanity check |
| OS | Minimum supported + latest |

**Release blockers:** crash/freeze; save corruption; currency or upgrades lost/duplicated; stuck player; unselectable level-up; broken wave timer; clipped critical UI; below perf budget.

## 11. Phase P8 — Beta testing

**Channels**

- Android: internal testing (up to 100, fast) → closed testing. New personal accounts must keep **at least 12 testers opted in for 14 consecutive days** before applying for production; organization accounts are exempt.
- iOS: TestFlight internal (no review) → external (first build needs Beta App Review).

**Play closed-test playbook**

- Recruit 20–25 testers, not 12; drop-outs can restart the clock.
- Add testers' Google emails via a Google Group linked to the track.
- Testers must play, not just install; push 2–3 builds during the 14 days.
- Keep notes — the production-access form asks about your testing.

| Round | Length | Testers | Focus |
|---|---|---|---|
| Beta 1 (internal) | 1 week | 5–10 | Crashes, onboarding, controls, saves |
| Beta 2 (closed/external) | 14+ days | 20–50 | Balance, economy, device spread, "one more run" signal |
| RC soak | 3–5 days | core testers | Regression on frozen build |

**Feedback:** in-game Feedback button → Google Form → GitHub issues; build number + run seed on the Results screen; daily triage (Blocker/Major/Minor/Polish); end-of-beta survey.

**Gate:** zero blockers; every §20 box ticked on physical Android and iOS devices.

## 12. Phase P9 — Release candidate & store submission

### 12.1 RC checklist

- Version `1.0.0`; bump `versionCode` and iOS build; tag `v1.0.0-rc1`.
- Release presets strip debug panel and test scenes.
- Test fresh install, upgrade over beta (migration), airplane mode, interruptions, low storage, force-quit mid-settlement.

### 12.2 Google Play

- **Target API 36** (Android 16), required for new apps and updates since 31 Aug 2026.
- **16 KB page-size support**, required for updates from 1 Feb 2027; recent Godot builds support it — verify in Play Console's App bundle explorer and a 16 KB emulator.
- Signed AAB with upload key (outside Git, backed up twice); Play App Signing.
- Upload Godot's Android debug symbols.
- Listing: title (30), short description (80), full (4000), 512 icon, 1024×500 feature graphic, portrait screenshots, optional video.
- Forms: IARC content rating, target audience (child-directed triggers Families policy), Data safety ("no data collected" only if true), privacy policy URL, ads = No, app access = no login.
- Staged rollout 5% → 20% → 50% → 100%.

### 12.3 Apple App Store

- Build with **Xcode 26+ / iOS 26 SDK** (required since 28 Apr 2026).
- Godot → Xcode project: bundle ID, team, signing, portrait, icon, launch screen; privacy manifest if an SDK needs one.
- Archive → upload (Organizer/Transporter) → TestFlight → submit.
- Metadata: name (30), subtitle (30), keywords (100), screenshots, support + privacy URLs, App Privacy labels, updated age-rating questionnaire, review notes ("offline, no login").
- Phased release over 7 days.

### 12.4 Rejection risks

- Placeholder/debug content visible.
- Other brands in metadata; screenshots not from real gameplay.
- Loot-box mechanics without disclosed odds.
- Crashes on reviewer devices (test iPad compatibility mode).
- Privacy answers not matching behaviour.

**Gate:** both stores approved; known-good build + symbols archived.

## 13. Phase P10 — Launch & live ops

- Watch Play vitals (crash/ANR) and Xcode Organizer daily; halt rollout on spikes; hotfix from the release tag.
- Reply to reviews within 1–2 days.
- Patch in 1–2 weeks; first content update in 4–6 weeks.
- Never ship monetization/SDK changes alongside gameplay changes.
- Yearly re-checks: Google raises target API each August; Apple raises Xcode/SDK minimums each spring.

**Post-MVP order:** diamond boxes (disclosed odds) + salvage/merge → weapons & synergies → boss/elite wave → characters → biomes → achievements (Play Games/Game Center) → cloud save → leaderboards → rewarded ads/IAP after retention is proven (adds consent, billing and privacy work).

## 14. Risk register

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Solo burnout / art bottleneck | High | High | Protected art days; licensed VFX/audio packs |
| AI code drift | Medium | High | CLAUDE.md, small briefs, tests first, review |
| Play closed-test delays | High (personal) | Medium | Recruit 20–25 early, or organization account |
| iOS signing surprises | Medium | High | Smoke test in week 3–4 |
| Performance at density | Medium | High | Pooling, caps, profile from P3 on low-end phone |
| Save/economy bugs | Medium | High | Idempotent settlement, atomic writes, migration tests |
| Visual clutter | Medium | Medium | Readability rules, density scene |
| Policy changes | Medium | Medium | Re-verify at RC |
| MCP server breaks | Medium | Low | Pin versions; CLI fallback |
| Scope creep | High | High | Must/Should/Won't; backlog |

## 15. Master checklist

- [ ] P0: GDD in Markdown, data workbook, wireframes, flow, asset list + ledger, accounts
- [ ] P1: style bible; slice art approved on phone
- [ ] P2: project, CI, CLAUDE.md + MCP, blank build on both platforms
- [ ] P3: graybox fun-tested
- [ ] P4: full loop + safe settlement survives app kills
- [ ] P5: all assets & audio delivered and licensed
- [ ] P6: all screens integrated; safe areas verified
- [ ] P7: §20 criteria pass; perf budget met; feature freeze
- [ ] P8: beta done; Play 14-day test passed if required; zero blockers
- [ ] P9: API 36 + 16 KB verified; Xcode 26 build; forms complete; both stores approved
- [ ] P10: rollout at 100%; vitals monitored

## 16. Sources (verified 30 Nov 2026)

- Godot 4.7 release — https://godotengine.org/releases/4.7/
- Godot 4.7.2 — https://godotengine.org/article/maintenance-release-godot-4-7-2/
- Godot mobile update, Apr 2026 — https://godotengine.org/article/godot-mobile-update-apr-2026/
- Godot 4.5.2 notes (iOS A12 default, Android debug symbols) — https://godotengine.org/article/release-candidate-godot-4-5-2-rc-1/
- Google Play target API requirements — https://support.google.com/googleplay/android-developer/answer/11926878
- Android 16 KB page sizes — https://developer.android.com/guide/practices/page-sizes
- Google Play testing requirements — https://support.google.com/googleplay/android-developer/answer/14151465
- Apple upcoming requirements — https://developer.apple.com/news/upcoming-requirements/
- Apple: submitting apps — https://developer.apple.com/app-store/submitting
- Coding-Solo Godot MCP — https://github.com/Coding-Solo/godot-mcp

---
