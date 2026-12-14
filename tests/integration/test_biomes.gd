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
	assert_int(run.biome_view.props.size()).is_greater(0)
	assert_int(run.biome_view.drawn_count()).is_equal(run.biome_view.props.size())


func test_biome_changes_at_4_and_7_and_rotates_at_10() -> void:
	var run: Run = _run()
	var seen: Array[StringName] = []
	var on_change: Callable = func(id: StringName) -> void: seen.append(id)
	EventBus.biome_changed.connect(on_change)
	for wave: int in range(2, 11):
		run.biome_view.on_wave_started(wave, 31, run.player.global_position)
	EventBus.biome_changed.disconnect(on_change)
	assert_array(seen).is_equal([&"pyramid", &"graveyard", &"jungle"])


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


func test_floor_cross_fades_on_change() -> void:
	var run: Run = _run()
	var before_color: Color = run.arena.floor_color
	run.biome_view.on_wave_started(4, 31, run.player.global_position)
	run.biome_view.tick(0.25)
	assert_bool(run.arena.floor_color == before_color).is_false()
	run.biome_view.tick(0.5)
	var pyramid: BiomeData = load("res://resources/biomes/biome_pyramid.tres")
	assert_bool(run.arena.floor_color.is_equal_approx(pyramid.ground_tint.darkened(0.72))).is_true()
