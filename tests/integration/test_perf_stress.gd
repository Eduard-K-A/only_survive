# Stress load (roadmap 7.2): fills the enemy pool and pickup cap; trend timing is printed only.
extends GdUnitTestSuite

const RUN_SCENE: PackedScene = preload("res://scenes/run/run.tscn")


func before_test() -> void:
	Debug.forced_seed = 7


func after_test() -> void:
	Debug.forced_seed = -1
	Debug.god_mode = false
	Debug.stress_left_s = -1.0


func test_stress_fills_pools_to_their_caps() -> void:
	var run: Run = auto_free(RUN_SCENE.instantiate()) as Run
	add_child(run)
	EventBus.debug_stress.emit()
	var start: int = Time.get_ticks_usec()
	for i: int in 120:
		run._physics_process(1.0 / 60.0)
	var ms_per_step: float = (Time.get_ticks_usec() - start) / 1000.0 / 120.0
	print("PERF headless stress: %.2f ms per physics step" % ms_per_step)
	assert_int(run.spawner.live.size()).is_equal(run.WAVES.live_cap_max)
	assert_int(run.pickups.count()).is_greater(run.BALANCE.max_live_pickups / 2)
	assert_bool(Debug.god_mode).is_true()


func test_stress_with_real_engine_frames() -> void:
	var run: Run = auto_free(RUN_SCENE.instantiate()) as Run
	add_child(run)
	EventBus.debug_stress.emit()
	for i: int in 10:
		await get_tree().physics_frame
	var start: int = Time.get_ticks_usec()
	for i: int in 120:
		await get_tree().physics_frame
	var ms: float = (Time.get_ticks_usec() - start) / 1000.0 / 120.0
	print(
		(
			"PERF headless engine frames: %.2f ms per physics frame, physics %.2f ms, process %.2f ms"
			% [
				ms,
				Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
				Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
			]
		)
	)
	assert_int(run.spawner.live.size()).is_equal(run.WAVES.live_cap_max)
	print("PERF shots fired %d kills %d" % [run.weapon.shots_fired, run.spawner.kills])
