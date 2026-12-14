# Results model (roadmap 4.5): score parts add up to the total, best flags, rewards.
extends GdUnitTestSuite

const BALANCE: BalanceConfig = preload("res://resources/balance_config.tres")


func _summary() -> RunSummary:
	var s: RunSummary = RunSummary.new()
	s.kills = 40
	s.waves_completed = 2
	s.survival_s = 100
	s.coins = 30
	s.diamonds = 1
	s.item_ids = [&"a"]
	s.compute_score(BALANCE)
	return s


func test_score_parts_add_up_to_total() -> void:
	var m: ResultsModel = ResultsModel.new(_summary(), null, BALANCE)
	var sum: int = 0
	for row: Array in m.score_rows():
		sum += int(row[2])
	assert_int(sum).is_equal(m.total())
	assert_int(m.total()).is_equal(40 * 10 + 2 * 100 + 100 * 2 + 30 * 5)


func test_best_flags_follow_the_settlement() -> void:
	var r: Settlement.Result = Settlement.Result.new()
	r.new_bests = RunRecords.NewBests.new()
	r.new_bests.score = true
	var m: ResultsModel = ResultsModel.new(_summary(), r, BALANCE)
	assert_bool(m.is_new_best_score()).is_true()
	assert_bool(m.is_new_best_wave()).is_false()
	assert_bool(ResultsModel.new(_summary(), null, BALANCE).is_new_best_score()).is_false()


func test_rewards() -> void:
	var m: ResultsModel = ResultsModel.new(_summary(), null, BALANCE)
	assert_array(m.reward_rows()).is_equal([["UI_COINS", 30], ["UI_DIAMONDS", 1], ["UI_ITEMS", 1]])


func test_salvage_coins_from_settlement() -> void:
	var r: Settlement.Result = Settlement.Result.new()
	r.salvage_coins = 15
	assert_int(ResultsModel.new(_summary(), r, BALANCE).salvage_coins()).is_equal(15)
	assert_int(ResultsModel.new(_summary(), null, BALANCE).salvage_coins()).is_equal(0)
