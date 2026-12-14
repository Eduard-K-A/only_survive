# Settings tab on the Hub (roadmap 6.3): toggles save, reset needs two confirmations.
extends GdUnitTestSuite

const HUB_SCENE: PackedScene = preload("res://scenes/hub.tscn")

var _saved: Dictionary


func before_test() -> void:
	GameFlow.switch_scenes = false
	_saved = Profile.data.duplicate(true)


func after_test() -> void:
	GameFlow.switch_scenes = true
	Profile.data = _saved
	Profile.save()


func _hub() -> Hub:
	var hub: Hub = auto_free(HUB_SCENE.instantiate()) as Hub
	add_child(hub)
	hub.press_tab(HubModel.Tab.SETTINGS)
	return hub


func _disk() -> Dictionary:
	return ProfileStore.new(Profile.SAVE_PATH).load_profile()


func test_toggle_saves_at_once() -> void:
	var hub: Hub = _hub()
	var before: bool = bool(Profile.data["settings"]["screen_shake"])
	(hub.find_child("Toggle_screen_shake", true, false) as Button).pressed.emit()
	assert_bool(bool(_disk()["settings"]["screen_shake"])).is_equal(not before)


func test_reset_needs_two_confirmations_and_cancel_keeps_data() -> void:
	var hub: Hub = _hub()
	Profile.data["wallet"]["coins"] = 77
	Profile.save()
	hub.press_reset()
	assert_object(hub.find_child("ResetYes", true, false)).is_not_null()
	hub.press_reset_cancel()
	assert_int(int(Profile.data["wallet"]["coins"])).is_equal(77)
	hub.press_reset()
	hub.press_reset()
	assert_int(int(_disk()["wallet"]["coins"])).is_equal(77)
	hub.press_reset()
	assert_int(int(_disk()["wallet"]["coins"])).is_equal(0)
	assert_int(hub.model.coins()).is_equal(0)
