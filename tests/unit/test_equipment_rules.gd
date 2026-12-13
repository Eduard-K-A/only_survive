# Equip / unequip / Hub stats (equipment_spec.md tests).
extends GdUnitTestSuite

var _hero: HeroData = preload("res://resources/heroes/hero_default.tres")
var _weapon: WeaponData = preload("res://resources/weapons/weapon_default.tres")
var _catalog: Dictionary[StringName, EquipmentData] = {}


func before_test() -> void:
	_catalog.clear()
	var dir: DirAccess = DirAccess.open("res://resources/equipment")
	for file: String in dir.get_files():
		if file.ends_with(".tres"):
			var item: EquipmentData = load("res://resources/equipment/" + file)
			_catalog[item.id] = item


func _hub(profile: Dictionary) -> StatAggregator:
	var none: Array[PermanentUpgradeData] = []
	return HubStats.build(_hero, _weapon, profile, none, _catalog)


func test_cannot_equip_unowned_item() -> void:
	var p: Dictionary = ProfileStore.default_profile()
	assert_bool(EquipmentRules.equip(p, _catalog[&"boots_01"])).is_false()
	assert_str(p["equipment"]["equipped"]["boots"]).is_equal("")


func test_equip_changes_hub_stats_and_unequip_restores() -> void:
	var p: Dictionary = ProfileStore.default_profile()
	p["equipment"]["owned"]["boots_01"] = 0  # common: +3% move, +5% pickup
	var base_speed: float = _hub(p).get_stat(Stats.MOVE_SPEED)
	assert_bool(EquipmentRules.equip(p, _catalog[&"boots_01"])).is_true()
	var hub: StatAggregator = _hub(p)
	assert_float(hub.get_stat(Stats.MOVE_SPEED)).is_equal_approx(base_speed * 1.03, 0.001)
	assert_float(hub.get_stat(Stats.PICKUP_RADIUS)).is_equal_approx(60.0 * 1.05, 0.001)
	EquipmentRules.unequip(p, EquipmentData.Slot.BOOTS)
	assert_float(_hub(p).get_stat(Stats.MOVE_SPEED)).is_equal_approx(base_speed, 0.001)


func test_owned_rarity_sets_the_value() -> void:
	var p: Dictionary = ProfileStore.default_profile()
	p["equipment"]["owned"]["head_01"] = 2  # epic: +35 HP
	EquipmentRules.equip(p, _catalog[&"head_01"])
	assert_float(_hub(p).get_stat(Stats.MAX_HP)).is_equal(135.0)


func test_one_item_per_slot() -> void:
	var p: Dictionary = ProfileStore.default_profile()
	p["equipment"]["owned"]["head_01"] = 0
	p["equipment"]["owned"]["head_02"] = 0
	EquipmentRules.equip(p, _catalog[&"head_01"])
	EquipmentRules.equip(p, _catalog[&"head_02"])
	assert_str(p["equipment"]["equipped"]["head"]).is_equal("head_02")
	assert_float(_hub(p).get_stat(Stats.MAX_HP)).is_equal(110.0)


func test_unknown_equipped_item_is_skipped() -> void:
	var p: Dictionary = ProfileStore.default_profile()
	p["equipment"]["owned"]["removed_item"] = 1
	p["equipment"]["equipped"]["weapon"] = "removed_item"
	assert_float(_hub(p).get_stat(Stats.ATK)).is_equal(10.0)


func test_equipped_state_survives_save_round_trip() -> void:
	var path: String = "user://test_equipment/profile.json"
	DirAccess.make_dir_recursive_absolute("user://test_equipment")
	var store: ProfileStore = ProfileStore.new(path)
	var p: Dictionary = ProfileStore.default_profile()
	p["equipment"]["owned"]["body_02"] = 1
	EquipmentRules.equip(p, _catalog[&"body_02"])
	store.save_profile(p)
	var loaded: Dictionary = ProfileStore.new(path).load_profile()
	assert_str(loaded["equipment"]["equipped"]["body"]).is_equal("body_02")
	assert_float(_hub(loaded).get_stat(Stats.DEF)).is_equal(2.0)
