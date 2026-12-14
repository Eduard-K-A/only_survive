# First-run tutorial in the run and in Settings (roadmap 6.5).
extends GdUnitTestSuite

const RUN_SCENE: PackedScene = preload("res://scenes/run/run.tscn")
const HUB_SCENE: PackedScene = preload("res://scenes/hub.tscn")

var _saved: Dictionary


func before_test() -> void:
	GameFlow.switch_scenes = false
	_saved = Profile.data.duplicate(true)


func after_test() -> void:
	GameFlow.switch_scenes = true
	Profile.data = _saved
	Profile.save()


func _run(done: bool) -> Run:
	Profile.data["tutorial_done"] = done
	var run: Run = auto_free(RUN_SCENE.instantiate()) as Run
	add_child(run)
	run.set_physics_process(false)
	return run


func _disk() -> Dictionary:
	return ProfileStore.new(Profile.SAVE_PATH).load_profile()


func test_first_run_shows_hint_and_slows_spawns() -> void:
	var run: Run = _run(false)
	assert_bool(run.tutorial.is_active()).is_true()
	run.tutorial_view._process(0.0)
	assert_bool(run.tutorial_view.visible).is_true()
	run.input_source = func() -> Vector2: return Vector2.RIGHT
	run._physics_process(0.02)
	assert_float(run.spawner.spawn_time_scale).is_less(1.0)


func test_xp_pickup_advances_and_points_at_gem() -> void:
	var run: Run = _run(false)
	run.tutorial.tick_move(Run.BALANCE.tutorial_move_s, true)
	run.pickups.drop(PickupSystem.XP, 1, run.player.global_position + Vector2(200.0, 0.0))
	assert_bool(run.nearest_gem_on_screen().is_finite()).is_true()
	run._on_pickup_collected(PickupSystem.XP, 1)
	assert_int(run.tutorial.step).is_equal(TutorialModel.Step.PICK)
	# No cards yet: the PICK hint waits for the level-up screen.
	run.tutorial_view._process(0.0)
	assert_bool(run.level_up.is_open()).is_false()
	assert_bool((run.tutorial_view.find_child("Hint", true, false) as Label).visible).is_false()


func test_skip_hides_and_saves_done() -> void:
	var run: Run = _run(false)
	run.tutorial_view.skip_button.pressed.emit()
	assert_bool(run.tutorial_view.visible).is_false()
	assert_bool(bool(_disk()["tutorial_done"])).is_true()


func test_not_shown_once_done() -> void:
	var run: Run = _run(true)
	assert_bool(run.tutorial.is_active()).is_false()
	run.tutorial_view._process(0.0)
	assert_bool(run.tutorial_view.visible).is_false()


func test_settings_can_replay() -> void:
	Profile.data["tutorial_done"] = true
	Profile.save()
	var hub: Hub = auto_free(HUB_SCENE.instantiate()) as Hub
	add_child(hub)
	hub.press_tab(HubModel.Tab.SETTINGS)
	(hub.find_child("ReplayTutorial", true, false) as Button).pressed.emit()
	assert_bool(bool(_disk()["tutorial_done"])).is_false()
	var again: Button = hub.find_child("ReplayTutorial", true, false) as Button
	assert_bool(again.disabled).is_true()
