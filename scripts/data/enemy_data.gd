class_name EnemyData
extends Resource
## One enemy archetype at wave 1 (balance_data.md "Enemies"). The elite roll spawns the type
## marked `is_elite_character` (D-078) with its own values; without one, elites are built from a
## base type using the elite multipliers in BalanceConfig.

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

@export_group("Elite")
## The character an elite roll spawns (D-078); it never appears in the normal wave mix.
@export var is_elite_character: bool = false

@export_group("Boss")
## Set only on the Boss (D-079); it never appears in the wave mix or as an elite.
@export var boss: BossData

@export_group("Lunge")
## Starts a lunge when the target is this close; 0 = no lunge (D-078).
@export var lunge_range_px: float = 0.0
## Stands still with the spear raised this long before dashing (telegraph clip).
@export var lunge_windup_s: float = 0.6
@export var lunge_speed: float = 420.0
@export var lunge_duration_s: float = 0.35
## Contact damage is multiplied by this while dashing.
@export var lunge_damage_multiplier: float = 1.5
@export var lunge_cooldown_s: float = 3.0


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if id == &"":
		errors.append("id is empty")
	if hp <= 0.0 or speed <= 0.0 or contact_damage < 0.0 or radius_px <= 0.0:
		errors.append("hp, speed, radius must be > 0 and contact_damage >= 0")
	if sprite_scale <= 0.0 or death_fade_s < 0.0:
		errors.append("sprite_scale must be > 0 and death_fade_s >= 0")
	if lunge_range_px < 0.0 or lunge_windup_s < 0.0 or lunge_speed < 0.0:
		errors.append("lunge range, wind-up and speed must be >= 0")
	if lunge_duration_s < 0.0 or lunge_cooldown_s < 0.0 or lunge_damage_multiplier < 0.0:
		errors.append("lunge duration, cooldown and damage multiplier must be >= 0")
	if boss != null:
		errors.append_array(boss.validate())
	if xp < 0:
		errors.append("xp must be >= 0")
	for chance: float in [coin_chance, diamond_chance, item_chance]:
		if chance < 0.0 or chance > 1.0:
			errors.append("drop chances must be in [0, 1]")
			break
	return errors
