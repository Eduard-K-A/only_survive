# Save safety (D-040, acceptance §D): atomic write + .bak, corrupt/negative/future files rejected,
# missing keys defaulted, migrations applied in order.
extends GdUnitTestSuite

const DIR: String = "user://test_profile_store"
const PATH: String = DIR + "/profile.json"


func before_test() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	for suffix: String in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(PATH + suffix):
			DirAccess.remove_absolute(PATH + suffix)


func _write_raw(path: String, text: String) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _store() -> ProfileStore:
	return ProfileStore.new(PATH)


func test_missing_file_gives_defaults() -> void:
	var store: ProfileStore = _store()
	var data: Dictionary = store.load_profile()
	assert_int(store.last_source).is_equal(ProfileStore.Source.DEFAULTS)
	assert_int(data["wallet"]["coins"]).is_equal(0)
	assert_int(data["schema_version"]).is_equal(1)


func test_round_trip_keeps_values_and_int_types() -> void:
	var store: ProfileStore = _store()
	var data: Dictionary = ProfileStore.default_profile()
	data["wallet"]["coins"] = 123
	data["equipment"]["owned"]["boots_01"] = 2
	data["records"]["best_wave"] = 7
	assert_int(store.save_profile(data)).is_equal(OK)
	var loaded: Dictionary = _store().load_profile()
	assert_int(loaded["wallet"]["coins"]).is_equal(123)
	assert_bool(loaded["wallet"]["coins"] is int).is_true()
	assert_int(loaded["equipment"]["owned"]["boots_01"]).is_equal(2)
	assert_int(loaded["records"]["best_wave"]).is_equal(7)


func test_save_keeps_previous_file_as_backup_and_leaves_no_tmp() -> void:
	var store: ProfileStore = _store()
	var first: Dictionary = ProfileStore.default_profile()
	first["wallet"]["coins"] = 1
	store.save_profile(first)
	var second: Dictionary = ProfileStore.default_profile()
	second["wallet"]["coins"] = 2
	store.save_profile(second)
	assert_bool(FileAccess.file_exists(PATH + ".tmp")).is_false()
	var bak: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PATH + ".bak"))
	assert_int(int(bak["wallet"]["coins"])).is_equal(1)


func test_corrupt_file_falls_back_to_backup() -> void:
	var store: ProfileStore = _store()
	var good: Dictionary = ProfileStore.default_profile()
	good["wallet"]["coins"] = 50
	store.save_profile(good)
	store.save_profile(good)  # now .bak also holds 50
	_write_raw(PATH, "{ this is not json")
	var loaded: Dictionary = store.load_profile()
	assert_int(store.last_source).is_equal(ProfileStore.Source.BACKUP)
	assert_int(loaded["wallet"]["coins"]).is_equal(50)


func test_corrupt_file_and_backup_give_defaults_without_crash() -> void:
	_write_raw(PATH, "garbage")
	_write_raw(PATH + ".bak", "[]")
	var store: ProfileStore = _store()
	var loaded: Dictionary = store.load_profile()
	assert_int(store.last_source).is_equal(ProfileStore.Source.DEFAULTS)
	assert_int(loaded["wallet"]["coins"]).is_equal(0)


func test_negative_currency_is_rejected() -> void:
	_write_raw(PATH, '{"schema_version": 1, "wallet": {"coins": -5, "diamonds": 0}}')
	var store: ProfileStore = _store()
	store.load_profile()
	assert_int(store.last_source).is_equal(ProfileStore.Source.DEFAULTS)


func test_newer_schema_is_not_trusted() -> void:
	_write_raw(PATH, '{"schema_version": 99, "wallet": {"coins": 5, "diamonds": 0}}')
	var store: ProfileStore = _store()
	store.load_profile()
	assert_int(store.last_source).is_equal(ProfileStore.Source.DEFAULTS)


func test_missing_keys_are_filled_from_defaults() -> void:
	_write_raw(PATH, '{"schema_version": 1, "wallet": {"coins": 9, "diamonds": 1}}')
	var loaded: Dictionary = _store().load_profile()
	assert_int(loaded["wallet"]["coins"]).is_equal(9)
	assert_str(loaded["last_settled_run_id"]).is_equal("")
	assert_bool(loaded["settings"]["vibration"]).is_true()
	assert_str(loaded["equipment"]["equipped"]["boots"]).is_equal("")


func _double_coins(d: Dictionary) -> Dictionary:
	d["wallet"]["coins"] = int(d["wallet"]["coins"]) * 2
	return d


func _add_one_coin(d: Dictionary) -> Dictionary:
	d["wallet"]["coins"] = int(d["wallet"]["coins"]) + 1
	return d


func test_migrations_run_in_order() -> void:
	# Simulates a future schema 3 with two migrations, using a v1 file on disk.
	_write_raw(PATH, '{"schema_version": 1, "wallet": {"coins": 10, "diamonds": 0}}')
	var migrations: Dictionary[int, Callable] = {1: _double_coins, 2: _add_one_coin}
	var store: ProfileStore = ProfileStore.new(PATH, 3, migrations)
	var loaded: Dictionary = store.load_profile()
	assert_int(store.last_source).is_equal(ProfileStore.Source.FILE)
	assert_int(loaded["wallet"]["coins"]).is_equal(21)  # (10 x 2) + 1: order matters
	assert_int(loaded["schema_version"]).is_equal(3)


func test_missing_migration_step_is_not_trusted() -> void:
	_write_raw(PATH, '{"schema_version": 1, "wallet": {"coins": 10, "diamonds": 0}}')
	var store: ProfileStore = ProfileStore.new(PATH, 2, {})
	store.load_profile()
	assert_int(store.last_source).is_equal(ProfileStore.Source.DEFAULTS)


func test_old_save_without_tutorial_flag() -> void:
	var store: ProfileStore = _store()
	var veteran: Dictionary = ProfileStore.default_profile()
	veteran.erase("tutorial_done")
	veteran["records"]["total_runs"] = 3
	assert_int(store.save_profile(veteran)).is_equal(OK)
	assert_bool(bool(store.load_profile()["tutorial_done"])).is_true()
	var fresh: Dictionary = ProfileStore.default_profile()
	fresh.erase("tutorial_done")
	assert_int(store.save_profile(fresh)).is_equal(OK)
	assert_bool(bool(store.load_profile()["tutorial_done"])).is_false()
