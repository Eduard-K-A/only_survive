# Inventory rows (roadmap 4.8, equipment_spec.md): only owned items of the slot, rarity order,
# bonus text at the owned rarity, change against the equipped item, unknown ids skipped.
extends GdUnitTestSuite

var _catalog: Dictionary[StringName, EquipmentData]


func before_test() -> void:
	_catalog = GameCatalog.load_default().equipment


func _profile(owned: Dictionary, equipped_weapon: String = "") -> Dictionary:
	var p: Dictionary = ProfileStore.default_profile()
	p["equipment"]["owned"] = owned
	p["equipment"]["equipped"]["weapon"] = equipped_weapon
	return p


func _weapon_ids() -> Array[String]:
	var ids: Array[String] = []
	for id: StringName in _catalog:
		if _catalog[id].slot == EquipmentData.Slot.WEAPON:
			ids.append(String(id))
	ids.sort()
	return ids


func test_only_owned_items_of_slot_sorted_by_rarity() -> void:
	var w: Array[String] = _weapon_ids()
	var p: Dictionary = _profile({w[0]: 0, w[1]: 2, "removed_item": 1})
	var rows: Array[InventoryModel.Entry] = InventoryModel.entries(
		p, _catalog, EquipmentData.Slot.WEAPON
	)
	assert_int(rows.size()).is_equal(2)
	assert_str(String(rows[0].item.id)).is_equal(w[1])
	assert_int(rows[0].rarity).is_equal(2)


func test_bonus_text_and_delta_against_equipped() -> void:
	var w: Array[String] = _weapon_ids()
	var p: Dictionary = _profile({w[0]: 0, w[1]: 1}, w[0])
	var rows: Array[InventoryModel.Entry] = InventoryModel.entries(
		p, _catalog, EquipmentData.Slot.WEAPON
	)
	var rare: InventoryModel.Entry = rows[0]
	assert_str(rare.primary_text).starts_with("+10%")
	assert_float(rare.delta).is_equal_approx(0.05, 0.0001)
	assert_bool(rows[1].equipped).is_true()
	assert_float(rows[1].delta).is_equal(0.0)


func test_amount_text() -> void:
	assert_str(InventoryModel.amount_text(Stats.Op.PCT, 0.18)).is_equal("+18%")
	assert_str(InventoryModel.amount_text(Stats.Op.FLAT, 35.0)).is_equal("+35")
	assert_str(InventoryModel.amount_text(Stats.Op.FLAT, 0.2)).is_equal("+0.2")
