# Interruptions (roadmap 7.5): calls, notifications, alarms and screen-off arrive as focus-out
# and/or paused notifications, often both and sometimes repeated. The run must pause once, keep
# any level-up cards, stay paused on return, and bank only once.
extends GdUnitTestSuite

const RUN_SCENE: PackedScene = preload("res://scenes/run/run.tscn")

var _saved: Dictionary


func before_test() -> void:
	GameFlow.switch_scenes = false
	_saved = Profile.data.duplicate(true)
	Profile.data["tutorial_done"] = true


func after_test() -> void:
	GameFlow.switch_scenes = true
	AudioServer.set_bus_mute(0, false)
	Profile.data = _saved
	Profile.save()


func _run() -> Run:
	var run: Run = auto_free(RUN_SCENE.instantiate()) as Run
	add_child(run)
	run.set_physics_process(false)
	return run


func _interrupt() -> void:
	# A call or the notification shade: focus goes first, then the app may be paused too.
	GameFlow._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	GameFlow._notification(Node.NOTIFICATION_APPLICATION_PAUSED)


func _come_back() -> void:
	GameFlow._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	GameFlow._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)


func test_repeated_notifications_pause_once_and_stay_paused() -> void:
	var run: Run = _run()
	var opened: Array[int] = [0]
	var count: Callable = func(paused: bool) -> void: opened[0] += 1 if paused else 0
	EventBus.run_paused.connect(count)
	_interrupt()
	_interrupt()
	_come_back()
	EventBus.run_paused.disconnect(count)
	assert_int(opened[0]).is_equal(1)
	assert_int(run.pause.view).is_equal(PauseModel.View.MENU)
	assert_bool(run.machine.is_simulation_frozen()).is_true()
	assert_bool(AudioServer.is_bus_mute(0)).is_false()


func test_level_up_cards_survive_an_interruption() -> void:
	var run: Run = _run()
	run._debug_level_up()
	assert_bool(run.level_up.is_open()).is_true()
	var offer: Array[UpgradeData] = run.level_up.offer.duplicate()
	_interrupt()
	_come_back()
	assert_int(run.pause.view).is_equal(PauseModel.View.MENU)
	run.pause_view.press_resume()
	assert_bool(run.level_up.is_open()).is_true()
	assert_array(run.level_up.offer).is_equal(offer)
	assert_bool(run.machine.is_simulation_frozen()).is_true()


func test_confirm_dialog_survives_an_interruption() -> void:
	var run: Run = _run()
	run.open_pause()
	run.pause.ask_return()
	_interrupt()
	_come_back()
	assert_int(run.pause.view).is_equal(PauseModel.View.CONFIRM_RETURN)


func test_dead_hero_is_not_paused_by_an_interruption() -> void:
	var run: Run = _run()
	run.health.take_hit(run.health.max_hp * 10.0)
	_interrupt()
	assert_int(run.pause.view).is_equal(PauseModel.View.CLOSED)


func test_leaving_after_interruptions_banks_once() -> void:
	var run: Run = _run()
	var before: int = int(Profile.data["wallet"]["coins"])
	Economy.add_coins(7)
	_interrupt()
	_come_back()
	_interrupt()
	run.pause.ask_return()
	assert_object(run.pause.confirm()).is_not_null()
	assert_bool(Economy.settle_run().settled).is_false()
	assert_int(int(Profile.data["wallet"]["coins"])).is_equal(before + 7)
