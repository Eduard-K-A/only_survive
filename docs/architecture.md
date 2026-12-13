# Architecture — ONLY SURVIVE

Read this before any code task. Rules: `CLAUDE.md`. Decisions: `decisions.md`.

## Layers

```
Presentation (scenes/ui, HUD, screens)   ← listens to EventBus, calls manager APIs, owns NO rules
        │ signals ↑    calls ↓
Gameplay (no UI knowledge)               RunManager, PlayerController, WeaponSystem, EnemySpawner,
                                          EnemyController, PickupSystem, UpgradeManager, BiomeManager,
                                          StatAggregator, Pool
Meta (persistent)                        Profile (save/load/migrate), Economy (wallets, purchases,
                                          settlement), Inventory (equipment)
Data (resources/*.tres)                  every tunable number
```

Type safety: `debug/gdscript/warnings/untyped_declaration` is set to **error** in project.godot, so untyped code does not load. Unsafe property, method and argument access are warnings, which the smoke test treats as failures.

Rule of thumb: everything except the Presentation layer must be testable headless with no scene tree UI.

**Pattern: logic class + thin node.** Each system's rules live in a `RefCounted` class with no scene dependencies (tested in `tests/unit/`). The Godot node for that system holds references, calls the logic from `_physics_process`, and relays signals to `EventBus`.

| Logic class (tested) | File | Used by (node, P3/P4) |
|---|---|---|
| `StatAggregator` | scripts/managers/stat_aggregator.gd | Player, Hub stats |
| `RunStateMachine` | scripts/managers/run_state_machine.gd | RunManager |
| `LevelProgress`, `UpgradePicker`, `RunUpgrades` | scripts/upgrades/ | RunManager, Level-Up screen |
| `SpawnRules`, `EnemyStats` | scripts/enemies/ | EnemySpawner, EnemyController |
| `DropRoller` | scripts/pickups/drop_roller.gd | PickupSystem, wave reward |
| `WeaponLogic` | scripts/combat/weapon_logic.gd | WeaponSystem |
| `ProfileStore` | scripts/meta/profile_store.gd | `Profile` autoload |
| `RunWallet`, `Settlement`, `InventoryRules` | scripts/meta/ | `Economy` autoload |

## Autoloads (singletons), registered in `project.godot`

| Autoload | Responsibility | Owns state? |
|---|---|---|
| `EventBus` | Signal declarations only, no logic | No |
| `GameFlow` | Scene transitions: Boot → Hub ↔ Run → Results; app lifecycle (focus/background) | Current screen |
| `Profile` | Load, save, migrate `user://profile.json`; atomic write + `.bak` | Persistent profile |
| `Economy` | Run wallet, banked wallet, purchases, **idempotent settlement** | Run wallet |
| `Audio` | Buses (Master/Music/SFX/UI), pooled SFX players, duplicate cap | Volumes |
| `Debug` | Dev-build only: overlay, cheats, seed display. Stripped from release | Flags |

Gameplay managers (`RunManager` and the rest) are **nodes inside the Run scene**, not autoloads, so a new run begins with fresh state.

## Signals (`EventBus`)

```
# run
run_started(run_id: String, run_seed: int)
wave_started(wave: int, biome_id: StringName, variant: int)
wave_cleared(wave: int, reward: Dictionary)
biome_changed(biome_id: StringName)
run_paused(paused: bool)
run_ended(summary: RunSummary)
# player
player_damaged(amount: int, hp: int, max_hp: int)
player_healed(amount: int, hp: int, max_hp: int)
player_died()
# combat / progression
enemy_killed(enemy_id: StringName, position: Vector2, is_elite: bool)
xp_gained(amount: int, xp: int, xp_required: int)
level_up(level: int, choices: Array[UpgradeData])
upgrade_chosen(upgrade: UpgradeData, stacks: int)
pickup_collected(kind: StringName, amount: int)
item_dropped(item_id: StringName, rarity: int)
# economy
currency_changed(currency: StringName, run_amount: int, banked_amount: int)
settlement_completed(run_id: String)
purchase_completed(upgrade_id: StringName, level: int)
# app lifecycle (GameFlow)
app_backgrounded()
app_resumed()
# debug (dev builds only)
debug_skip_wave()
debug_add_currency(currency: StringName, amount: int)
```

Signals are added as features need them; keep this list in sync.

## Data classes (`scripts/data/`, `class_name`, extend `Resource`)

`HeroData`, `WeaponData`, `EnemyData`, `WaveConfig` (+ `WaveTable`), `BiomeData`, `UpgradeData`, `PermanentUpgradeData`, `EquipmentData`, `RewardTable`, `BalanceConfig` (global: score formula, caps, transition times, XP curve).
Values come from `balance_data.md`. Exported vars with type hints and `@export_range` where a range applies.

## Stat aggregation (single path)

`final = (base + Σflat) × (1 + Σpct_permanent) × (1 + Σpct_equipment) × (1 + Σpct_run)`, then clamped per stat.
Stacks within a layer add; layers multiply. Only `StatAggregator` computes final stats. Nothing else writes them.

## Run state machine (D-022)

```
RUN_START → WAVE_ACTIVE ──timer 0──► WAVE_TRANSITION (1.5 s, sim runs, no spawns) ──► WAVE_ACTIVE (wave+1)
                │  ▲
   level-up ────┘  └── choice made          overlays freeze sim + timer: LEVEL_UP, PAUSED
WAVE_ACTIVE ──hp ≤ 0──► PLAYER_DEAD ──► RESULTS (settle) ──► Hub | new run
```

## Determinism

One `RandomNumberGenerator` per run, seeded from `run_id` (or a forced debug seed). Every random roll (spawns, drops, upgrade choices, biome variants) uses it **in a fixed order**. The same seed plus the same inputs gives the same run, which is the basis of the simulator and of bug reports.

## Pooling & performance

`Pool` node pre-allocates enemies (150), projectiles (200), pickups (300) and damage numbers (40). Acquire/release; never `queue_free` pooled nodes. No `get_node` or allocation in per-frame loops; use squared-distance checks. Collision layers: 1 world, 2 player, 3 enemy, 4 player_projectile, 5 pickup.

## Save schema v1 (`user://profile.json`)

```json
{
  "schema_version": 1,
  "wallet": {"coins": 0, "diamonds": 0},
  "permanent_upgrades": {"starting_health": 0},
  "equipment": {"owned": {"item_id": 0}, "equipped": {"weapon": "", "head": "", "body": "", "boots": ""}},
  "records": {"best_wave": 0, "best_time_s": 0, "best_score": 0, "total_runs": 0, "total_kills": 0},
  "settings": {"master": 1.0, "music": 0.8, "sfx": 1.0, "vibration": true, "damage_numbers": true,
               "screen_shake": true, "joystick_side": "center", "joystick_size": 1.0},
  "last_settled_run_id": "",
  "pending_run": null
}
```

`pending_run` is the snapshot of an unbanked run wallet, written at each wave clear and on app background (D-041). Settlement banks it and sets `last_settled_run_id` **in the same atomic write**.

## Folder map

```
scenes/{boot,hub,run,ui,debug}/   scripts/{autoload,core,data,managers,meta,player,enemies,combat,pickups,upgrades,ui}/
resources/{heroes,weapons,enemies,waves,biomes,upgrades,equipment,rewards}/   tests/{unit,integration,fixtures}/
tools/ (sim_run.gd, scripts)      assets/ (exported art/audio)   art_src/ (Krita sources)
```
