class_name WeaponSystem
extends Node2D
## The hero's auto-weapon (roadmap 3.3). WeaponLogic decides when and how hard to fire; this
## node aims at the nearest enemy in range and owns the pooled projectiles.

## Emitted once per volley (the hero plays its attack).
signal fired
## Presentation only (A-030): a volley left `at` toward `angle`.
signal shot(at: Vector2, angle: float)
## A bolt hit something at `at`; `spent` when it will not fly on.
signal bolt_hit(at: Vector2, angle: float, spent: bool)

var shots_fired: int = 0
var live: Array[Projectile] = []

var _weapon: WeaponData
var _logic: WeaponLogic
var _pool: Pool
## All projectiles in one draw call (roadmap 7.2).
var _batch: ShapeBatch
var _sprites: SpriteBatch
var _art: VfxArt


func setup(weapon: WeaponData, art: VfxArt = null) -> void:
	_art = art
	_weapon = weapon
	_logic = WeaponLogic.new(weapon)
	_pool = Pool.new()
	add_child(_pool)
	_pool.setup(Projectile.new, weapon.max_live_projectiles)
	_batch = ShapeBatch.new()
	_batch.setup(weapon.max_live_projectiles)
	add_child(_batch)
	if _art != null:
		_sprites = SpriteBatch.new()
		_sprites.name = "SpriteBatch"
		_sprites.setup(weapon.max_live_projectiles, _art.atlas)
		add_child(_sprites)


## One physics step. The Run scene skips it while frozen (pause, level-up).
func step(
	delta: float, origin: Vector2, targets: PackedVector2Array, stats: StatAggregator
) -> void:
	for i: int in range(live.size() - 1, -1, -1):
		var alive: bool = live[i].step(delta)
		if live[i].hits_this_step > 0:
			bolt_hit.emit(live[i].global_position, live[i].heading(), not alive)
		if not alive:
			_pool.release(live[i])
			live.remove_at(i)
	if _logic.tick(delta):
		var index: int = WeaponLogic.nearest_target(origin, targets, _weapon.range_px)
		if index >= 0:
			_fire(origin, targets[index], stats)
	_redraw()


func _redraw() -> void:
	if _art != null:
		_sprites.begin()
		for p: Projectile in live:
			_sprites.add(
				to_local(p.global_position),
				_art.size_of(&"bolt_fly"),
				_art.frame(&"bolt_fly", p.age_s, true),
				Color.WHITE,
				p.heading()
			)
		_sprites.end()
		return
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
	shot.emit(origin, aim.angle())
	_logic.on_fired(stats.get_stat(Stats.ATTACK_SPEED))
