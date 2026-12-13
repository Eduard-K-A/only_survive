# Drop rolls: chances, elite guarantees, wave rewards, item/rarity distribution, determinism.
extends GdUnitTestSuite

const N: int = 100000

var _rewards: RewardTable = preload("res://resources/rewards/reward_table.tres")
var _catalog: Array[EquipmentData] = []


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func _stats(coin: float, diamond: float, item: float) -> EnemyStats:
	var s: EnemyStats = EnemyStats.new()
	s.xp = 1
	s.coin_chance = coin
	s.diamond_chance = diamond
	s.item_chance = item
	return s


func before_test() -> void:
	_catalog.clear()
	var dir: DirAccess = DirAccess.open("res://resources/equipment")
	for file: String in dir.get_files():
		if file.ends_with(".tres"):
			_catalog.append(load("res://resources/equipment/" + file))


func test_enemy_drop_rates_match_chances() -> void:
	var roller: DropRoller = DropRoller.new(_rewards, _catalog, _rng(1))
	var coins: int = 0
	var diamonds: int = 0
	var items: int = 0
	var s: EnemyStats = _stats(0.15, 0.05, 0.02)
	for i: int in N:
		var d: DropRoller.Drop = roller.roll_enemy(s)
		coins += 1 if d.coins > 0 else 0
		diamonds += d.diamonds
		items += 1 if d.item_id != &"" else 0
	assert_int(roller.roll_enemy(s).xp).is_equal(1)
	assert_float(coins / float(N)).is_equal_approx(0.15, 0.01)
	assert_float(diamonds / float(N)).is_equal_approx(0.05, 0.01)
	assert_float(items / float(N)).is_equal_approx(0.02, 0.01)


func test_elite_always_drops_coins_in_range() -> void:
	var roller: DropRoller = DropRoller.new(_rewards, _catalog, _rng(2))
	var s: EnemyStats = _stats(1.0, 0.0, 0.0)
	s.coins_min = 3
	s.coins_max = 5
	for i: int in 1000:
		assert_int(roller.roll_enemy(s).coins).is_between(3, 5)


func test_wave_reward() -> void:
	var roller: DropRoller = DropRoller.new(_rewards, _catalog, _rng(3))
	for wave: int in range(1, 31):
		var d: DropRoller.Drop = roller.roll_wave(wave)
		assert_int(d.coins).is_between(8, 15)
		assert_int(d.diamonds).is_equal(1 if wave % 3 == 0 else 0)


func test_rarity_weights_within_one_percent() -> void:
	var roller: DropRoller = DropRoller.new(_rewards, _catalog, _rng(4))
	var counts: Array[int] = [0, 0, 0]
	for i: int in N:
		counts[roller.roll_rarity()] += 1
	assert_float(counts[0] / float(N)).is_equal_approx(0.75, 0.01)
	assert_float(counts[1] / float(N)).is_equal_approx(0.22, 0.01)
	assert_float(counts[2] / float(N)).is_equal_approx(0.03, 0.01)


func test_items_spread_evenly_over_exposed_slots() -> void:
	var roller: DropRoller = DropRoller.new(_rewards, _catalog, _rng(5))
	var s: EnemyStats = _stats(0.0, 0.0, 1.0)
	var per_item: Dictionary[StringName, int] = {}
	for i: int in N:
		var id: StringName = roller.roll_enemy(s).item_id
		per_item[id] = per_item.get(id, 0) + 1
	assert_int(per_item.size()).is_equal(12)
	for id: StringName in per_item:
		assert_float(per_item[id] / float(N)).is_equal_approx(1.0 / 12.0, 0.01)


func test_same_seed_same_drops() -> void:
	var a: DropRoller = DropRoller.new(_rewards, _catalog, _rng(77))
	var b: DropRoller = DropRoller.new(_rewards, _catalog, _rng(77))
	var s: EnemyStats = _stats(0.5, 0.2, 0.2)
	for i: int in 500:
		var da: DropRoller.Drop = a.roll_enemy(s)
		var db: DropRoller.Drop = b.roll_enemy(s)
		assert_int(da.coins).is_equal(db.coins)
		assert_str(String(da.item_id)).is_equal(String(db.item_id))
		assert_int(da.item_rarity).is_equal(db.item_rarity)


func test_empty_catalog_never_drops_items() -> void:
	var empty: Array[EquipmentData] = []
	var roller: DropRoller = DropRoller.new(_rewards, empty, _rng(6))
	for i: int in 100:
		assert_str(String(roller.roll_enemy(_stats(0.0, 0.0, 1.0)).item_id)).is_empty()
