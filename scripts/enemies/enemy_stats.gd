class_name EnemyStats
extends RefCounted
## Final stats of one spawned enemy: EnemyData scaled by wave and, for elites, by the elite
## multipliers in BalanceConfig. Built by SpawnRules.enemy_stats().

var id: StringName
var is_elite: bool = false
var hp: float
var speed: float
var contact_damage: float
var radius_px: float
var xp: int
var coin_chance: float
var diamond_chance: float
var item_chance: float
var sprite_frames: SpriteFrames
var sprite_scale: float = 0.5
var sprite_offset_px: Vector2 = Vector2.ZERO
var death_fade_s: float = 0.0
## Elites drop a guaranteed coin amount in this range (0..0 for normal enemies).
var coins_min: int = 0
var coins_max: int = 0
