# Biomes in the run (roadmap 4.4): floor colour per biome, change at waves 4 and 7, rotation at
# 10, same seed gives the same props, props keep clear of the hero.
extends GdUnitTestSuite

const RUN_SCENE: PackedScene = preload("res://scenes/run/run.tscn")


func before() -> void:
	GameFlow.switch_scenes = false
	Debug.forced_seed = 31


func after() -> void:
	GameFlow.switch_scenes = true
	Debug.forced_seed = -1


func _run() -> Run:
	var run: Run = auto_free(RUN_SCENE.instantiate()) as Run
	add_child(run)
	run.set_physics_process(false)
	return run


func test_first_wave_uses_jungle() -> void:
	var run: Run = _run()
	assert_str(String(run.biome_view.current.id)).is_equal("jungle")
	assert_str(run.biome_view.current.name_key).is_equal("BIOME_HAUNTED_FOREST_NAME")
	assert_object(run.arena.ground_texture).is_not_null()
	assert_int(run.biome_view.props.size()).is_greater(0)
	assert_int(run.biome_view.drawn_count()).is_equal(run.biome_view.props.size())
	assert_int(run.biome_view.current.variant_a_props.size()).is_equal(4)
	assert_int(run.biome_view.current.variant_b_props.size()).is_equal(4)
	assert_int(run.biome_view.current.variant_c_props.size()).is_equal(4)
	assert_int(run.player.z_index).is_greater(run.spawner.z_index)
	assert_int(run.biome_view.z_index).is_greater(run.player.z_index)


func test_wave_7_uses_ruined_kingdom_art() -> void:
	var run: Run = _run()
	run.biome_view.on_wave_started(7, 31, run.player.global_position)
	var biome: BiomeData = run.biome_view.current
	assert_str(String(biome.id)).is_equal("graveyard")
	assert_str(biome.name_key).is_equal("BIOME_RUINED_KINGDOM_NAME")
	assert_object(biome.ground_texture).is_not_null()
	assert_bool(biome.has_border()).is_true()
	assert_array(biome.validate()).is_empty()
	for props: Array[Texture2D] in [
		biome.variant_a_props, biome.variant_b_props, biome.variant_c_props
	]:
		assert_bool(props.is_empty()).is_false()


func test_wave_10_uses_frozen_tundra_art() -> void:
	var run: Run = _run()
	run.biome_view.on_wave_started(10, 31, run.player.global_position)
	var biome: BiomeData = run.biome_view.current
	assert_str(String(biome.id)).is_equal("tundra")
	assert_str(biome.name_key).is_equal("BIOME_FROZEN_TUNDRA_NAME")
	assert_object(biome.ground_texture).is_not_null()
	assert_bool(biome.has_border()).is_true()
	assert_array(biome.validate()).is_empty()


func test_wave_4_uses_desert_art() -> void:
	var run: Run = _run()
	run.biome_view.on_wave_started(4, 31, run.player.global_position)
	var biome: BiomeData = run.biome_view.current
	assert_str(String(biome.id)).is_equal("pyramid")
	assert_str(biome.name_key).is_equal("BIOME_DESERT_WASTELAND_NAME")
	assert_object(biome.ground_texture).is_not_null()
	assert_object(biome.ground_decal).is_not_null()
	for props: Array[Texture2D] in [
		biome.variant_a_props, biome.variant_b_props, biome.variant_c_props
	]:
		assert_bool(props.is_empty()).is_false()
	assert_int(run.biome_view.drawn_count()).is_equal(run.biome_view.props.size())


func test_art_biomes_frame_the_arena_with_a_border() -> void:
	var run: Run = _run()
	var config: BalanceConfig = load("res://resources/balance_config.tres")
	var world: Rect2 = run.arena.world_rect()
	assert_bool(world.encloses(run.arena.rect)).is_true()
	assert_float(run.arena.rect.position.x - world.position.x).is_equal(config.border_outside_px)
	assert_int(run.camera.limit_left).is_equal(int(world.position.x))
	assert_int(run.camera.limit_bottom).is_equal(int(world.end.y))
	assert_object(run.arena.border_biome).is_same(run.biome_view.current)
	for wave: int in [1, 4, 7]:
		run.biome_view.on_wave_started(wave, 31, run.player.global_position)
		var biome: BiomeData = run.biome_view.current
		assert_bool(biome.has_border()).is_true()
		assert_array(biome.validate()).is_empty()
		assert_object(run.arena.border_biome).is_same(biome)


func test_biome_changes_at_4_7_and_10_and_rotates_at_13() -> void:
	var run: Run = _run()
	var seen: Array[StringName] = []
	var on_change: Callable = func(id: StringName) -> void: seen.append(id)
	EventBus.biome_changed.connect(on_change)
	for wave: int in range(2, 14):
		run.biome_view.on_wave_started(wave, 31, run.player.global_position)
	EventBus.biome_changed.disconnect(on_change)
	assert_array(seen).is_equal([&"pyramid", &"graveyard", &"tundra", &"jungle"])


func test_same_seed_same_props() -> void:
	var run: Run = _run()
	var hero: Vector2 = run.player.global_position
	run.biome_view.on_wave_started(2, 99, hero)
	var a: Array[Array] = run.biome_view.props.duplicate(true)
	run.biome_view.on_wave_started(2, 99, hero)
	assert_array(run.biome_view.props).is_equal(a)
	run.biome_view.on_wave_started(2, 100, hero)
	assert_bool(run.biome_view.props == a).is_false()


func test_props_keep_clear_of_hero() -> void:
	var run: Run = _run()
	var hero: Vector2 = run.player.global_position
	for p: Array in run.biome_view.props:
		assert_float((p[0] as Vector2).distance_to(hero)).is_greater_equal(200.0)


func test_only_painted_prop_pixels_occlude_hero() -> void:
	var run: Run = _run()
	var prop: Array = run.biome_view.props[0]
	var texture: Texture2D = run.biome_view.current.variant_a_props[int(prop[2])]
	var image: Image = texture.get_image()
	var painted: Vector2i = Vector2i(-1, -1)
	for y: int in image.get_height():
		for x: int in image.get_width():
			if image.get_pixel(x, y).a >= 0.25:
				painted = Vector2i(x, y)
				break
		if painted.x >= 0:
			break
	assert_bool(painted.x >= 0).is_true()
	var top_left: Vector2 = (prop[0] as Vector2) - texture.get_size() / 2.0
	run.biome_view.update_hero_occlusion(
		top_left + Vector2(painted) + Vector2(0.5, 0.5), run.player.body_radius
	)
	assert_int(run.biome_view.faded_props[0]).is_equal(1)
	run.biome_view.update_hero_occlusion(Vector2(-10000, -10000), run.player.body_radius)
	assert_int(run.biome_view.faded_props[0]).is_equal(0)


func test_floor_cross_fades_on_change() -> void:
	var run: Run = _run()
	var before_color: Color = run.arena.floor_color
	run.biome_view.on_wave_started(4, 31, run.player.global_position)
	run.biome_view.tick(0.25)
	assert_bool(run.arena.floor_color == before_color).is_false()
	run.biome_view.tick(0.5)
	var pyramid: BiomeData = load("res://resources/biomes/biome_pyramid.tres")
	assert_bool(run.arena.floor_color.is_equal_approx(pyramid.ground_tint.darkened(0.72))).is_true()
	assert_object(run.arena.ground_texture).is_same(pyramid.ground_texture)
