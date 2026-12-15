class_name WeaponSystem
extends Node2D
## The hero's auto-weapon (roadmap 3.3). WeaponLogic decides when and how hard to fire; this
## node aims at the nearest enemy in range and owns the pooled projectiles.

## Emitted once per volley (the hero plays its attack).
signal fired

var shots_fired: int = 0
var live: Array[Projectile] = []

var _weapon: WeaponData
var _logic: WeaponLogic
var _pool: Pool
## All projectiles in one draw call (roadmap 7.2).
var _batch: ShapeBatch


func setup(weapon: WeaponData) -> void:
	_weapon = weapon
	_logic = WeaponLogic.new(weapon)
	_pool = Pool.new()
	add_child(_pool)
	_pool.setup(Projectile.new, weapon.max_live_projectiles)
	_batch = ShapeBatch.new()
	_batch.setup(weapon.max_live_projectiles)
	add_child(_batch)


## One physics step. The Run scene skips it while frozen (pause, level-up).
func step(
	delta: float, origin: Vector2, targets: PackedVector2Array, stats: StatAggregator
) -> void:
	for i: int in range(live.size() - 1, -1, -1):
		if not live[i].step(delta):
			_pool.release(live[i])
			live.remove_at(i)
	if _logic.tick(delta):
		var index: int = WeaponLogic.nearest_target(origin, targets, _weapon.range_px)
		if index >= 0:
			_fire(origin, targets[index], stats)
	_redraw()


func _redraw() -> void:
	_batch.begin()
	for p: Projectile in live:
		_batch.add(
			to_local(p.global_position), p.radius(), Projectile.COLOR, ShapeBatch.Shape.CIRCLE
		)
	_batch.end()


func _fire(origin: Vector2, target: Vector2, stats: StatAggregator) -> void:
	var count: int = int(stats.get_stat(Stats.PROJECTILE_COUNT))
	var damage: float = _logic.damage_per_projectile(stats.get_stat(Stats.ATK), count)
	var aim: Vector2 = origin.direction_to(target)
	for offset: float in _logic.spread_offsets(count):
		var p: Projectile = _pool.acquire() as Projectile
		if p == null:
			break
		p.launch(
			origin,
			aim.rotated(offset) * _weapon.projectile_speed,
			_weapon.projectile_lifetime_s,
			damage,
			_weapon.pierce,
			_weapon.projectile_radius_px
		)
		live.append(p)
	shots_fired += 1
	fired.emit()
	_logic.on_fired(stats.get_stat(Stats.ATTACK_SPEED))
