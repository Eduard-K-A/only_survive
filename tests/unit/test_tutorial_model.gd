# First-run tutorial steps (roadmap 6.5): MOVE -> COLLECT -> PICK -> DONE on real actions.
extends GdUnitTestSuite

const BALANCE: BalanceConfig = preload("res://resources/balance_config.tres")


func _model(done: bool = false) -> TutorialModel:
	return TutorialModel.new(BALANCE, done)


func test_steps_advance_on_actions() -> void:
	var t: TutorialModel = _model()
	assert_int(t.step).is_equal(TutorialModel.Step.MOVE)
	assert_str(t.hint_key()).is_equal("UI_TUT_MOVE")
	t.tick_move(BALANCE.tutorial_move_s * 0.5, true)
	t.tick_move(BALANCE.tutorial_move_s, false)
	assert_int(t.step).is_equal(TutorialModel.Step.MOVE)
	t.tick_move(BALANCE.tutorial_move_s * 0.5, true)
	assert_int(t.step).is_equal(TutorialModel.Step.COLLECT)
	t.on_xp_collected()
	assert_int(t.step).is_equal(TutorialModel.Step.PICK)
	var done: Array[bool] = [false]
	t.finished.connect(func() -> void: done[0] = true)
	t.on_upgrade_picked()
	assert_int(t.step).is_equal(TutorialModel.Step.DONE)
	assert_bool(done[0]).is_true()
	assert_bool(t.is_active()).is_false()


func test_steps_done_early_still_count() -> void:
	var t: TutorialModel = _model()
	t.on_xp_collected()
	assert_int(t.step).is_equal(TutorialModel.Step.MOVE)
	t.tick_move(BALANCE.tutorial_move_s, true)
	assert_int(t.step).is_equal(TutorialModel.Step.PICK)


func test_spawns_slow_until_first_xp() -> void:
	var t: TutorialModel = _model()
	assert_float(t.spawn_time_scale()).is_equal_approx(
		1.0 / BALANCE.tutorial_spawn_interval_mult, 0.0001
	)
	t.on_xp_collected()
	assert_float(t.spawn_time_scale()).is_equal(1.0)


func test_skip_finishes_once() -> void:
	var t: TutorialModel = _model()
	var count: Array[int] = [0]
	t.finished.connect(func() -> void: count[0] += 1)
	t.skip()
	t.skip()
	t.on_upgrade_picked()
	assert_int(count[0]).is_equal(1)
	assert_float(t.spawn_time_scale()).is_equal(1.0)


func test_already_done_is_inactive() -> void:
	var t: TutorialModel = _model(true)
	assert_bool(t.is_active()).is_false()
	assert_str(t.hint_key()).is_equal("")
	assert_float(t.spawn_time_scale()).is_equal(1.0)
