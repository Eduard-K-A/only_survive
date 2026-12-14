extends Node
## Global signal hub (architecture.md "Signals"). Declarations only: no state, no logic.
## Systems emit and listen here so gameplay never references UI and vice versa.

@warning_ignore_start("unused_signal")

# Run
signal play_requested
signal run_started(run_id: String, run_seed: int)
signal wave_started(wave: int, biome_id: StringName, variant: int)
signal wave_cleared(wave: int, reward: Dictionary)
signal biome_changed(biome_id: StringName)
signal run_paused(paused: bool)
signal run_ended(summary: RunSummary)

# Player
signal player_damaged(amount: int, hp: int, max_hp: int)
signal player_healed(amount: int, hp: int, max_hp: int)
signal player_died

# Combat and progression
signal enemy_killed(enemy_id: StringName, position: Vector2, is_elite: bool)
signal xp_gained(amount: int, xp: int, xp_required: int)
signal level_up(level: int, choices: Array[UpgradeData])
signal upgrade_chosen(upgrade: UpgradeData, stacks: int)
signal pickup_collected(kind: StringName, amount: int)
signal item_dropped(item_id: StringName, rarity: int)

# Economy
signal currency_changed(currency: StringName, run_amount: int, banked_amount: int)
signal settlement_completed(run_id: String)
signal purchase_completed(upgrade_id: StringName, level: int)

# App lifecycle
signal app_backgrounded
signal app_resumed

# Debug (dev builds only; emitted by Debug)
signal debug_skip_wave
signal debug_level_up
signal debug_stress
signal debug_add_currency(currency: StringName, amount: int)

@warning_ignore_restore("unused_signal")
