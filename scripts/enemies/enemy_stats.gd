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
## The Boss's rules (D-079), or null.
var boss: BossData
## Slam damage scaled to the wave (Boss only).
var slam_damage: float = 0.0
## Charge contact damage scaled to the wave (Boss only).
var charge_damage: float = 0.0
## Guaranteed diamonds on death (Boss); 0 = roll diamond_chance for one.
var diamonds: int = 0
var lunge_range_px: float = 0.0
var lunge_windup_s: float = 0.0
var lunge_speed: float = 0.0
var lunge_duration_s: float = 0.0
var lunge_damage_multiplier: float = 1.0
var lunge_cooldown_s: float = 0.0
## Elites drop a guaranteed coin amount in this range (0..0 for normal enemies).
var coins_min: int = 0
var coins_max: int = 0
