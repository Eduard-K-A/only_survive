# Accessibility in the run and the Settings screen (roadmap 7.4).
extends GdUnitTestSuite

const RUN_SCENE: PackedScene = preload("res://scenes/run/run.tscn")
const HUB_SCENE: PackedScene = preload("res://scenes/hub.tscn")

var _saved: Dictionary


func before_test() -> void:
	GameFlow.switch_scenes = false
	_saved = Profile.data.duplicate(true)
	Profile.data["tutorial_done"] = true


func after_test() -> void:
	GameFlow.switch_scenes = true
	Profile.data = _saved
	Profile.save()
	UiText.scale = 1.0


func _run() -> Run:
	var run: Run = auto_free(RUN_SCENE.instantiate()) as Run
	add_child(run)
	run.set_physics_process(false)
	return run


func test_reduced_motion_turns_off_hit_stop_shake_and_squash() -> void:
	Profile.data["settings"]["reduced_motion"] = true
	var run: Run = _run()
	var id: StringName = run.catalog.enemies.keys()[0]
	var elite: EnemyController = run.spawner.spawn_now(
		id, 1, true, run.player.global_position + Vector2(300.0, 0.0)
	)
	elite.take_damage(elite.hp + 1.0)
	run.health.take_hit(1.0)
	assert_bool(run.hit_stop.active()).is_false()
	assert_float(run.shake.trauma).is_equal(0.0)
	assert_float(run.spawner.hit_squash).is_equal(0.0)
	assert_float(run.spawner.flash_strength).is_less(1.0)


func test_left_joystick_moves_pause_button_left() -> void:
	Profile.data["settings"]["joystick_side"] = "left"
	var run: Run = _run()
	var pause: Button = run.find_child("PauseButton", true, false) as Button
	assert_float(pause.anchor_left).is_equal(0.0)
	assert_float(pause.offset_left).is_greater(0.0)


func test_pause_button_right_by_default() -> void:
	Profile.data["settings"]["joystick_side"] = "center"
	var run: Run = _run()
	var pause: Button = run.find_child("PauseButton", true, false) as Button
	assert_float(pause.anchor_left).is_equal(1.0)


func test_text_size_button_saves_and_rescales() -> void:
	var hub: Hub = auto_free(HUB_SCENE.instantiate()) as Hub
	add_child(hub)
	hub.press_tab(HubModel.Tab.SETTINGS)
	(hub.find_child("TextScaleButton", true, false) as Button).pressed.emit()
	var disk: Dictionary = ProfileStore.new(Profile.SAVE_PATH).load_profile()
	assert_float(float(disk["settings"]["text_scale"])).is_equal(1.15)
	assert_float(UiText.scale).is_equal(1.15)
	var button: Button = hub.find_child("TextScaleButton", true, false) as Button
	assert_int(button.get_theme_font_size(&"font_size")).is_equal(UiText.px(Hub.FONT_SIZE))
