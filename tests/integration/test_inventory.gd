# Equipment on the Hub (roadmap 4.8): list owned items, open detail, equip saves and changes
# Hub stats, unequip restores them.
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


func _weapon(hub: Hub) -> EquipmentData:
	for id: StringName in hub.catalog.equipment:
		if hub.catalog.equipment[id].slot == EquipmentData.Slot.WEAPON:
			return hub.catalog.equipment[id]
	return null


func test_equip_from_detail_changes_stats_and_saves() -> void:
	var hub: Hub = auto_free(HUB_SCENE.instantiate()) as Hub
	add_child(hub)
	var item: EquipmentData = _weapon(hub)
	Profile.data["equipment"]["owned"][String(item.id)] = 1
	Profile.data["equipment"]["equipped"]["weapon"] = ""
	var atk_before: float = hub.model.stats().get_stat(Stats.ATK)
	hub.press_tab(HubModel.Tab.EQUIPMENT)
	hub.press_slot(EquipmentData.Slot.WEAPON)
	assert_object(hub.find_child("Item_%s" % item.id, true, false)).is_not_null()
	hub.press_open_item(item.id)
	(hub.find_child("EquipButton", true, false) as Button).pressed.emit()
	assert_float(hub.model.stats().get_stat(Stats.ATK)).is_greater(atk_before)
	var on_disk: Dictionary = ProfileStore.new(Profile.SAVE_PATH).load_profile()
	assert_str(str(on_disk["equipment"]["equipped"]["weapon"])).is_equal(String(item.id))
	hub.press_slot(EquipmentData.Slot.WEAPON)
	hub.press_open_item(item.id)
	(hub.find_child("UnequipButton", true, false) as Button).pressed.emit()
	assert_float(hub.model.stats().get_stat(Stats.ATK)).is_equal(atk_before)
