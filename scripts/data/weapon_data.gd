class_name WeaponData
extends Resource
## Weapon tuning (balance_data.md "Weapon").

@export var id: StringName = &""
@export var name_key: String = ""
@export var damage_multiplier: float = 1.0
@export var cooldown_s: float = 0.6
@export var cooldown_min_s: float = 0.15
@export var range_px: float = 450.0
@export var projectile_speed: float = 900.0
@export var projectile_lifetime_s: float = 0.8
@export var pierce: int = 0
@export var projectile_count: int = 1
@export var spread_deg: float = 10.0
@export var extra_projectile_damage_penalty: float = 0.15
@export var projectile_radius_px: float = 10.0
## Pool size: projectiles alive at once (architecture.md "Pooling").
@export var max_live_projectiles: int = 200


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if id == &"":
		errors.append("id is empty")
	if damage_multiplier <= 0.0:
		errors.append("damage_multiplier must be > 0")
	if cooldown_min_s <= 0.0 or cooldown_s < cooldown_min_s:
		errors.append("cooldown_s must be >= cooldown_min_s > 0")
	if range_px <= 0.0 or projectile_speed <= 0.0 or projectile_lifetime_s <= 0.0:
		errors.append("range, projectile speed and lifetime must be > 0")
	if pierce < 0 or projectile_count < 1:
		errors.append("pierce must be >= 0 and projectile_count >= 1")
	if extra_projectile_damage_penalty < 0.0 or extra_projectile_damage_penalty >= 1.0:
		errors.append("extra_projectile_damage_penalty must be in [0, 1)")
	if projectile_radius_px <= 0.0 or max_live_projectiles < 1:
		errors.append("projectile_radius_px must be > 0 and max_live_projectiles >= 1")
	return errors
