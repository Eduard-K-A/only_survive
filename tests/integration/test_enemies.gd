# Enemies in the Run scene (roadmap 3.4 + 3.5 node): chase, contact damage with i-frames,
# elites, death signal, live cap, freeze, hero death.
extends GdUnitTestSuite

const RUN_SCENE: PackedScene = preload("res://scenes/run/run.tscn")
const STEP: float = 1.0 / 60.0


func before() -> void:
	GameFlow.switch_scenes = false
	Debug.forced_seed = 1234


func after() -> void:
	GameFlow.switch_scenes = true
	Debug.forced_seed = -1


func _run() -> Run:
	var run: Run = auto_free(RUN_SCENE.instantiate()) as Run
	add_child(run)
	run.set_physics_process(false)  # the test steps the run by hand
	return run


func _physics_frames(n: int) -> void:
	for i: int in n:
		await get_tree().physics_frame


func test_enemy_chases_hero() -> void:
	var run: Run = _run()
	var hero: Vector2 = run.player.global_position
	var enemy: EnemyController = run.spawner.spawn_now(&"chaser", 1, false, hero + Vector2(600, 0))
	for i: int in 60:
		run._physics_process(STEP)
	assert_float(enemy.global_position.x - hero.x).is_equal_approx(600.0 - enemy.stats.speed, 1.0)


func test_contact_hurts_once_per_iframe_window() -> void:
	var run: Run = _run()
	var enemy: EnemyController = run.spawner.spawn_now(
		&"chaser", 1, false, run.player.global_position
	)
	enemy.stats.speed = 0.0
	await _physics_frames(3)
	run._physics_process(STEP)
	var after_first: int = run.health.hp
	assert_int(after_first).is_equal(run.health.max_hp - 8)
	for i: int in 20:  # well inside the 0.5 s i-frames
		run._physics_process(STEP)
	assert_int(run.health.hp).is_equal(after_first)
	assert_bool(run.player.hurt).is_true()


func test_elite_is_stronger() -> void:
	var run: Run = _run()
	var normal: EnemyController = run.spawner.spawn_now(&"chaser", 1, false, Vector2(100, 100))
	var elite: EnemyController = run.spawner.spawn_now(&"chaser", 1, true, Vector2(200, 100))
	assert_bool(elite.stats.is_elite).is_true()
	assert_float(elite.hp).is_equal_approx(normal.hp * 6.0, 0.001)
	assert_float(elite.stats.radius_px).is_greater(normal.stats.radius_px)


func test_death_emits_enemy_killed_once() -> void:
	var run: Run = _run()
	var enemy: EnemyController = run.spawner.spawn_now(&"chaser", 1, false, Vector2(100, 100))
	var kills: Array[StringName] = []
	var on_kill: Callable = func(id: StringName, _p: Vector2, _e: bool) -> void: kills.append(id)
	EventBus.enemy_killed.connect(on_kill)
	assert_bool(enemy.take_damage(10.0)).is_false()
	assert_bool(enemy.take_damage(10.0)).is_true()
	assert_bool(enemy.take_damage(10.0)).is_false()
	EventBus.enemy_killed.disconnect(on_kill)
	assert_array(kills).is_equal([&"chaser"])
	assert_int(run.spawner.live.size()).is_equal(0)
	assert_int(run.spawner.kills).is_equal(1)


func test_spawning_respects_live_cap() -> void:
	var run: Run = _run()
	Debug.god_mode = true
	for i: int in 60 * 40:  # 40 s of wave 1
		run._physics_process(STEP)
	Debug.god_mode = false
	assert_int(run.spawner.live.size()).is_greater(0)
	assert_int(run.spawner.live.size()).is_less_equal(40)


func test_nothing_moves_or_spawns_while_paused() -> void:
	var run: Run = _run()
	var enemy: EnemyController = run.spawner.spawn_now(&"chaser", 1, false, Vector2(100, 100))
	run.machine.set_paused(true)
	for i: int in 120:
		run._physics_process(STEP)
	assert_vector(enemy.global_position).is_equal(Vector2(100, 100))
	assert_int(run.spawner.live.size()).is_equal(1)


func test_hero_death_shows_results() -> void:
	var run: Run = _run()
	GameFlow.start_run()
	run.health.take_hit(1000.0)
	assert_int(run.machine.state).is_equal(RunStateMachine.State.PLAYER_DEAD)
	for i: int in 61:  # 1.0 s exit delay
		run._physics_process(STEP)
	assert_int(GameFlow.current_screen).is_equal(GameFlow.Screen.RESULTS)


func test_boss_wave_holds_until_the_boss_dies() -> void:
	var run: Run = _run()
	Debug.god_mode = true
	run.spawner.on_wave_started(3)
	assert_bool(run.spawner.boss_active()).is_true()
	for i: int in 120:  # 1.5 s warning circle
		run._physics_process(STEP)
	var boss: EnemyController = run.spawner.boss
	assert_object(boss).is_not_null()
	assert_bool(run.hud.has_boss()).is_true()
	boss.take_damage(boss.hp)
	for i: int in 30:  # the kill's hit-stop skips a few frames
		run._physics_process(STEP)
	assert_object(run.spawner.boss).is_null()
	assert_bool(run.spawner.boss_active()).is_false()
	assert_bool(run.hud.has_boss()).is_false()
	Debug.god_mode = false


func test_boss_slam_hits_the_hero_inside_the_ring() -> void:
	var run: Run = _run()
	var hero: Vector2 = run.player.global_position
	var hp: int = run.health.hp
	run._on_boss_slam(hero + Vector2(500, 0), 220.0, 30.0)
	assert_int(run.health.hp).is_equal(hp)
	run._on_boss_slam(hero + Vector2(100, 0), 220.0, 30.0)
	assert_int(run.health.hp).is_less(hp)
