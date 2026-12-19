class_name BalanceConfig
extends Resource
## Global tuning: wave timing, XP curve, score, elite rules and feature flags.

@export_group("Waves")
@export var wave_duration_s: float = 45.0
@export var wave_transition_s: float = 1.5
@export var waves_per_biome: int = 3

@export_group("Arena")
## Playable area in px, top-left at the origin; edges cannot be crossed.
@export var arena_size: Vector2 = Vector2(3000.0, 3000.0)
## Depth of the biome border band drawn outside the playable area (art plan 8a). The camera
## may scroll this far past the edge; the hero may not.
@export var border_outside_px: float = 294.0

@export_group("XP")
@export var xp_base: float = 5.0
@export var xp_growth: float = 1.25

@export_group("Score")
@export var score_per_kill: int = 10
@export var score_per_wave: int = 100
@export var score_per_second: int = 2
@export var score_per_coin: int = 5

@export_group("Elite")
@export var elite_hp_multiplier: float = 6.0
@export var elite_damage_multiplier: float = 1.3
@export var elite_radius_multiplier: float = 1.3
@export var elite_xp: int = 15
@export var elite_coins_min: int = 3
@export var elite_coins_max: int = 5
@export_range(0.0, 1.0) var elite_diamond_chance: float = 0.10
@export_range(0.0, 1.0) var elite_item_chance: float = 0.08

@export_group("Level up")
## Cards offered per level-up (GDD §6.3).
@export var level_up_offer_size: int = 3

@export_group("Feedback")
## Below this share of max HP the HUD HP number turns into a warning.
@export_range(0.0, 1.0) var low_hp_warning_ratio: float = 0.25
## Death-clip slots per live-enemy slot: corpses outlive their enemy, so fast kills need more.
@export var corpses_per_live_slot: int = 2
## White flash on an enemy that is hit.
@export var hit_flash_s: float = 0.08
## Warning circle shown at an elite's spawn point before it appears.
@export var elite_telegraph_s: float = 0.8
## Pause after the hero dies before leaving the run.
@export var death_exit_delay_s: float = 1.0

## Wave banner: seconds on screen, the last part fading out.
@export var wave_banner_s: float = 1.5
@export var wave_banner_fade_s: float = 0.4

@export_group("Biomes")
## Biome rotation, every `waves_per_biome` waves (GDD §21.7).
@export var biome_order: Array[BiomeData] = []
## Graybox props placed per wave (decorative, no collision in MVP).
@export var props_per_wave: int = 40
@export var prop_safe_radius_px: float = 200.0
@export var biome_fade_s: float = 0.5

@export_group("Tutorial")
## First-run tutorial (roadmap 6.5): seconds of joystick movement that complete the MOVE step.
@export var tutorial_move_s: float = 1.0
## Spawn interval multiplier on the first run until the first XP is collected.
@export var tutorial_spawn_interval_mult: float = 2.0

@export_group("Toasts")
## Pop-up messages (roadmap 4.3).
@export var toast_s: float = 2.0
@export var rare_toast_s: float = 3.0
@export var toast_fade_s: float = 0.3
@export var toast_max_queued: int = 3

@export_group("Pickups")
## Speed a pickup starts flying to the hero at, and how fast it speeds up.
@export var magnet_speed: float = 900.0
@export var magnet_accel: float = 1800.0
@export var pickup_radius_px: float = 12.0
## Pickups alive at once (architecture.md "Pooling"); when full, new XP merges into the oldest gem.
@export var max_live_pickups: int = 300

@export_group("Healing pickup")
## D-067, balance_data.md "Healing pickup".
@export var heal_amount: int = 20
@export_range(0.0, 1.0) var heal_chance_common: float = 0.015
@export_range(0.0, 1.0) var heal_chance_elite: float = 0.25
@export_range(0.0, 1.0) var heal_chance_boss: float = 1.0
## Hearts roll only while the hero is below this share of max HP.
@export_range(0.0, 1.0) var heal_roll_below_hp_ratio: float = 0.9
@export var heal_max_on_ground: int = 3

@export_group("Feature flags")
@export var healing_pickup_enabled: bool = false
@export var upgrade_rarity_enabled: bool = false


func xp_required(level: int) -> int:
	return int(round(xp_base * pow(xp_growth, level - 1)))


func score(kills: int, waves_completed: int, survival_s: int, coins: int) -> int:
	return (
		kills * score_per_kill
		+ waves_completed * score_per_wave
		+ survival_s * score_per_second
		+ coins * score_per_coin
	)


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if wave_duration_s <= 0.0 or wave_transition_s < 0.0 or waves_per_biome < 1:
		errors.append("wave timing is invalid")
	if xp_base <= 0.0 or xp_growth < 1.0:
		errors.append("xp_base must be > 0 and xp_growth >= 1")
	if elite_hp_multiplier < 1.0 or elite_coins_max < elite_coins_min:
		errors.append("elite parameters are invalid")
	if hit_flash_s < 0.0 or elite_telegraph_s < 0.0 or death_exit_delay_s < 0.0:
		errors.append("feedback timings must be >= 0")
	if wave_banner_s < 0.0 or wave_banner_fade_s < 0.0:
		errors.append("wave banner timings must be >= 0")
	if biome_order.is_empty() or props_per_wave < 0 or biome_fade_s < 0.0:
		errors.append("biome_order needs at least one biome; prop and fade values >= 0")
	if magnet_speed <= 0.0 or magnet_accel < 0.0 or pickup_radius_px <= 0.0 or max_live_pickups < 1:
		errors.append("pickup values must be positive")
	if heal_amount < 1 or heal_max_on_ground < 1:
		errors.append("heal amount and ground cap must be >= 1")
	if arena_size.x <= 0.0 or arena_size.y <= 0.0:
		errors.append("arena_size must be > 0")
	if border_outside_px < 0.0:
		errors.append("border_outside_px must be >= 0")
	return errors
