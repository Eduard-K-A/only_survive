# Formulas must reproduce balance_data.md.
extends GdUnitTestSuite

var _config: BalanceConfig = preload("res://resources/balance_config.tres")
var _waves: WaveTable = preload("res://resources/waves/wave_table.tres")
var _rewards: RewardTable = preload("res://resources/rewards/reward_table.tres")
var _perm: PermanentUpgradeData = preload("res://resources/upgrades/perm_starting_health.tres")


func test_xp_curve() -> void:
	assert_int(_config.xp_required(1)).is_equal(5)
	assert_int(_config.xp_required(2)).is_equal(6)  # 6.25
	assert_int(_config.xp_required(3)).is_equal(8)  # 7.81
	assert_int(_config.xp_required(10)).is_equal(37)  # 37.25


func test_permanent_cost_curve() -> void:
	assert_int(_perm.cost(0)).is_equal(20)
	assert_int(_perm.cost(1)).is_equal(60)  # 60.6 -> 60
	assert_int(_perm.cost(2)).is_equal(115)  # 116.0 -> 115


func test_score_formula() -> void:
	assert_int(_config.score(10, 2, 90, 15)).is_equal(100 + 200 + 180 + 75)


func test_spawn_interval_decays_and_clamps() -> void:
	assert_float(_waves.spawn_interval(1)).is_equal_approx(1.0, 0.0001)
	assert_float(_waves.spawn_interval(2)).is_equal_approx(0.92, 0.0001)
	assert_float(_waves.spawn_interval(100)).is_equal_approx(0.25, 0.0001)


func test_batch_size_bands() -> void:
	assert_int(_waves.batch(1)).is_equal(1)
	assert_int(_waves.batch(3)).is_equal(1)
	assert_int(_waves.batch(4)).is_equal(2)
	assert_int(_waves.batch(7)).is_equal(3)
	assert_int(_waves.batch(50)).is_equal(3)


func test_live_cap_grows_and_clamps() -> void:
	assert_int(_waves.live_cap(1)).is_equal(40)
	assert_int(_waves.live_cap(5)).is_equal(80)
	assert_int(_waves.live_cap(20)).is_equal(150)


func test_scaling() -> void:
	assert_float(_waves.hp_multiplier(1)).is_equal_approx(1.0, 0.0001)
	assert_float(_waves.hp_multiplier(6)).is_equal_approx(1.6, 0.0001)
	assert_float(_waves.damage_multiplier(6)).is_equal_approx(1.4, 0.0001)


func test_elite_chance() -> void:
	assert_float(_waves.elite_chance(3)).is_equal(0.0)
	assert_float(_waves.elite_chance(4)).is_equal_approx(0.02, 0.0001)
	assert_float(_waves.elite_chance(6)).is_equal_approx(0.04, 0.0001)
	assert_float(_waves.elite_chance(40)).is_equal_approx(0.10, 0.0001)


func test_mix_bands() -> void:
	assert_float(_waves.mix(1)[&"chaser"]).is_equal(100.0)
	assert_float(_waves.mix(2)[&"runner"]).is_equal(0.0)
	assert_float(_waves.mix(3)[&"runner"]).is_equal(20.0)
	assert_float(_waves.mix(5)[&"tank"]).is_equal(15.0)
	assert_float(_waves.mix(12)[&"tank"]).is_equal(20.0)


func test_wave_diamonds_every_third_wave() -> void:
	assert_int(_rewards.diamonds_for_wave(1)).is_equal(0)
	assert_int(_rewards.diamonds_for_wave(3)).is_equal(1)
	assert_int(_rewards.diamonds_for_wave(6)).is_equal(1)
