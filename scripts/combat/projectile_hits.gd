class_name ProjectileHits
extends RefCounted
## Which enemies one projectile may still hit (balance_data.md "Weapon"): `pierce` extra
## enemies after the first, never the same enemy twice. Enemies are identified by instance id.

var _left: int = 0
var _hit: Dictionary[int, bool] = {}


func _init(pierce: int = 0) -> void:
	reset(pierce)


func reset(pierce: int) -> void:
	_left = maxi(0, pierce) + 1
	_hit.clear()


## Records a hit and returns true if this projectile may damage `enemy_id`.
func try_hit(enemy_id: int) -> bool:
	if is_spent() or _hit.has(enemy_id):
		return false
	_hit[enemy_id] = true
	_left -= 1
	return true


func is_spent() -> bool:
	return _left <= 0
