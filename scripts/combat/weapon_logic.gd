class_name WeaponLogic
extends RefCounted
## Auto-weapon rules (GDD §5.1, balance_data.md "Weapon"). The WeaponSystem node owns the fire
## timer and pooled projectiles; this class holds the maths so it can be tested headless.

var _weapon: WeaponData
var _cooldown_left_s: float = 0.0


func _init(weapon: WeaponData) -> void:
	_weapon = weapon


## Index of the closest target within range, or -1. Uses squared distances (no sqrt per enemy).
static func nearest_target(origin: Vector2, targets: PackedVector2Array, range_px: float) -> int:
	var best: int = -1
	var best_d2: float = range_px * range_px
	for i: int in targets.size():
		var d2: float = origin.distance_squared_to(targets[i])
		if d2 <= best_d2:
			best_d2 = d2
			best = i
	return best


## Seconds between shots: base cooldown divided by the ATTACK_SPEED stat, never below the minimum.
func cooldown_s(attack_speed: float) -> float:
	return maxf(_weapon.cooldown_s / maxf(attack_speed, 0.001), _weapon.cooldown_min_s)


## Damage of one projectile. Each extra projectile lowers per-projectile damage by the penalty,
## so Extra Projectile trades focus for coverage (GDD §6.4).
func damage_per_projectile(atk: float, projectile_count: int) -> float:
	var extra: int = maxi(0, projectile_count - 1)
	var factor: float = maxf(0.0, 1.0 - _weapon.extra_projectile_damage_penalty * extra)
	return atk * _weapon.damage_multiplier * factor


## Angle offsets in radians, centred on the aim direction: 1 -> [0], 2 -> [-s/2, s/2], ...
func spread_offsets(projectile_count: int) -> PackedFloat32Array:
	var offsets: PackedFloat32Array = []
	var step: float = deg_to_rad(_weapon.spread_deg)
	var start: float = -step * (projectile_count - 1) / 2.0
	for i: int in projectile_count:
		offsets.append(start + step * i)
	return offsets


## Advances the fire timer. Returns true when a shot should fire now; the timer only resets
## when the caller actually fires (has a target), so the first shot at a new enemy is instant.
func tick(delta: float) -> bool:
	_cooldown_left_s = maxf(0.0, _cooldown_left_s - delta)
	return _cooldown_left_s <= 0.0


func on_fired(attack_speed: float) -> void:
	_cooldown_left_s = cooldown_s(attack_speed)
