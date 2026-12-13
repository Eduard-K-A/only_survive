# Score formula and records: bests only go up, lifetime totals add, never counted twice.
extends GdUnitTestSuite

const SALVAGE: PackedInt32Array = [5, 15, 40]

var _config: BalanceConfig = preload("res://resources/balance_config.tres")


func _summary(wave: int, seconds: int, kills: int, coins: int) -> RunSummary:
	var s: RunSummary = RunSummary.new()
	s.wave_reached = wave
	s.waves_completed = wave - 1
	s.survival_s = seconds
	s.kills = kills
	s.coins = coins
	s.compute_score(_config)
	return s


func test_score_uses_formula() -> void:
	var s: RunSummary = _summary(4, 150, 60, 30)
	assert_int(s.score).is_equal(60 * 10 + 3 * 100 + 150 * 2 + 30 * 5)


func test_first_run_sets_all_bests() -> void:
	var profile: Dictionary = ProfileStore.default_profile()
	var bests: RunRecords.NewBests = RunRecords.apply(profile, _summary(5, 200, 80, 40))
	assert_bool(bests.wave and bests.time and bests.score).is_true()
	assert_int(profile["records"]["best_wave"]).is_equal(5)
	assert_int(profile["records"]["total_runs"]).is_equal(1)
	assert_int(profile["records"]["total_kills"]).is_equal(80)


func test_worse_run_keeps_bests_but_adds_totals() -> void:
	var profile: Dictionary = ProfileStore.default_profile()
	RunRecords.apply(profile, _summary(5, 200, 80, 40))
	var bests: RunRecords.NewBests = RunRecords.apply(profile, _summary(2, 60, 10, 5))
	assert_bool(bests.wave or bests.time or bests.score).is_false()
	assert_int(profile["records"]["best_wave"]).is_equal(5)
	assert_int(profile["records"]["total_runs"]).is_equal(2)
	assert_int(profile["records"]["total_kills"]).is_equal(90)


func test_records_update_once_through_settlement() -> void:
	var profile: Dictionary = ProfileStore.default_profile()
	var wallet: RunWallet = RunWallet.new("run-1")
	var summary: RunSummary = _summary(3, 100, 20, 10)
	var first: Settlement.Result = Settlement.settle(profile, wallet, SALVAGE, summary)
	Settlement.settle(profile, wallet, SALVAGE, summary)
	assert_object(first.new_bests).is_not_null()
	assert_int(profile["records"]["total_runs"]).is_equal(1)
	assert_int(profile["records"]["total_kills"]).is_equal(20)


func test_settle_without_summary_leaves_records() -> void:
	var profile: Dictionary = ProfileStore.default_profile()
	var r: Settlement.Result = Settlement.settle(profile, RunWallet.new("run-2"), SALVAGE)
	assert_object(r.new_bests).is_null()
	assert_int(profile["records"]["total_runs"]).is_equal(0)
