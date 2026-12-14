# Pause overlay navigation (roadmap 4.10): every button leads somewhere; confirm settles and hides.
extends GdUnitTestSuite

const OVERLAY_SCENE: PackedScene = preload("res://scenes/pause_overlay.tscn")
const CONFIG: BalanceConfig = preload("res://resources/balance_config.tres")

var _settled: int


func _overlay() -> PauseOverlay:
	_settled = 0
	var machine: RunStateMachine = RunStateMachine.new(CONFIG)
	machine.start()
	var settle: Callable = func(_s: RunSummary) -> Settlement.Result:
		_settled += 1
		return Settlement.Result.new()
	var overlay: PauseOverlay = auto_free(OVERLAY_SCENE.instantiate()) as PauseOverlay
	overlay.setup(PauseModel.new(machine, settle))
	add_child(overlay)
	var summary: RunSummary = RunSummary.new()
	summary.upgrade_ids = [&"armor"]
	overlay.show_pause(summary)
	return overlay


func _press(overlay: PauseOverlay, button_name: String) -> void:
	var b: Button = overlay.find_child(button_name, true, false) as Button
	assert_object(b).is_not_null()
	b.pressed.emit()


func test_resume_hides() -> void:
	var overlay: PauseOverlay = _overlay()
	assert_bool(overlay.visible).is_true()
	_press(overlay, "ResumeButton")
	assert_bool(overlay.visible).is_false()


func test_restart_cancel_then_return_confirm() -> void:
	var overlay: PauseOverlay = _overlay()
	_press(overlay, "RestartButton")
	assert_int(overlay.model.view).is_equal(PauseModel.View.CONFIRM_RESTART)
	_press(overlay, "CancelButton")
	assert_int(overlay.model.view).is_equal(PauseModel.View.MENU)
	_press(overlay, "ReturnButton")
	_press(overlay, "ConfirmButton")
	assert_int(_settled).is_equal(1)
	assert_bool(overlay.visible).is_false()
