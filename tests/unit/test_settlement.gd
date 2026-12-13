# Settlement (acceptance §D): banks exactly once across every exit path, restarts and app kills.
extends GdUnitTestSuite

const DIR: String = "user://test_settlement"
const PATH: String = DIR + "/profile.json"
const SALVAGE: PackedInt32Array = [5, 15, 40]


func before_test() -> void:
	DirAccess.make_dir_recursive_absolute(DIR)
	for suffix: String in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(PATH + suffix):
			DirAccess.remove_absolute(PATH + suffix)


func _wallet(run_id: String, coins: int, diamonds: int) -> RunWallet:
	var w: RunWallet = RunWallet.new(run_id)
	w.add_coins(coins)
	w.add_diamonds(diamonds)
	return w


func test_banks_coins_and_diamonds() -> void:
	var profile: Dictionary = ProfileStore.default_profile()
	var r: Settlement.Result = Settlement.settle(profile, _wallet("run-1", 40, 2), SALVAGE)
	assert_bool(r.settled).is_true()
	assert_int(profile["wallet"]["coins"]).is_equal(40)
	assert_int(profile["wallet"]["diamonds"]).is_equal(2)
	assert_str(profile["last_settled_run_id"]).is_equal("run-1")


func test_same_run_twice_is_a_no_op() -> void:
	var profile: Dictionary = ProfileStore.default_profile()
	var wallet: RunWallet = _wallet("run-1", 40, 2)
	Settlement.settle(profile, wallet, SALVAGE)
	var again: Settlement.Result = Settlement.settle(profile, wallet, SALVAGE)
	assert_bool(again.settled).is_false()
	assert_int(profile["wallet"]["coins"]).is_equal(40)
	assert_int(profile["wallet"]["diamonds"]).is_equal(2)


func test_idempotent_across_save_and_reload() -> void:
	# Results -> Bank -> app restart -> Results shown again must not pay twice.
	var store: ProfileStore = ProfileStore.new(PATH)
	var profile: Dictionary = store.load_profile()
	var wallet: RunWallet = _wallet("run-7", 25, 1)
	Settlement.settle(profile, wallet, SALVAGE)
	store.save_profile(profile)
	var reloaded: Dictionary = ProfileStore.new(PATH).load_profile()
	assert_bool(Settlement.settle(reloaded, wallet, SALVAGE).settled).is_false()
	assert_int(reloaded["wallet"]["coins"]).is_equal(25)


func test_different_runs_both_bank() -> void:
	var profile: Dictionary = ProfileStore.default_profile()
	Settlement.settle(profile, _wallet("run-1", 10, 0), SALVAGE)
	Settlement.settle(profile, _wallet("run-2", 15, 1), SALVAGE)
	assert_int(profile["wallet"]["coins"]).is_equal(25)
	assert_int(profile["wallet"]["diamonds"]).is_equal(1)


func test_refuses_wallet_without_run_id() -> void:
	var profile: Dictionary = ProfileStore.default_profile()
	assert_bool(Settlement.settle(profile, _wallet("", 99, 9), SALVAGE).settled).is_false()
	assert_int(profile["wallet"]["coins"]).is_equal(0)


func test_items_added_upgraded_and_salvaged() -> void:
	var profile: Dictionary = ProfileStore.default_profile()
	var w: RunWallet = RunWallet.new("run-1")
	w.add_item(&"boots_01", 0)  # new -> added
	w.add_item(&"boots_01", 0)  # same rarity -> salvage 5
	w.add_item(&"boots_01", 2)  # higher -> upgraded to epic
	w.add_item(&"boots_01", 1)  # lower -> salvage 15
	var r: Settlement.Result = Settlement.settle(profile, w, SALVAGE)
	assert_int(r.items_added).is_equal(1)
	assert_int(r.items_upgraded).is_equal(1)
	assert_int(r.items_salvaged).is_equal(2)
	assert_int(r.salvage_coins).is_equal(20)
	assert_int(profile["equipment"]["owned"]["boots_01"]).is_equal(2)
	assert_int(profile["wallet"]["coins"]).is_equal(20)


func test_kill_before_bank_recovers_pending_run_once() -> void:
	# Wave clear writes a snapshot; the app is killed before Results; next launch recovers it.
	var store: ProfileStore = ProfileStore.new(PATH)
	var profile: Dictionary = store.load_profile()
	var wallet: RunWallet = _wallet("run-9", 30, 1)
	profile["pending_run"] = wallet.to_snapshot()
	store.save_profile(profile)
	# -- app killed here --
	var after_kill: Dictionary = ProfileStore.new(PATH).load_profile()
	var r: Settlement.Result = Settlement.recover_pending(after_kill, SALVAGE)
	assert_bool(r.settled).is_true()
	assert_int(after_kill["wallet"]["coins"]).is_equal(30)
	assert_object(after_kill["pending_run"]).is_null()
	# Recovering again (e.g. a second launch before saving) must not pay twice.
	assert_bool(Settlement.recover_pending(after_kill, SALVAGE).settled).is_false()
	assert_int(after_kill["wallet"]["coins"]).is_equal(30)


func test_kill_after_bank_does_not_double_pay_stale_snapshot() -> void:
	# Settled and saved, but a stale snapshot of the same run is still in the profile.
	var profile: Dictionary = ProfileStore.default_profile()
	var wallet: RunWallet = _wallet("run-3", 12, 0)
	Settlement.settle(profile, wallet, SALVAGE)
	profile["pending_run"] = wallet.to_snapshot()
	assert_bool(Settlement.recover_pending(profile, SALVAGE).settled).is_false()
	assert_int(profile["wallet"]["coins"]).is_equal(12)
	assert_object(profile["pending_run"]).is_null()


func test_settle_clears_matching_pending_snapshot() -> void:
	var profile: Dictionary = ProfileStore.default_profile()
	var wallet: RunWallet = _wallet("run-4", 5, 0)
	profile["pending_run"] = wallet.to_snapshot()
	Settlement.settle(profile, wallet, SALVAGE)
	assert_object(profile["pending_run"]).is_null()


func test_snapshot_round_trip_through_json() -> void:
	var w: RunWallet = _wallet("run-5", 7, 2)
	w.add_item(&"head_02", 1)
	var json: String = JSON.stringify(w.to_snapshot())
	var back: RunWallet = RunWallet.from_snapshot(JSON.parse_string(json))
	assert_str(back.run_id).is_equal("run-5")
	assert_int(back.coins).is_equal(7)
	assert_int(back.diamonds).is_equal(2)
	assert_int(back.items.size()).is_equal(1)
	assert_int(int(back.items[0]["rarity"])).is_equal(1)


func test_wallet_ignores_negative_amounts() -> void:
	var w: RunWallet = _wallet("run-6", -5, -1)
	assert_int(w.coins).is_equal(0)
	assert_int(w.diamonds).is_equal(0)
