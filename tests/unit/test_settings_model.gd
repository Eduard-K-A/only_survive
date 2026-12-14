# Settings (roadmap 6.3): defaults, clamping, cycling side, unknown keys kept, audio applied.
extends GdUnitTestSuite

const CONTROLS: ControlsConfig = preload("res://resources/controls_config.tres")


func _model(p: Dictionary) -> SettingsModel:
	return SettingsModel.new(p, CONTROLS)


func test_defaults() -> void:
	var m: SettingsModel = _model(ProfileStore.default_profile())
	assert_float(m.volume("music")).is_equal_approx(0.8, 0.0001)
	assert_bool(m.flag("screen_shake")).is_true()
	assert_str(m.side()).is_equal("center")


func test_volume_and_size_are_clamped() -> void:
	var p: Dictionary = ProfileStore.default_profile()
	var m: SettingsModel = _model(p)
	m.set_volume("music", 3.0)
	m.set_volume("sfx", -1.0)
	m.set_joystick_size(9.0)
	assert_float(float(p["settings"]["music"])).is_equal(1.0)
	assert_float(float(p["settings"]["sfx"])).is_equal(0.0)
	assert_float(m.joystick_size()).is_equal(CONTROLS.size_max)


func test_toggle_and_side_cycle() -> void:
	var p: Dictionary = ProfileStore.default_profile()
	var m: SettingsModel = _model(p)
	m.toggle("vibration")
	assert_bool(bool(p["settings"]["vibration"])).is_false()
	m.next_side()
	assert_str(m.side()).is_equal("left")
	m.next_side()
	m.next_side()
	assert_str(m.side()).is_equal("center")


func test_bad_values_fall_back_and_unknown_keys_stay() -> void:
	var p: Dictionary = ProfileStore.default_profile()
	p["settings"]["joystick_side"] = "upside_down"
	p["settings"]["future_key"] = 7
	var m: SettingsModel = _model(p)
	m.toggle("not_a_flag")
	assert_str(m.side()).is_equal("center")
	assert_int(int(p["settings"]["future_key"])).is_equal(7)
	assert_bool(p["settings"].has("not_a_flag")).is_false()


func test_apply_audio_sets_bus_volume() -> void:
	var p: Dictionary = ProfileStore.default_profile()
	var m: SettingsModel = _model(p)
	m.set_volume("sfx", 0.5)
	m.apply_audio()
	var i: int = AudioServer.get_bus_index(&"SFX")
	assert_int(i).is_greater_equal(0)
	assert_float(AudioServer.get_bus_volume_db(i)).is_equal_approx(linear_to_db(0.5), 0.01)
