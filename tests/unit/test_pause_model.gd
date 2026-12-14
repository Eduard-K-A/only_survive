# Pause overlay rules (roadmap 4.10, D-022, D-023, D-026, acceptance §C "pause during level-up").
extends GdUnitTestSuite

const CONFIG: BalanceConfig = preload("res://resources/balance_config.tres")
const SALVAGE: PackedInt32Array = [5, 15, 40]

var _profile: Dictionary
var _settle_calls: int


func before_test() -> void:
	_profile = ProfileStore.default_profile()
	_settle_calls = 0


func _machine() -> RunStateMachine:
	var m: RunStateMachine = RunStateMachine.new(CONFIG)
	m.start()
	return m


func _summary() -> RunSummary:
	var s: RunSummary = RunSummary.new()
	s.run_id = "run-1"
	s.wave_reached = 3
	s.survival_s = 95
	s.kills = 40
	s.coins = 30
	s.diamonds = 1
	s.item_ids = [&"helmet_basic"]
	s.upgrade_ids = [&"armor", &"magnet", &"armor"]
	return s


## Stands in for Economy.settle_run: real Settlement rules on an in-memory profile.
func _model(machine: RunStateMachine) -> PauseModel:
	var wallet: RunWallet = RunWallet.new("run-1")
	wallet.add_coins(30)
	var settle: Callable = func(summary: RunSummary) -> Settlement.Result:
		_settle_calls += 1
		return Settlement.settle(_profile, wallet, SALVAGE, summary)
	return PauseModel.new(machine, settle)


func test_open_freezes_and_resume_unfreezes() -> void:
	var m: RunStateMachine = _machine()
	var model: PauseModel = _model(m)
	model.open(_summary())
	assert_int(model.view).is_equal(PauseModel.View.MENU)
	assert_bool(m.is_simulation_frozen()).is_true()
	m.tick(10.0)
	assert_float(m.wave_active_time_s).is_equal(0.0)
	model.resume()
	assert_int(model.view).is_equal(PauseModel.View.CLOSED)
	assert_bool(m.is_simulation_frozen()).is_false()


func test_pause_during_level_up_keeps_run_frozen_after_resume() -> void:
	var m: RunStateMachine = _machine()
	m.set_level_up_open(true)
	var model: PauseModel = _model(m)
	model.open(_summary())
	model.resume()
	# Level-up is still open: the run stays frozen until a card is picked.
	assert_bool(m.is_simulation_frozen()).is_true()
	m.set_level_up_open(false)
	assert_bool(m.is_simulation_frozen()).is_false()


func test_pause_during_level_up_keeps_same_choices() -> void:
	# The pause overlay never re-rolls: choices held by the level-up screen are untouched.
	var m: RunStateMachine = _machine()
	m.set_level_up_open(true)
	var choices: Array[StringName] = [&"armor", &"magnet", &"vitality"]
	var before: Array[StringName] = choices.duplicate()
	var model: PauseModel = _model(m)
	model.open(_summary())
	model.ask_restart()
	model.cancel()
	model.resume()
	assert_array(choices).is_equal(before)


func test_restart_and_return_need_confirmation() -> void:
	var model: PauseModel = _model(_machine())
	model.open(_summary())
	model.ask_restart()
	assert_int(model.view).is_equal(PauseModel.View.CONFIRM_RESTART)
	model.cancel()
	assert_int(model.view).is_equal(PauseModel.View.MENU)
	model.ask_return()
	assert_int(model.view).is_equal(PauseModel.View.CONFIRM_RETURN)
	model.cancel()
	assert_int(_settle_calls).is_equal(0)
	assert_int(_profile["wallet"]["coins"]).is_equal(0)


func test_confirm_return_settles_once_and_signals() -> void:
	var model: PauseModel = _model(_machine())
	var ended: Array[PauseModel.View] = []
	model.run_exit_confirmed.connect(func(choice: PauseModel.View) -> void: ended.append(choice))
	model.open(_summary())
	model.ask_return()
	var result: Settlement.Result = model.confirm()
	assert_bool(result.settled).is_true()
	assert_int(_profile["wallet"]["coins"]).is_equal(30)
	assert_array(ended).is_equal([PauseModel.View.CONFIRM_RETURN])
	# A double tap after the overlay closed does nothing.
	assert_object(model.confirm()).is_null()
	assert_int(_settle_calls).is_equal(1)


func test_confirm_restart_settles_first() -> void:
	var model: PauseModel = _model(_machine())
	model.open(_summary())
	model.ask_restart()
	assert_bool(model.confirm().settled).is_true()
	assert_int(_profile["wallet"]["coins"]).is_equal(30)


func test_confirm_without_question_does_nothing() -> void:
	var model: PauseModel = _model(_machine())
	model.open(_summary())
	assert_object(model.confirm()).is_null()
	assert_int(_settle_calls).is_equal(0)


func test_summary_rows_and_upgrade_counts() -> void:
	var model: PauseModel = _model(_machine())
	model.open(_summary())
	var rows: Array[Array] = model.summary_rows()
	(
		assert_array(rows)
		. is_equal(
			[
				["UI_WAVE", "3"],
				["UI_TIME", "1:35"],
				["UI_KILLS", "40"],
				["UI_COINS", "30"],
				["UI_DIAMONDS", "1"],
				["UI_ITEMS", "1"],
			]
		)
	)
	var counts: Dictionary[StringName, int] = model.upgrade_counts()
	assert_int(counts[&"armor"]).is_equal(2)
	assert_int(counts[&"magnet"]).is_equal(1)
	assert_array(counts.keys()).is_equal([&"armor", &"magnet"])


func test_upgrade_name_key_matches_data() -> void:
	for file: String in DirAccess.get_files_at("res://resources/upgrades/"):
		if not file.begins_with("upg_") or not file.ends_with(".tres"):
			continue
		var data: UpgradeData = load("res://resources/upgrades/" + file) as UpgradeData
		assert_str(PauseModel.upgrade_name_key(data.id)).is_equal(data.name_key)
