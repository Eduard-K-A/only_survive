class_name Stats
extends RefCounted
## Stat identifiers and modifier operations shared by every data class and StatAggregator.

enum Op { FLAT, PCT }

const MAX_HP: StringName = &"max_hp"
const ATK: StringName = &"atk"
const DEF: StringName = &"def"
const MOVE_SPEED: StringName = &"move_speed"
const PICKUP_RADIUS: StringName = &"pickup_radius"
const ATTACK_SPEED: StringName = &"attack_speed"
const PROJECTILE_COUNT: StringName = &"projectile_count"
const HP_REGEN: StringName = &"hp_regen"
const XP_GAIN: StringName = &"xp_gain"
const COIN_GAIN: StringName = &"coin_gain"

const ALL: Array[StringName] = [
	MAX_HP,
	ATK,
	DEF,
	MOVE_SPEED,
	PICKUP_RADIUS,
	ATTACK_SPEED,
	PROJECTILE_COUNT,
	HP_REGEN,
	XP_GAIN,
	COIN_GAIN,
]


static func is_valid(stat: StringName) -> bool:
	return ALL.has(stat)
