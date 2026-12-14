# Game feel wired into the run (roadmap 7.3).
extends GdUnitTestSuite

const RUN_SCENE: PackedScene = preload("res://scenes/run/run.tscn")

var _saved: Dictionary


func before_test() -> void:
	GameFlow.switch_scenes = false
	_saved = Profile.data.duplicate(true)
	Profile.data["tutorial_done"] = true


func after_test() -> void:
	GameFlow.switch_scenes = true
	Profile.data = _saved


func _run() -> Run:
	var run: Run = auto_free(RUN_SCENE.instantiate()) as Run
	add_child(run)
	run.set_physics_process(false)
	return run


func _enemy(run: Run, elite: bool) -> EnemyController:
	var id: StringName = run.catalog.enemies.keys()[0]
	return run.spawner.spawn_now(id, 1, elite, run.player.global_position + Vector2(300.0, 0.0))


func test_hit_shows_a_damage_number() -> void:
	var run: Run = _run()
	_enemy(run, false).take_damage(1.0)
	assert_int(run.damage_numbers.live_count()).is_equal(1)


func test_elite_kill_hit_stops_and_shakes() -> void:
	var run: Run = _run()
	var elite: EnemyController = _enemy(run, true)
	elite.take_damage(elite.hp + 1.0)
	assert_bool(run.hit_stop.active()).is_true()
	assert_float(run.shake.trauma).is_greater(0.0)


func test_normal_kill_does_not_hit_stop() -> void:
	var run: Run = _run()
	var e: EnemyController = _enemy(run, false)
	e.take_damage(e.hp + 1.0)
	assert_bool(run.hit_stop.active()).is_false()


func test_hero_hit_shakes_and_buzzes() -> void:
	var run: Run = _run()
	run.health.take_hit(1.0)
	assert_float(run.shake.trauma).is_greater(0.0)
	assert_int(run.haptics.buzzes).is_equal(1)


func test_settings_turn_effects_off() -> void:
	Profile.data["settings"]["screen_shake"] = false
	Profile.data["settings"]["damage_numbers"] = false
	Profile.data["settings"]["vibration"] = false
	var run: Run = _run()
	_enemy(run, false).take_damage(1.0)
	run.health.take_hit(1.0)
	assert_int(run.damage_numbers.live_count()).is_equal(0)
	assert_float(run.shake.trauma).is_equal(0.0)
	assert_int(run.haptics.buzzes).is_equal(0)
