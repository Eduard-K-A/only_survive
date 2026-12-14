# Waves in the Run scene (roadmap 3.7): exact 45 s, reward once, snapshot, transition keeps the
# fight going, pause holds the timer, skip-wave cheat.
extends GdUnitTestSuite

const RUN_SCENE: PackedScene = preload("res://scenes/run/run.tscn")
const STEP: float = 1.0 / 60.0


func before() -> void:
	GameFlow.switch_scenes = false
	Debug.forced_seed = 42


func after() -> void:
	GameFlow.switch_scenes = true
	Debug.forced_seed = -1
	Debug.god_mode = false


func _run() -> Run:
	var run: Run = auto_free(RUN_SCENE.instantiate()) as Run
	add_child(run)
	run.set_physics_process(false)
	Debug.god_mode = true
	return run


func _seconds(run: Run, s: float) -> void:
	for i: int in roundi(s / STEP):
		run._physics_process(STEP)


func test_wave_one_ends_at_45_seconds_with_one_reward() -> void:
	var run: Run = _run()
	var cleared: Array[Dictionary] = []
	var on_clear: Callable = func(_w: int, r: Dictionary) -> void: cleared.append(r)
	EventBus.wave_cleared.connect(on_clear)
	_seconds(run, 44.9)
	assert_int(cleared.size()).is_equal(0)
	_seconds(run, 0.2)
	EventBus.wave_cleared.disconnect(on_clear)
	assert_int(cleared.size()).is_equal(1)
	assert_int(int(cleared[0]["coins"])).is_between(8, 15)
	assert_int(Economy.wallet.coins).is_greater_equal(int(cleared[0]["coins"]))
	assert_int(run.machine.state).is_equal(RunStateMachine.State.WAVE_TRANSITION)
	assert_str(" ".join(run.toasts.texts())).contains("+%d" % int(cleared[0]["coins"]))


func test_cleared_wave_is_snapshotted() -> void:
	var run: Run = _run()
	Profile.data.erase("pending_run")
	run.machine.skip_wave()
	assert_bool(Profile.data.has("pending_run")).is_true()
	Profile.data.erase("pending_run")


func test_transition_keeps_enemies_moving() -> void:
	var run: Run = _run()
	var enemy: EnemyController = run.spawner.spawn_now(
		&"chaser", 1, false, run.player.global_position + Vector2(500, 0)
	)
	run.machine.skip_wave()
	var before_x: float = enemy.global_position.x
	_seconds(run, 0.5)
	assert_float(enemy.global_position.x).is_less(before_x)


func test_next_wave_starts_after_transition() -> void:
	var run: Run = _run()
	var started: Array[int] = []
	var on_start: Callable = func(w: int, _b: StringName, _v: int) -> void: started.append(w)
	EventBus.wave_started.connect(on_start)
	run.machine.skip_wave()
	_seconds(run, 1.6)
	EventBus.wave_started.disconnect(on_start)
	assert_array(started).is_equal([2])
	assert_int(run.machine.wave).is_equal(2)


func test_pause_holds_wave_timer() -> void:
	var run: Run = _run()
	_seconds(run, 1.0)
	var left: float = run.machine.wave_time_left_s()
	run.machine.set_paused(true)
	_seconds(run, 5.0)
	assert_float(run.machine.wave_time_left_s()).is_equal_approx(left, 0.0001)


func test_skip_wave_cheat_uses_event_bus() -> void:
	var run: Run = _run()
	EventBus.debug_skip_wave.emit()
	assert_int(run.machine.waves_completed).is_equal(1)


func test_wave_toast_not_repeated_after_pause() -> void:
	var run: Run = _run()
	run.machine.skip_wave()
	var count: int = run.toasts.size()
	run.machine.set_paused(true)
	run.machine.set_paused(false)
	run._on_wave_completed(1)
	assert_int(run.toasts.size()).is_less_equal(count)


func test_rare_item_gets_its_own_toast() -> void:
	var run: Run = _run()
	var id: StringName = run.catalog.equipment.keys()[0]
	Economy.add_item(id, 2)
	assert_bool(run.toasts.current().rare).is_true()
	Economy.add_item(id, 0)
	assert_int(run.toasts.size()).is_equal(1)
