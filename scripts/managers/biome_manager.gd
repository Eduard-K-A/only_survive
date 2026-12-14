class_name BiomeManager
extends Node2D
## Shows which biome the run is in (roadmap 4.4): the floor takes the biome colour (cross-faded
## on a change) and each wave places graybox props from a per-wave seed, so the same run seed
## always gives the same layout. Props are drawn in one batch (7.2), not nodes, and never
## collide (MVP).

## How dark the floor is compared with the biome's ground tint.
const FLOOR_DARKEN: float = 0.72
const PROP_MIN_PX: float = 18.0
const PROP_MAX_PX: float = 46.0
const PROP_SHAPES: int = 2

var current: BiomeData
## Props of this wave: [position, radius, shape] per entry.
var props: Array[Array] = []

var _config: BalanceConfig
var _schedule: BiomeSchedule
var _arena: Arena
var _from: Color
var _to: Color
var _fade_left_s: float = 0.0
var _batch: ShapeBatch


func setup(config: BalanceConfig, schedule: BiomeSchedule, arena: Arena) -> void:
	_config = config
	_schedule = schedule
	_arena = arena
	z_index = 1
	_arena.z_index = 0
	_batch = ShapeBatch.new()
	_batch.setup(_config.props_per_wave)
	add_child(_batch)


func on_wave_started(wave: int, run_seed: int, hero: Vector2) -> void:
	var biome: BiomeData = _schedule.biome_for_wave(wave)
	var target: Color = biome.ground_tint.darkened(FLOOR_DARKEN)
	if current == null:
		_arena.floor_color = target
	elif biome != current:
		_from = _arena.floor_color
		_to = target
		_fade_left_s = _config.biome_fade_s
		EventBus.biome_changed.emit(biome.id)
	current = biome
	_place_props(BiomeSchedule.variant_seed(run_seed, wave), hero)


func tick(delta: float) -> void:
	if _fade_left_s <= 0.0:
		return
	_fade_left_s = maxf(0.0, _fade_left_s - delta)
	var t: float = 1.0 - _fade_left_s / maxf(_config.biome_fade_s, 0.0001)
	_arena.floor_color = _from.lerp(_to, t)


func _place_props(prop_seed: int, hero: Vector2) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = prop_seed
	props.clear()
	var area: Rect2 = _arena.rect
	var safe_sq: float = _config.prop_safe_radius_px * _config.prop_safe_radius_px
	for i: int in _config.props_per_wave:
		var at: Vector2 = Vector2(
			rng.randf_range(area.position.x, area.end.x),
			rng.randf_range(area.position.y, area.end.y)
		)
		var r: float = rng.randf_range(PROP_MIN_PX, PROP_MAX_PX)
		var shape: int = rng.randi_range(0, PROP_SHAPES - 1)
		# Keep the rolls the same either way, so skipping a prop never shifts later ones.
		if at.distance_squared_to(hero) < safe_sq:
			continue
		props.append([at, r, shape])
	_redraw()


func _redraw() -> void:
	_batch.begin()
	for p: Array in props:
		var shape: ShapeBatch.Shape = (
			ShapeBatch.Shape.CIRCLE if int(p[2]) == 0 else ShapeBatch.Shape.SQUARE
		)
		_batch.add(p[0], p[1], current.prop_color, shape)
	_batch.end()


## Number of props in the batch (for tests and the debug overlay).
func drawn_count() -> int:
	return _batch.count()
