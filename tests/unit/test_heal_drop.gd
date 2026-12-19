# Healing pickup drop rules (D-067, balance_data.md "Healing pickup").
extends GdUnitTestSuite

const CONFIG: BalanceConfig = preload("res://resources/balance_config.tres")


func _roller(rng_seed: int) -> DropRoller:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = rng_seed
	var none: Array[EquipmentData] = []
	return DropRoller.new(preload("res://resources/rewards/reward_table.tres"), none, rng)


func _rate(stats: EnemyStats, hp_ratio: float, on_ground: int) -> float:
	var roller: DropRoller = _roller(11)
	var hits: int = 0
	for i: int in 20000:
		if roller.roll_heal(stats, CONFIG, hp_ratio, on_ground):
			hits += 1
	return hits / 20000.0


func test_chance_by_enemy_kind() -> void:
	var common: EnemyStats = EnemyStats.new()
	var elite: EnemyStats = EnemyStats.new()
	elite.is_elite = true
	var boss: EnemyStats = EnemyStats.new()
	boss.boss = BossData.new()
	assert_float(_rate(common, 0.5, 0)).is_equal_approx(CONFIG.heal_chance_common, 0.004)
	assert_float(_rate(elite, 0.5, 0)).is_equal_approx(CONFIG.heal_chance_elite, 0.015)
	assert_float(_rate(boss, 0.5, 0)).is_equal(1.0)


func test_no_heart_when_healthy_or_ground_is_full() -> void:
	var boss: EnemyStats = EnemyStats.new()
	boss.boss = BossData.new()
	assert_float(_rate(boss, CONFIG.heal_roll_below_hp_ratio, 0)).is_equal(0.0)
	assert_float(_rate(boss, 0.5, CONFIG.heal_max_on_ground)).is_equal(0.0)


func test_approved_values() -> void:
	assert_bool(CONFIG.healing_pickup_enabled).is_true()
	assert_int(CONFIG.heal_amount).is_equal(20)
	assert_float(CONFIG.heal_chance_common).is_equal(0.015)
	assert_float(CONFIG.heal_chance_elite).is_equal(0.25)
	assert_int(CONFIG.heal_max_on_ground).is_equal(3)
