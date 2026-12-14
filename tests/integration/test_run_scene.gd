# Run scene smoke (roadmap 3.2): it builds, a joystick drag moves the player at stat speed,
# edges hold, pause freezes, and Back/Esc open the pause menu (3.9).
extends GdUnitTestSuite

const RUN_SCENE: PackedScene = preload("res://scenes/run/run.tscn")


func before() -> void:
	GameFlow.switch_scenes = false


func after() -> void:
	GameFlow.switch_scenes = true


func _run() -> Run:
	var run: Run = auto_free(RUN_SCENE.instantiate()) as Run
	add_child(run)
	run.set_physics_process(false)  # the test steps physics by hand
	return run


func _drag_right(run: Run) -> void:
	var safe: Rect2 = run.joystick.safe_area()
	var start: Vector2 = Vector2(safe.get_center().x, safe.end.y - 100.0)
	run.joystick.logic.press(0, start, safe)
	run.joystick.logic.drag(0, start + Vector2(run.joystick.logic.radius(), 0.0))


func test_scene_builds_with_player_in_arena_center() -> void:
	var run: Run = _run()
	assert_object(run.find_child("Player", true, false)).is_not_null()
	assert_vector(run.player.global_position).is_equal(run.arena.rect.get_center())
	assert_int(run.machine.state).is_equal(RunStateMachine.State.WAVE_ACTIVE)


func test_drag_moves_player_at_move_speed() -> void:
	var run: Run = _run()
	var start: Vector2 = run.player.global_position
	_drag_right(run)
	run._physics_process(0.5)
	var expected: float = run.stats.get_stat(Stats.MOVE_SPEED) * 0.5
	assert_float(run.player.global_position.x - start.x).is_equal_approx(expected, 0.01)
	assert_float(run.player.global_position.y).is_equal_approx(start.y, 0.01)


func test_player_stops_at_arena_edge() -> void:
	var run: Run = _run()
	_drag_right(run)
	for i: int in 60:
		run._physics_process(0.5)
	assert_float(run.player.global_position.x).is_equal_approx(
		run.arena.rect.end.x - run.player.body_radius, 0.01
	)


func test_paused_run_does_not_move() -> void:
	var run: Run = _run()
	var start: Vector2 = run.player.global_position
	run.machine.set_paused(true)
	_drag_right(run)
	run._physics_process(0.5)
	assert_vector(run.player.global_position).is_equal(start)


func test_back_opens_pause_menu() -> void:
	var run: Run = _run()
	GameFlow.start_run()
	GameFlow._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_int(GameFlow.current_screen).is_equal(GameFlow.Screen.RUN)
	assert_int(run.pause.view).is_equal(PauseModel.View.MENU)
	assert_bool(run.machine.is_simulation_frozen()).is_true()
	GameFlow.return_to_hub()


func test_play_requested_starts_run() -> void:
	GameFlow.return_to_hub()
	EventBus.play_requested.emit()
	assert_int(GameFlow.current_screen).is_equal(GameFlow.Screen.RUN)
	GameFlow.return_to_hub()
