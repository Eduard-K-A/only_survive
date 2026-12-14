# Death -> Results (roadmap 4.5): settled once before the screen, records updated, buttons
# navigate without settling again, Back goes Home.
extends GdUnitTestSuite

const RUN_SCENE: PackedScene = preload("res://scenes/run/run.tscn")
const RESULTS_SCENE: PackedScene = preload("res://scenes/results.tscn")


func before() -> void:
	GameFlow.switch_scenes = false
	Debug.forced_seed = 8


func after() -> void:
	GameFlow.switch_scenes = true
	Debug.forced_seed = -1


func test_death_settles_once_and_updates_records() -> void:
	var run: Run = auto_free(RUN_SCENE.instantiate()) as Run
	add_child(run)
	run.set_physics_process(false)
	GameFlow.start_run()
	var runs_before: int = int(Profile.data["records"]["total_runs"])
	var settled: Array[int] = [0]
	var on_settle: Callable = func(_id: String) -> void: settled[0] += 1
	EventBus.settlement_completed.connect(on_settle)
	run.spawner.kills = 5
	run.health.take_hit(1000.0)
	for i: int in 70:
		run._physics_process(1.0 / 60.0)
	EventBus.settlement_completed.disconnect(on_settle)
	assert_int(settled[0]).is_equal(1)
	assert_int(int(Profile.data["records"]["total_runs"])).is_equal(runs_before + 1)
	assert_int(GameFlow.current_screen).is_equal(GameFlow.Screen.RESULTS)
	assert_int(GameFlow.last_summary.kills).is_equal(5)


func test_results_buttons_wait_then_navigate() -> void:
	var s: RunSummary = RunSummary.new()
	s.wave_reached = 2
	GameFlow.last_summary = s
	GameFlow.last_result = null
	var screen: Results = auto_free(RESULTS_SCENE.instantiate()) as Results
	add_child(screen)
	GameFlow.current_screen = GameFlow.Screen.RESULTS
	screen.press_home()
	assert_int(GameFlow.current_screen).is_equal(GameFlow.Screen.RESULTS)
	await get_tree().create_timer(0.6).timeout
	screen.press_run_again()
	assert_int(GameFlow.current_screen).is_equal(GameFlow.Screen.RUN)


func test_back_on_results_goes_home() -> void:
	GameFlow.current_screen = GameFlow.Screen.RESULTS
	GameFlow._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_int(GameFlow.current_screen).is_equal(GameFlow.Screen.HUB)
