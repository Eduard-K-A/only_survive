# HUD in the Run scene (roadmap 3.9): values follow the run, pause button freezes, pause during
# level-up keeps the cards, Return to Camp settles once.
extends GdUnitTestSuite

const RUN_SCENE: PackedScene = preload("res://scenes/run/run.tscn")
const STEP: float = 1.0 / 60.0


func before() -> void:
	GameFlow.switch_scenes = false
	Debug.forced_seed = 11


func after() -> void:
	GameFlow.switch_scenes = true
	Debug.forced_seed = -1


func _run() -> Run:
	var run: Run = auto_free(RUN_SCENE.instantiate()) as Run
	add_child(run)
	run.set_physics_process(false)
	return run


func _hud(run: Run) -> Hud:
	return run.find_children("*", "Hud", true, false)[0] as Hud


func test_hud_follows_the_run() -> void:
	var run: Run = _run()
	run.health.take_hit(20.0)
	Economy.add_coins(7)
	run._physics_process(STEP)
	assert_int(run.hud.hp).is_equal(80)
	assert_int(run.hud.wave).is_equal(1)
	assert_int(run.hud.coins).is_equal(7)
	assert_str(run.hud.time_text()).is_equal("0:45")


func test_pause_button_opens_menu_and_freezes() -> void:
	var run: Run = _run()
	_hud(run).press_pause()
	assert_int(run.pause.view).is_equal(PauseModel.View.MENU)
	var left: float = run.machine.wave_time_left_s()
	for i: int in 60:
		run._physics_process(STEP)
	assert_float(run.machine.wave_time_left_s()).is_equal(left)


func test_pause_during_level_up_keeps_cards() -> void:
	var run: Run = _run()
	EventBus.debug_level_up.emit()
	var offer: Array[UpgradeData] = run.level_up.offer.duplicate()
	run.open_pause()
	run.pause.resume()
	assert_array(run.level_up.offer).is_equal(offer)
	assert_bool(run.machine.is_simulation_frozen()).is_true()


func test_return_to_camp_settles_once() -> void:
	var run: Run = _run()
	GameFlow.start_run()
	var settled: Array[String] = []
	var on_settle: Callable = func(id: String) -> void: settled.append(id)
	EventBus.settlement_completed.connect(on_settle)
	run.open_pause()
	run.pause.ask_return()
	run.pause.confirm()
	run.pause.confirm()
	EventBus.settlement_completed.disconnect(on_settle)
	assert_int(settled.size()).is_equal(1)
	assert_int(GameFlow.current_screen).is_equal(GameFlow.Screen.HUB)
