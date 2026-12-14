class_name PerfStress
extends RefCounted
## Debug stress load (roadmap 7.2): keeps the enemy pool and the pickup ground full around the
## hero so frame time can be measured at the worst density the caps allow. Seeded by the run.

## Distance band from the hero where stress enemies and pickups are placed (on and near screen).
const RING_MIN_PX: float = 200.0
const RING_MAX_PX: float = 900.0

var _rng: RandomNumberGenerator
var _ids: Array[StringName] = []


func _init(rng: RandomNumberGenerator, enemy_ids: Array[StringName]) -> void:
	_rng = rng
	_ids = enemy_ids


## Tops up enemies to the pool size and pickups to the cap, both around `center`.
func fill(spawner: EnemySpawner, pickups: PickupSystem, wave: int, center: Vector2) -> void:
	while _ids.size() > 0:
		var id: StringName = _ids[_rng.randi_range(0, _ids.size() - 1)]
		if spawner.spawn_now(id, wave, false, _around(center)) == null:
			break
	var room: int = pickups.capacity() - pickups.count()
	for i: int in room:
		pickups.drop(PickupSystem.XP, 1, _around(center))


func _around(center: Vector2) -> Vector2:
	return (
		center + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(RING_MIN_PX, RING_MAX_PX)
	)
