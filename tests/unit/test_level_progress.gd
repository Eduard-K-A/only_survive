# XP and queued level-ups (GDD §6.1-6.2): several level-ups from one pickup are queued.
extends GdUnitTestSuite

var _config: BalanceConfig
var _levels: LevelProgress


func before_test() -> void:
	_config = BalanceConfig.new()
	_config.xp_base = 5.0
	_config.xp_growth = 1.25
	_levels = LevelProgress.new(_config)


func test_starts_at_level_one() -> void:
	assert_int(_levels.level).is_equal(1)
	assert_int(_levels.xp).is_equal(0)
	assert_int(_levels.xp_required()).is_equal(5)


func test_level_up_at_threshold_keeps_overflow() -> void:
	var gained: int = _levels.add_xp(7)
	assert_int(gained).is_equal(1)
	assert_int(_levels.level).is_equal(2)
	assert_int(_levels.xp).is_equal(2)
	assert_int(_levels.pending_level_ups).is_equal(1)


func test_big_gain_queues_several_level_ups() -> void:
	var gained: int = _levels.add_xp(5 + 6 + 8)  # levels 1, 2 and 3 exactly
	assert_int(gained).is_equal(3)
	assert_int(_levels.level).is_equal(4)
	assert_int(_levels.xp).is_equal(0)
	assert_int(_levels.pending_level_ups).is_equal(3)


func test_consume_pending() -> void:
	_levels.add_xp(11)
	assert_bool(_levels.consume_level_up()).is_true()
	assert_bool(_levels.consume_level_up()).is_true()
	assert_bool(_levels.consume_level_up()).is_false()


func test_xp_multiplier_rounds_down() -> void:
	_levels.add_xp(3, 1.5)  # 4.5 -> 4
	assert_int(_levels.xp).is_equal(4)


func test_ignores_non_positive_xp() -> void:
	assert_int(_levels.add_xp(0)).is_equal(0)
	assert_int(_levels.add_xp(-5)).is_equal(0)
	assert_int(_levels.xp).is_equal(0)
