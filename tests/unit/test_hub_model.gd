# Hub screen logic (roadmap 4.9): tabs, stats strip, slot lists, equipping.
extends GdUnitTestSuite

var _catalog: GameCatalog
var _profile: Dictionary
var _model: HubModel


func before_test() -> void:
	_catalog = GameCatalog.load_default()
	_profile = ProfileStore.default_profile()
	_model = HubModel.new(_catalog, _profile)


func test_catalog_loads_all_data() -> void:
	assert_object(_catalog.hero).is_not_null()
	assert_object(_catalog.weapon).is_not_null()
	assert_int(_catalog.permanent.size()).is_equal(5)
	assert_int(_catalog.equipment.size()).is_equal(12)


func test_selecting_tab_closes_equip_list() -> void:
	_model.open_equip_list(EquipmentData.Slot.HEAD)
	_model.select_tab(HubModel.Tab.UPGRADES)
	assert_int(_model.tab).is_equal(HubModel.Tab.UPGRADES)
	assert_int(_model.open_slot).is_equal(-1)


func test_stats_strip_matches_hero_base_on_new_profile() -> void:
	var stats: StatAggregator = _model.stats()
	assert_float(stats.get_stat(Stats.MAX_HP)).is_equal(float(_catalog.hero.max_hp))


func test_stats_strip_includes_equipment() -> void:
	var before: float = _model.stats().get_stat(Stats.MAX_HP)
	_own(&"body_01", 0)
	assert_bool(_model.choose_item(_catalog.equipment[&"body_01"])).is_true()
	assert_float(_model.stats().get_stat(Stats.MAX_HP)).is_not_equal(before)


func test_slot_list_shows_only_owned_items_of_that_slot_sorted() -> void:
	_own(&"boots_02", 0)
	_own(&"boots_01", 0)
	_own(&"head_01", 0)
	var ids: Array[StringName] = []
	for item: EquipmentData in _model.owned_for_slot(EquipmentData.Slot.BOOTS):
		ids.append(item.id)
	assert_array(ids).is_equal([&"boots_01", &"boots_02"])


func test_choosing_item_equips_and_closes_list() -> void:
	_own(&"head_01", 1)
	_model.open_equip_list(EquipmentData.Slot.HEAD)
	assert_bool(_model.choose_item(_catalog.equipment[&"head_01"])).is_true()
	assert_str(String(_model.equipped_in(EquipmentData.Slot.HEAD))).is_equal("head_01")
	assert_int(_model.open_slot).is_equal(-1)


func test_unowned_item_cannot_be_chosen() -> void:
	_model.open_equip_list(EquipmentData.Slot.HEAD)
	assert_bool(_model.choose_item(_catalog.equipment[&"head_01"])).is_false()
	assert_int(_model.open_slot).is_equal(EquipmentData.Slot.HEAD)


func test_clear_slot_empties_it() -> void:
	_own(&"head_01", 0)
	_model.choose_item(_catalog.equipment[&"head_01"])
	_model.clear_slot(EquipmentData.Slot.HEAD)
	assert_str(String(_model.equipped_in(EquipmentData.Slot.HEAD))).is_equal("")


func test_format_stat() -> void:
	assert_str(HubModel.format_stat(Stats.ATTACK_SPEED, 1.25)).is_equal("125%")
	assert_str(HubModel.format_stat(Stats.MAX_HP, 99.6)).is_equal("100")


func test_every_hub_label_key_is_translated() -> void:
	var keys: Array[String] = []
	for t: HubModel.Tab in HubModel.Tab.values():
		keys.append(HubModel.tab_key(t))
	for stat: StringName in HubModel.STAT_ROWS:
		keys.append(HubModel.stat_key(stat))
	for slot: EquipmentData.Slot in EquipmentData.EXPOSED_SLOTS:
		keys.append(HubModel.slot_key(slot))
	for record: String in ProfileStore.default_profile()["records"]:
		keys.append("RECORD_" + record.to_upper())
	for key: String in keys:
		assert_str(TranslationServer.translate(StringName(key))).is_not_equal(key)


func _own(id: StringName, rarity: int) -> void:
	InventoryRules.add_item(_profile, id, rarity, PackedInt32Array([0, 0, 0]))
