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
