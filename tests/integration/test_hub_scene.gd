# Hub navigation smoke (roadmap 4.9): the scene builds, tabs switch, slot list opens and closes.
# Uses press_* methods (what the buttons call) so no input simulation is needed.
extends GdUnitTestSuite

const HUB_SCENE: PackedScene = preload("res://scenes/hub.tscn")


func before() -> void:
	GameFlow.switch_scenes = false


func after() -> void:
	GameFlow.switch_scenes = true


func test_hub_navigation() -> void:
	var hub: Hub = auto_free(HUB_SCENE.instantiate()) as Hub
	add_child(hub)
	assert_object(hub.find_child("PlayButton", true, false)).is_not_null()
	for t: HubModel.Tab in HubModel.Tab.values():
		hub.press_tab(t)
		assert_int(hub.model.tab).is_equal(t)
	hub.press_tab(HubModel.Tab.EQUIPMENT)
	hub.press_slot(EquipmentData.Slot.BOOTS)
	assert_int(hub.model.open_slot).is_equal(EquipmentData.Slot.BOOTS)
	hub._close_list()
	assert_int(hub.model.open_slot).is_equal(-1)


func test_play_emits_play_requested() -> void:
	var hub: Hub = auto_free(HUB_SCENE.instantiate()) as Hub
	add_child(hub)
	var emitted: Array[bool] = [false]
	var on_play: Callable = func() -> void: emitted[0] = true
	EventBus.play_requested.connect(on_play)
	hub.press_play()
	EventBus.play_requested.disconnect(on_play)
	assert_bool(emitted[0]).is_true()


func test_camp_screens_close_with_the_knob_and_back() -> void:
	var hub: Hub = auto_free(HUB_SCENE.instantiate()) as Hub
	add_child(hub)
	assert_int(hub.model.tab).is_equal(HubModel.Tab.CAMP)
	assert_bool(GameFlow.hub_screen_open).is_false()
	hub.press_tab(HubModel.Tab.UPGRADES)
	assert_bool(GameFlow.hub_screen_open).is_true()
	hub.press_close()
	assert_int(hub.model.tab).is_equal(HubModel.Tab.CAMP)
	hub.press_tab(HubModel.Tab.SETTINGS)
	GameFlow.back_requested_in_hub.emit()
	assert_int(hub.model.tab).is_equal(HubModel.Tab.CAMP)
	assert_bool(GameFlow.hub_screen_open).is_false()


func test_camp_knobs_are_full_touch_targets() -> void:
	var hub: Hub = auto_free(HUB_SCENE.instantiate()) as Hub
	add_child(hub)
	for knob_name: String in ["SettingsKnob", "CloseButton"]:
		var knob: Button = hub.find_child(knob_name, true, false) as Button
		assert_float(knob.custom_minimum_size.x).is_greater_equal(96.0)
		assert_float(knob.custom_minimum_size.y).is_greater_equal(96.0)
