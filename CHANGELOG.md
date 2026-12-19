# Changelog

All notable changes to ONLY SURVIVE. Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Versioning: [SemVer](https://semver.org/).

## [Unreleased]

### Docs
- UI kit v2 handoff and the plan to wire it into the game
- Elite knight (D-078) and an end-of-biome Boss (D-079) added to the plan as proposals with starting values for approval

### Changed
- Equipment items show their icon (A-043) in the gear slots, the bag grid and the item card; the name stays on the card and as the slot tooltip
- Pause, Results and Tutorial on UI kit v2: pause shows the run on an iron panel with upgrade icons in sockets and the buttons under it; results put the wave on parchment, the score in a panel with NEW badges and the banked coins and diamonds as chips; the tutorial hint sits on parchment with an inked arrow and step dots
- Shop, Gear and Settings on UI kit v2: shop rows on wide cards with icon, level, price chip and BUY; gear slots around the hero, a socket bag per slot and an item detail card with EQUIP; settings in Audio, Controls, Display and Progress sections with inked sliders, tabs for joystick side and text size, and ON/OFF toggles
- Camp on UI kit v2: coin and diamond chips, a settings knob, the title on parchment, the hero in lantern light over the dimmed forest ground, the best run (tap for Records), PLAY, and Gear and Upgrades with a badge counting upgrades you can buy; Gear, Upgrades, Records and Settings open as their own screens with a close knob, and Android Back closes them
- Level up on UI kit v2: three stacked wide cards with the icon in the socket and a rim line in the rarity colour; the first tap selects a card (glow), a second tap or the new TAKE IT button picks it
- HUD on UI kit v2: HP and XP numbers on inked bars, a pause knob, chips for coins, time and wave, the Boss bar under the chips, a red edge glow at low HP, the wave banner on parchment, chained toasts above the joystick, and the joystick drawn with the v2 base and knob; diamonds leave the HUD (camp shows them)
- The game uses the UI kit v2 theme: v2 buttons, lantern-rim primary buttons, iron panels and bar frames; 9-slice margins are set per side; level-up cards show no rarity rim until the wide cards land (plan P1-ui-kit-v2-wiring step 4)
- Plan: the MVP has four biomes (D-083); Desert Wasteland, Ruined Kingdom and a new Frozen Tundra still need their art kits
- All art images and animation poses are made with Codex image_gen; Figma image generation is retired (D-081)
- Art inspections run on Codex through tools/art/inspect.sh; the art reviewer stays a Claude agent (D-080)

### Added
- Frozen Tundra as the fourth biome (waves 10-12, then the rotation starts again): three layouts (snowfield, ice cavern, frozen fortress), ground, scatter, eight props and an ice-cliff arena border, approved (A-042)
- UI kit v2 art exported at game size to assets/ui/v2/ (A-041), ready for the v2 theme
- Ruined Kingdom art for waves 7-9: ground, courtyard flagstones, props per layout and a ruined castle wall border (A-037)
- Desert Wasteland art for waves 4-6: ground, props per layout, bone scatter and sand ridges (A-035)
- Arena border: the Haunted Forest and Desert Wasteland frame the arena with a tree wall and a canyon wall; the camera can scroll onto the band, the hero still stops at the edge (A-036)
- The UI kit is in the game: hand-inked 9-slice buttons and panels through one shared theme, level-up cards with icons and rarity rims, a "Choose one" hint, inked HUD bars, coin and diamond icons, a fading HUD shade, and icons on camp upgrades
- Combat effects in the game: the hero's fire bolt with muzzle flash and impact, hit sparks, death dust, heal and level-up bursts, rare item sparkle, biome wipe, and sprite warning rings for elite and Boss spawns, the elite lunge and the Boss slam
- Combat effects art (A-030), approved: hero fire bolt flight, muzzle and impact; hit spark, death dust, heal, level-up, rare sparkle, biome wipe, elite and boss warnings
- Healing pickup (D-067): hearts heal 20 HP; they drop from 1.5 % of common kills, 25 % of elites and every boss, only while the hero is below 90 % HP, at most 3 on the ground, and wait on the ground while the hero is at full HP
- Pickups in the game use the approved sprites: XP gems grow with their value, coins and item tokens by rarity land, idle and stretch as they fly to the hero, and draw above enemies
- Pickup animations approved: idle loop, landing squash and magnet stretch for all ten pickups (art only; wiring next)
- Approved UI kit in Figma (A-033): colour, size and type tokens, buttons in three states, level-up cards per rarity, HP/XP/Boss bars, panel and sample HUD, Level-up and Pause screens; hand-inked 9-slice frames in art_src/ui/cut
- Pickup designs approved: XP crystal (3 sizes), coin, diamond, healing heart, three item-rarity tokens and a chest (art only; animation and wiring next)
- Upgrade icons art (A-032), approved: 9 level-up upgrades and 5 permanent camp upgrades
- Haunted Forest props fade individually when their painted pixels cover the hero, then restore when clear; smaller muted floor-scatter marks add detail without blocking combat
- Hero draws above the enemy crowd so its silhouette stays visible at the 150-enemy stress density, while foreground Forest props still fade on overlap
- Haunted Forest Stage A art concepts: quiet ground, seven scenery props, edge fog and dense forest/ruins/swamp layout references (review in progress)
- Haunted Forest art in the first biome: tiled ground, floor scatter and A/B/C prop sets
- Boss (D-079): the Bone Warlord opens the last wave of each biome (waves 3, 6, 9) with a telegraphed chain slam and horn charge, roars (invulnerable) into phase two at half HP with shorter cooldowns, holds the wave open until it dies, and has its own health bar
- Tank and Elite walk with real steps: a swaying, heavy earth-golem walk for the Tank, an upright war march for the Elite
- Elites are now the horned spear knight (D-078): it stops, raises its spear for 0.6 s, then dashes in a straight line for 1.5x contact damage, with a 3 s cooldown; the elite aura is purple
- Tank enemies are drawn with the approved animation set (move, hit, and a death where the golem crumbles into rubble)
- Art: Boss animation set drawn with Codex: idle, stepping walk, chain-slam and charge telegraphs and attacks, phase change, hit and death (A-024)
- Art: Boss design reference redrawn with Codex: chain in the skeletal claw, hard-edged core (A-023)
- Art: Elite knight animation set (walk, telegraph, attack, hit, death), approved (A-021, A-022)

### Changed
- Level-up offer size, low-HP warning ratio, death-clip slots and the off-screen spawn margin are tunable data instead of script constants; the XP colour is defined once
- Docs: design doc §3.4 matches the non-blocking wave transition (D-021); D-043 reads "live enemy cap up to 150"

### Tests
- Edge-case tests for wave pacing and mix bands, spawn cap backlog, and run wallet snapshots

### Added
- Runner enemies are drawn with the approved animation set (move, hit, death clip)
- Tank animation set (walk as move, hit, death) in art_src/tank/anim, pending developer approval (A-019); not wired into the game yet
- Chaser enemies are drawn with the approved animation set: move, hit and a death clip that
  plays where they fall, then fades (enemy types without frames stay graybox shapes).
- Hero art in game: the approved animations (idle, run, attack, hit, death) replace the graybox circle, facing the move direction; hub idle in the Hub; a short lantern flare on each shot as stand-in VFX

### Changed
- Sprite offsets mirror with facing, so the Chaser and hero stay centred on their bodies when facing left
- Enemy and corpse animations freeze with pause and level-up; more corpse slots so fast kills keep their death clip
- The hero's attack flare only shows when the attack animation actually plays
- Cloud sessions can install Godot 4.8 and gdtoolkit with tools/ci/cloud_setup.sh, so they run lint and tests
- The hub recovery-note test no longer depends on which test file runs first
- Android build asks for the vibration permission (normal permission, no prompt) so hits and level-ups can vibrate
- Biome props are drawn in one batched draw call instead of one per prop
- Enemies, projectiles and pickups are each drawn in one batched draw call; at 150 enemies and 300 pickups the emulator went from about 2 FPS to 60 FPS
- Android Back and Esc in a run now open the pause menu instead of returning to the Hub
- project.godot stored in the format Godot writes, so opening the editor leaves no diff

### Fixed
- A permanent purchase no longer leaves the Hub on a stale copy of the profile (stale coins, unsaved equipment changes)

### Added
- Runner enemies are drawn with the approved animation set (move, hit, death clip)
- Tank animation set (walk as move, hit, death) in art_src/tank/anim, pending developer approval (A-019); not wired into the game yet
- Art direction locked: dark-fantasy ink art bible, approved style test, art and animation plan
- Pulling down the notification shade on Android now pauses the run (the app polls window focus, since Godot reports only pause/resume); interruption tests and a phone test script
- Accessibility: "Reduce flashing and shake" setting (no shake, hit-stop or squash, softer hit flash), text size 100/115/130%, enemy types and dropped-item rarities differ by shape (runner diamond, tank square; rare diamond, epic star), and a left-side joystick moves the pause button to the left
- Game feel: hit-stop and camera shake on elite kills, shake and a short vibration when the hero is hit, a vibration on level-up, squash/stretch on the hero and on hit enemies, and pooled damage numbers that merge on the same enemy; shake, damage numbers and vibration follow their settings
- First-run tutorial: hints to move, collect XP and pick an upgrade, advanced by doing each; spawns are slower until the first gem; Skip button, and Settings can replay it
- Debug overlay shows frame-time percentiles, physics time, draw calls and live counts, and a Stress button measures a full-density minute
- Every screen (Hub, HUD, pause, level-up, results, toasts, wave banner, joystick zone) now keeps clear of notches, punch holes and system bars, using the device safe area scaled to the game's 1080-wide layout
- Settings tab: music and sound volume, vibration, damage numbers, screen shake, joystick size with a live preview and side; every change saves, and deleting all progress asks twice
- Equipment: the Hub lists owned gear by rarity with bonuses and the change against the equipped item, and opens an item detail to equip or unequip; items dropped by enemies now lie on the ground as glowing pickups until collected; Results shows coins from salvaged duplicates
- Permanent shop rows show the bonus now and after the next level, the cost, and why a level can't be bought; a double tap can't buy twice and the bought row flashes
- App lifecycle: leaving the app during a run opens the pause menu, saves the run wallet and mutes audio; coming back stays on the pause menu; a run killed before banking is banked once on the next launch and the Hub says so once
- Results screen: on death the run is banked once at once, then Results shows the wave reached, the score breakdown, new bests and what was banked, with Run Again and Home (Back goes Home)
- Biomes in the run: the floor takes the biome colour (cross-fade on a change every 3 waves, rotation after 9) and each wave places 40 graybox props from a per-wave seed; biome order now lives in BalanceConfig
- Reward toasts: each cleared wave shows its coins (and diamonds) once, rare and epic item drops get their own highlighted toast with rarity symbol and name; toasts never block play
- Seeded 3-wave integration test: a bot plays three full waves headless with real physics at 16x speed and must reach the same kills, coins and level for the same seed
- Graybox HUD: HP bar with low-HP warning, wave and time left, coins and diamonds, XP bar and level, and a pause button that opens the pause menu (Restart / Return to Camp settle once)
- Level-up cards: a filled level freezes the run and offers three upgrade cards (graybox overlay, 0.3 s tap delay); picks apply at once, including Vitality, Armor, Patch Up and Regeneration
- Waves in the run: each cleared wave pays its seeded reward (coins, diamonds, items) into the run wallet and snapshots it; a "Wave N" / "Wave N complete" banner fades over the transition; debug overlay shows wave and time left; Skip wave cheat works
- XP gems and coins drop from kills (seeded DropRoller), fly to the hero inside the pickup radius and fill the run level and run wallet with XP and coin gain applied; up to 300 on the ground, extra XP merges into the oldest gem; debug overlay shows level, XP and coins
- First fight in the Run scene: seeded enemy spawning (EnemySpawner, pooled EnemyController) with elite warning and aura, contact damage with i-frames (PlayerHealth), and an auto-weapon (WeaponSystem, pooled Projectile) that fires at the nearest enemy with pierce and spread; hero death returns to the Hub; debug overlay shows HP
- Graybox Run scene (scenes/run/run.tscn): floating touch joystick (JoystickLogic, TouchJoystick), hero moving at the move_speed stat inside a 3000 px arena with a following camera; Play opens it, Android Back or Esc (debug) returns to the Hub; arrow keys move in debug builds
- `make apk`: debug APK through a Gradle build (min SDK 26, target 36); the build template in android/ is generated, not committed
- Android and iOS debug export presets (app ID com.eduardking.onlysurvive, arm64, no permissions); signing comes from editor settings, never the repo
- Graybox pause overlay (scenes/pause_overlay.tscn, PauseModel): freezes the run, run summary (wave, time, kills, currencies, items, upgrades), Restart and Return to Camp ask first and settle the run before leaving (D-026); keeps level-up choices across pause
- Graybox Hub (scenes/hub.tscn, HubModel, GameCatalog, GameFlow.boot): stats strip, Play, Gear/Upgrades/Records/Settings tabs, slot equip lists; main scene now shows the Hub.
- Headless balance simulator (`make sim`, tools/run_simulator.gd, tools/sim_run.gd) with determinism tests; baseline in docs/balance_log.md.
- Game rules as tested logic classes: StatAggregator (layered stats), RunStateMachine (exact 45 s waves, overlays, non-blocking transition), LevelProgress, UpgradePicker, RunUpgrades, SpawnRules + EnemyStats, DropRoller, WeaponLogic
- Save and economy: ProfileStore (atomic write, .bak fallback, validation, migrations), RunWallet, Settlement (exactly-once banking, crash recovery), InventoryRules (add / upgrade / salvage); Profile and Economy autoloads wired to them
- Localization: `localization/strings.csv` (English) with every data key; title uses `UI_TITLE`; `tools/check_strings.py` blocks hard-coded UI text
- `tools/check_assets.py`: asset naming lint, and `--release` placeholder (`_ph`) check; `make check-release`
- Project version 0.1.0
- `Pool`: fixed-size node pool with acquire/release hooks and tests
- Autoloads: EventBus (all planned signals), GameFlow (lifecycle signals), Profile, Economy, Audio stubs, and Debug overlay (FPS, frame time, nodes, enemies, seed; god mode, skip wave, add currency; F3 toggle; dev builds only)
- Untyped GDScript declarations are now errors; unsafe access is a warning
- Data classes (HeroData, WeaponData, EnemyData, WaveTable, WaveMixBand, BiomeData, UpgradeData, PermanentUpgradeData, EquipmentData, RewardTable, BalanceConfig, RunSummary, Stats) and 37 `.tres` files with the approved balance values; validation and formula tests
- GdUnit4 6.2.3 test framework with a sample test suite
- Makefile (`import`, `lint`, `format`, `test`, `smoke`, `check`, `hooks`), gdlint config, pre-commit hook
- GitHub Actions CI: Godot 4.8 headless import, format check, lint, tests, smoke
- Godot 4.8 project skeleton (portrait 1080×1920, Mobile renderer)
- Planning docs: roadmap, decisions, GDD, balance data, equipment spec, architecture, acceptance
- Best-practice process docs: QA, release, risk register, backlog/cut list, legal & store, ledgers
