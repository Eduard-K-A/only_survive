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
## Every n-th prop position also gets the biome's ground decal.
const DECAL_EVERY: int = 4

var current: BiomeData
## Props of this wave: [position, radius, shape] per entry.
var props: Array[Array] = []
var faded_props: PackedByteArray = PackedByteArray()

var _config: BalanceConfig
var _schedule: BiomeSchedule
var _arena: Arena
var _from: Color
var _to: Color
var _fade_left_s: float = 0.0
var _batch: ShapeBatch
var _active_prop_textures: Array[Texture2D] = []
var _prop_images: Array[Image] = []
var _max_prop_half_extent: float = 0.0
var _variant: int = 0
var _from_texture_alpha: float = 0.0
var _to_texture_alpha: float = 0.0


func setup(config: BalanceConfig, schedule: BiomeSchedule, arena: Arena) -> void:
	_config = config
	_schedule = schedule
	_arena = arena
	z_index = 3
	_arena.z_index = 0
	_batch = ShapeBatch.new()
	_batch.setup(_config.props_per_wave)
	add_child(_batch)


func on_wave_started(wave: int, run_seed: int, hero: Vector2) -> void:
	var biome: BiomeData = _schedule.biome_for_wave(wave)
	var target: Color = biome.ground_tint.darkened(FLOOR_DARKEN)
	if current == null:
		_arena.floor_color = target
		_arena.ground_texture = biome.ground_texture
		_arena.ground_texture_alpha = 1.0 if biome.ground_texture != null else 0.0
		_arena.border_biome = biome
	elif biome != current:
		_from = _arena.floor_color
		_to = target
		_fade_left_s = _config.biome_fade_s
		_from_texture_alpha = _arena.ground_texture_alpha
		_to_texture_alpha = 1.0 if biome.ground_texture != null else 0.0
		if biome.ground_texture != null:
			_arena.ground_texture = biome.ground_texture
		_arena.border_biome = biome
		EventBus.biome_changed.emit(biome.id)
	current = biome
	_active_prop_textures = []
	_prop_images = []
	_max_prop_half_extent = 0.0
	if biome.ground_texture != null:
		_variant = _schedule.variant_for_wave(wave)
		match _variant:
			0:
				_active_prop_textures = biome.variant_a_props
			1:
				_active_prop_textures = biome.variant_b_props
			2:
				_active_prop_textures = biome.variant_c_props
		assert(not _active_prop_textures.is_empty(), "Art biome needs props for each variant")
		for texture: Texture2D in _active_prop_textures:
			_prop_images.append(texture.get_image())
			var size: Vector2 = texture.get_size()
			_max_prop_half_extent = maxf(_max_prop_half_extent, maxf(size.x, size.y) / 2.0)
	_place_props(BiomeSchedule.variant_seed(run_seed, wave), hero)


func tick(delta: float) -> void:
	if _fade_left_s <= 0.0:
		return
	_fade_left_s = maxf(0.0, _fade_left_s - delta)
	var t: float = 1.0 - _fade_left_s / maxf(_config.biome_fade_s, 0.0001)
	_arena.floor_color = _from.lerp(_to, t)
	_arena.ground_texture_alpha = lerpf(_from_texture_alpha, _to_texture_alpha, t)
	if _fade_left_s <= 0.0 and _to_texture_alpha == 0.0:
		_arena.ground_texture = null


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
		var shape_count: int = (
			_active_prop_textures.size() if current.ground_texture != null else PROP_SHAPES
		)
		var shape: int = rng.randi_range(0, shape_count - 1)
		# Keep the rolls the same either way, so skipping a prop never shifts later ones.
		if at.distance_squared_to(hero) < safe_sq:
			continue
		props.append([at, r, shape])
	faded_props.resize(props.size())
	faded_props.fill(0)
	_redraw()


## Fade only painted prop pixels covering the hero's body and upper silhouette.
func update_hero_occlusion(hero: Vector2, body_radius: float) -> void:
	if _active_prop_textures.is_empty():
		return
	var changed: bool = false
	var nearby_radius: float = (_max_prop_half_extent + body_radius) * 2.0
	var nearby_sq: float = nearby_radius * nearby_radius
	var hero_rect: Rect2 = Rect2(
		hero + Vector2(-body_radius, -body_radius * 2.0),
		Vector2(body_radius * 2.0, body_radius * 2.0)
	)
	for i: int in props.size():
		var p: Array = props[i]
		if (p[0] as Vector2).distance_squared_to(hero) > nearby_sq:
			if faded_props[i] == 1:
				faded_props[i] = 0
				changed = true
			continue
		var texture: Texture2D = _active_prop_textures[int(p[2])]
		var image: Image = _prop_images[int(p[2])]
		var top_left: Vector2 = (p[0] as Vector2) - texture.get_size() / 2.0
		var occluded: bool = false
		if hero_rect.intersects(Rect2(top_left, texture.get_size())):
			for y: int in 3:
				for x: int in 3:
					var sample: Vector2 = (
						hero + Vector2((x - 1) * body_radius, (y - 2) * body_radius) - top_left
					)
					var pixel: Vector2i = Vector2i(sample.floor())
					if (
						pixel.x >= 0
						and pixel.y >= 0
						and pixel.x < image.get_width()
						and pixel.y < image.get_height()
					):
						if image.get_pixelv(pixel).a >= 0.25:
							occluded = true
							break
				if occluded:
					break
		var state: int = 1 if occluded else 0
		if faded_props[i] != state:
			faded_props[i] = state
			changed = true
	if changed:
		queue_redraw()


func _redraw() -> void:
	_batch.begin()
	if current.ground_texture == null:
		for p: Array in props:
			var shape: ShapeBatch.Shape = (
				ShapeBatch.Shape.CIRCLE if int(p[2]) == 0 else ShapeBatch.Shape.SQUARE
			)
			_batch.add(p[0], p[1], current.prop_color, shape)
	_batch.end()
	queue_redraw()


func _draw() -> void:
	if current == null or current.ground_texture == null:
		return
	var scatter: Texture2D = current.ground_scatter
	if scatter != null:
		var scatter_size: Vector2 = scatter.get_size() * 0.6
		for i: int in props.size():
			if i % 3 == 0:
				var at: Vector2 = props[i][0]
				draw_texture_rect(
					scatter,
					Rect2(at - scatter_size / 2.0, scatter_size),
					false,
					Color(1, 1, 1, 0.65),
					i % 2 == 0
				)
	var decal: Texture2D = current.ground_decal
	if decal != null and _variant in current.decal_variants:
		var decal_size: Vector2 = decal.get_size()
		for i: int in props.size():
			if i % DECAL_EVERY == 1:
				var at: Vector2 = props[i][0]
				draw_texture_rect(decal, Rect2(at - decal_size / 2.0, decal_size), false)
	for i: int in props.size():
		var p: Array = props[i]
		var texture: Texture2D = _active_prop_textures[int(p[2])]
		var size: Vector2 = texture.get_size()
		var tint: Color = Color(
			1, 1, 1, current.occluded_prop_alpha if faded_props[i] == 1 else 1.0
		)
		draw_texture_rect(texture, Rect2((p[0] as Vector2) - size / 2.0, size), false, tint)


## Number of props in the batch (for tests and the debug overlay).
func drawn_count() -> int:
	return props.size() if current.ground_texture != null else _batch.count()
