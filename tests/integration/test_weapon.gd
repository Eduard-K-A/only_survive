# Hero weapon in the Run scene (roadmap 3.3): no shot without a target, nearest enemy first,
# Chaser dies to two shots, pierce, freeze.
extends GdUnitTestSuite

const RUN_SCENE: PackedScene = preload("res://scenes/run/run.tscn")
const STEP: float = 1.0 / 60.0


func before() -> void:
	GameFlow.switch_scenes = false
	Debug.forced_seed = 99


func after() -> void:
	GameFlow.switch_scenes = true
	Debug.forced_seed = -1


func _run() -> Run:
	var run: Run = auto_free(RUN_SCENE.instantiate()) as Run
	add_child(run)
	# The test steps the weapon by hand, so the run (and its wave spawning) stays off.
	run.set_physics_process(false)
	return run


## Steps the weapon and lets physics update overlaps between steps.
func _fight(run: Run, seconds: float) -> void:
	for i: int in int(seconds / STEP):
		run.weapon.step(STEP, run.player.global_position, run.spawner.live_positions(), run.stats)
		await get_tree().physics_frame


func _hold(enemy: EnemyController) -> EnemyController:
	enemy.stats.speed = 0.0
	return enemy


func test_no_shot_without_target_in_range() -> void:
	var run: Run = _run()
	_hold(run.spawner.spawn_now(&"chaser", 1, false, run.player.global_position + Vector2(800, 0)))
	await _fight(run, 0.5)
	assert_int(run.weapon.shots_fired).is_equal(0)


func test_chaser_dies_to_two_shots() -> void:
	var run: Run = _run()
	var kills: Array[int] = [0]
	var on_kill: Callable = func(_id: StringName, _p: Vector2, _e: bool) -> void: kills[0] += 1
	EventBus.enemy_killed.connect(on_kill)
	var enemy: EnemyController = _hold(
		run.spawner.spawn_now(&"chaser", 1, false, run.player.global_position + Vector2(200, 0))
	)
	await _fight(run, 1.5)
	EventBus.enemy_killed.disconnect(on_kill)
	assert_int(kills[0]).is_equal(1)
	assert_float(enemy.hp).is_less_equal(0.0)
	assert_int(run.weapon.shots_fired).is_equal(2)


func test_aims_at_nearest_enemy() -> void:
	var run: Run = _run()
	var hero: Vector2 = run.player.global_position
	var far: EnemyController = _hold(
		run.spawner.spawn_now(&"tank", 1, false, hero + Vector2(-400, 0))
	)
	var near: EnemyController = _hold(
		run.spawner.spawn_now(&"tank", 1, false, hero + Vector2(0, 200))
	)
	await _fight(run, 0.4)
	assert_float(near.hp).is_less(near.stats.hp)
	assert_float(far.hp).is_equal(far.stats.hp)


func test_frozen_run_does_not_fire() -> void:
	var run: Run = _run()
	run.set_physics_process(true)
	_hold(run.spawner.spawn_now(&"chaser", 1, false, run.player.global_position + Vector2(200, 0)))
	run.machine.set_paused(true)
	await get_tree().create_timer(0.3).timeout
	assert_int(run.weapon.shots_fired).is_equal(0)
