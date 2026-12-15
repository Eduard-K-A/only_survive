class_name HeroData
extends Resource
## Base hero stats (balance_data.md "Hero").

@export var id: StringName = &""
@export var name_key: String = ""
@export var max_hp: int = 100
@export var atk: float = 10.0
@export var def: int = 0
@export var move_speed: float = 220.0
@export var move_speed_max: float = 400.0
@export var pickup_radius: float = 60.0
@export var pickup_radius_max: float = 240.0
@export var iframes_s: float = 0.5
@export var hp_regen: float = 0.0
## Collision and arena-edge radius of the hero body.
@export var body_radius_px: float = 32.0
## Animations (idle, run, attack, hit, death, hub_idle); null draws the graybox circle.
@export var sprite_frames: SpriteFrames
## Drawn size of the sprite frames (frames are exported at 2x for sharp scaling).
@export var sprite_scale: float = 0.5
## Frame offset that puts the hero's pelvis on the body centre, in frame px.
@export var sprite_offset_px: Vector2 = Vector2.ZERO
## Lantern flare on attack (stand-in VFX until step 6): position from the body centre,
## radius and duration.
@export var flare_offset_px: Vector2 = Vector2.ZERO
@export var flare_radius_px: float = 0.0
@export var flare_s: float = 0.0


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if id == &"":
		errors.append("id is empty")
	if max_hp <= 0:
		errors.append("max_hp must be > 0")
	if atk <= 0.0:
		errors.append("atk must be > 0")
	if def < 0:
		errors.append("def must be >= 0")
	if move_speed <= 0.0 or move_speed > move_speed_max:
		errors.append("move_speed must be in (0, move_speed_max]")
	if pickup_radius <= 0.0 or pickup_radius > pickup_radius_max:
		errors.append("pickup_radius must be in (0, pickup_radius_max]")
	if body_radius_px <= 0.0:
		errors.append("body_radius_px must be > 0")
	if sprite_scale <= 0.0:
		errors.append("sprite_scale must be > 0")
	if flare_radius_px < 0.0 or flare_s < 0.0:
		errors.append("flare radius and duration must be >= 0")
	if iframes_s < 0.0:
		errors.append("iframes_s must be >= 0")
	return errors
