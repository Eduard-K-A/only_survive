# Permanent shop (acceptance §D): all-or-nothing purchase, cap, cost curve, stat application.
extends GdUnitTestSuite

var _health: PermanentUpgradeData = preload("res://resources/upgrades/perm_starting_health.tres")
var _damage: PermanentUpgradeData = preload("res://resources/upgrades/perm_starting_damage.tres")


func _profile(coins: int) -> Dictionary:
	var p: Dictionary = ProfileStore.default_profile()
	p["wallet"]["coins"] = coins
	return p


func test_purchase_deducts_and_levels_up() -> void:
	var p: Dictionary = _profile(100)
	assert_int(PermanentShop.purchase(p, _health)).is_equal(PermanentShop.Outcome.OK)
	assert_int(p["wallet"]["coins"]).is_equal(80)
	assert_int(PermanentShop.level_of(p, _health)).is_equal(1)
	assert_int(PermanentShop.next_cost(p, _health)).is_equal(60)


func test_not_enough_coins_changes_nothing() -> void:
	var p: Dictionary = _profile(19)
	var before: Dictionary = p.duplicate(true)
	assert_int(PermanentShop.purchase(p, _health)).is_equal(PermanentShop.Outcome.NOT_ENOUGH_COINS)
	assert_dict(p).is_equal(before)


func test_exact_coins_is_enough() -> void:
	var p: Dictionary = _profile(20)
	assert_int(PermanentShop.purchase(p, _health)).is_equal(PermanentShop.Outcome.OK)
	assert_int(p["wallet"]["coins"]).is_equal(0)


func test_max_level_blocks_and_changes_nothing() -> void:
	var p: Dictionary = _profile(999999)
	p["permanent_upgrades"]["starting_health"] = _health.max_level
	var before: Dictionary = p.duplicate(true)
	assert_int(PermanentShop.purchase(p, _health)).is_equal(PermanentShop.Outcome.MAX_LEVEL)
	assert_dict(p).is_equal(before)
	assert_int(PermanentShop.next_cost(p, _health)).is_equal(-1)


func test_coins_never_go_negative_over_many_purchases() -> void:
	var p: Dictionary = _profile(1000)
	while PermanentShop.purchase(p, _health) == PermanentShop.Outcome.OK:
		pass
	assert_int(p["wallet"]["coins"]).is_greater_equal(0)
	assert_int(p["wallet"]["coins"]).is_less(PermanentShop.next_cost(p, _health))


func test_levels_apply_to_permanent_layer() -> void:
	var p: Dictionary = _profile(0)
	p["permanent_upgrades"]["starting_health"] = 4  # +5 HP each
	p["permanent_upgrades"]["starting_damage"] = 2  # +3% each
	var hero: HeroData = HeroData.new()
	hero.max_hp = 100
	hero.atk = 10.0
	var stats: StatAggregator = StatAggregator.new(hero, WeaponData.new())
	var upgrades: Array[PermanentUpgradeData] = [_health, _damage]
	PermanentShop.apply_to_stats(p, upgrades, stats)
	assert_float(stats.get_stat(Stats.MAX_HP)).is_equal(120.0)
	assert_float(stats.get_stat(Stats.ATK)).is_equal_approx(10.6, 0.0001)
	PermanentShop.apply_to_stats(p, upgrades, stats)  # re-applying must not double
	assert_float(stats.get_stat(Stats.MAX_HP)).is_equal(120.0)
