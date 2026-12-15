class_name EnemyData
extends Resource
## One enemy archetype at wave 1 (balance_data.md "Enemies"). Elites are built from a base type
## using the elite multipliers in BalanceConfig.

@export var id: StringName = &""
@export var name_key: String = ""
@export var hp: float = 20.0
@export var speed: float = 110.0
@export var contact_damage: float = 8.0
@export var xp: int = 1
@export_range(0.0, 1.0) var coin_chance: float = 0.15
@export_range(0.0, 1.0) var diamond_chance: float = 0.005
@export_range(0.0, 1.0) var item_chance: float = 0.005
@export var radius_px: float = 28.0
## Animation set (clips move, hit, death); without it the enemy draws as a graybox shape.
@export var sprite_frames: SpriteFrames
## Drawn size of the frames (frames are exported at 2x for sharp scaling).
@export var sprite_scale: float = 0.5
## Frame offset that puts the rig root on the body centre, in frame px.
@export var sprite_offset_px: Vector2 = Vector2.ZERO
## After the death clip, the corpse fades out over this long.
@export var death_fade_s: float = 0.3


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if id == &"":
		errors.append("id is empty")
	if hp <= 0.0 or speed <= 0.0 or contact_damage < 0.0 or radius_px <= 0.0:
		errors.append("hp, speed, radius must be > 0 and contact_damage >= 0")
	if sprite_scale <= 0.0 or death_fade_s < 0.0:
		errors.append("sprite_scale must be > 0 and death_fade_s >= 0")
	if xp < 0:
		errors.append("xp must be >= 0")
	for chance: float in [coin_chance, diamond_chance, item_chance]:
		if chance < 0.0 or chance > 1.0:
			errors.append("drop chances must be in [0, 1]")
			break
	return errors
