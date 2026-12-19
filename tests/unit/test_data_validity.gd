# Every .tres under res://resources must load, be a known data class and pass validate().
extends GdUnitTestSuite

const DATA_ROOT: String = "res://resources"


func _collect(dir_path: String, out: PackedStringArray) -> void:
	var dir: DirAccess = DirAccess.open(dir_path)
	assert_object(dir).is_not_null()
	for sub: String in dir.get_directories():
		_collect(dir_path.path_join(sub), out)
	for file: String in dir.get_files():
		if file.ends_with(".tres"):
			out.append(dir_path.path_join(file))


func _all_paths() -> PackedStringArray:
	var paths: PackedStringArray = []
	_collect(DATA_ROOT, paths)
	# Animation frames (SpriteFrames) are art data, not tunable data classes.
	var data: PackedStringArray = []
	for path: String in paths:
		if not (load(path) is SpriteFrames):
			data.append(path)
	return data


func test_every_resource_loads_and_validates() -> void:
	var paths: PackedStringArray = _all_paths()
	assert_int(paths.size()).is_greater(0)
	for path: String in paths:
		var res: Resource = load(path)
		assert_object(res).override_failure_message("failed to load %s" % path).is_not_null()
		(
			assert_bool(res.has_method("validate"))
			. override_failure_message("%s has no validate()" % path)
			. is_true()
		)
		var errors: PackedStringArray = res.call("validate")
		assert_array(errors).override_failure_message("%s: %s" % [path, errors]).is_empty()


func test_mvp_content_counts() -> void:
	var counts: Dictionary[String, int] = {}
	for path: String in _all_paths():
		var res: Resource = load(path)
		var key: String = res.get_script().get_global_name()
		counts[key] = counts.get(key, 0) + 1
	assert_int(counts.get("HeroData", 0)).is_equal(1)
	assert_int(counts.get("WeaponData", 0)).is_equal(1)
	assert_int(counts.get("EnemyData", 0)).is_equal(5)  # 3 + elite knight (D-078) + Boss (D-079)
	assert_int(counts.get("BiomeData", 0)).is_equal(4)
	assert_int(counts.get("UpgradeData", 0)).is_equal(9)  # 8 + fallback
	assert_int(counts.get("PermanentUpgradeData", 0)).is_equal(5)
	assert_int(counts.get("EquipmentData", 0)).is_equal(12)
	assert_int(counts.get("WaveTable", 0)).is_equal(1)
	assert_int(counts.get("RewardTable", 0)).is_equal(1)
	assert_int(counts.get("BalanceConfig", 0)).is_equal(1)
	assert_int(counts.get("ControlsConfig", 0)).is_equal(1)


func test_equipment_has_three_items_per_exposed_slot() -> void:
	var per_slot: Dictionary[int, int] = {}
	for path: String in _all_paths():
		var res: Resource = load(path)
		if res is EquipmentData:
			var item: EquipmentData = res
			per_slot[item.slot] = per_slot.get(item.slot, 0) + 1
	for slot: EquipmentData.Slot in EquipmentData.EXPOSED_SLOTS:
		assert_int(per_slot.get(slot, 0)).is_equal(3)


func test_every_equipment_item_has_an_icon() -> void:
	for path: String in _all_paths():
		var res: Resource = load(path)
		if res is EquipmentData:
			assert_object((res as EquipmentData).icon).override_failure_message(path).is_not_null()
