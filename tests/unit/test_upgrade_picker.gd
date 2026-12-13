# Upgrade offers (GDD §6.3): 3 distinct eligible cards, stack caps, fallback, deterministic.
extends GdUnitTestSuite

var _pool: Array[UpgradeData] = []
var _fallback: UpgradeData


func _make(id: StringName, max_stacks: int, fallback: bool = false) -> UpgradeData:
	var u: UpgradeData = UpgradeData.new()
	u.id = id
	u.name_key = "K"
	u.stat = Stats.ATK
	u.value = 0.1
	u.max_stacks = max_stacks
	u.is_fallback = fallback
	return u


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func before_test() -> void:
	_pool.clear()
	for i: int in 8:
		_pool.append(_make(StringName("u%d" % i), 5))
	_fallback = _make(&"patch_up", 0, true)
	_pool.append(_fallback)


func _ids(cards: Array[UpgradeData]) -> Array[StringName]:
	var ids: Array[StringName] = []
	for c: UpgradeData in cards:
		ids.append(c.id)
	return ids


func test_offers_three_distinct_non_fallback_cards() -> void:
	var stacks: Dictionary[StringName, int] = {}
	for s: int in 200:
		var cards: Array[UpgradeData] = UpgradePicker.pick(_pool, stacks, _rng(s))
		assert_int(cards.size()).is_equal(3)
		var ids: Array[StringName] = _ids(cards)
		assert_bool(ids.has(&"patch_up")).is_false()
		assert_int(ids.size()).is_equal(3)
		assert_bool(ids[0] != ids[1] and ids[1] != ids[2] and ids[0] != ids[2]).is_true()


func test_capped_upgrades_are_never_offered() -> void:
	var stacks: Dictionary[StringName, int] = {&"u0": 5, &"u1": 5}
	for s: int in 200:
		var ids: Array[StringName] = _ids(UpgradePicker.pick(_pool, stacks, _rng(s)))
		assert_bool(ids.has(&"u0") or ids.has(&"u1")).is_false()


func test_fallback_fills_when_fewer_than_three_eligible() -> void:
	var stacks: Dictionary[StringName, int] = {}
	for i: int in 7:
		stacks[StringName("u%d" % i)] = 5  # only u7 is left
	var ids: Array[StringName] = _ids(UpgradePicker.pick(_pool, stacks, _rng(1)))
	assert_array(ids).contains_exactly_in_any_order([&"u7", &"patch_up"])


func test_only_fallback_when_everything_is_capped() -> void:
	var stacks: Dictionary[StringName, int] = {}
	for i: int in 8:
		stacks[StringName("u%d" % i)] = 5
	assert_array(_ids(UpgradePicker.pick(_pool, stacks, _rng(1)))).is_equal([&"patch_up"])


func test_same_seed_same_offer() -> void:
	var stacks: Dictionary[StringName, int] = {}
	var a: Array[StringName] = _ids(UpgradePicker.pick(_pool, stacks, _rng(42)))
	var b: Array[StringName] = _ids(UpgradePicker.pick(_pool, stacks, _rng(42)))
	assert_array(a).is_equal(b)


func test_every_eligible_card_can_appear() -> void:
	var seen: Dictionary[StringName, bool] = {}
	var stacks: Dictionary[StringName, int] = {}
	for s: int in 300:
		for id: StringName in _ids(UpgradePicker.pick(_pool, stacks, _rng(s))):
			seen[id] = true
	assert_int(seen.size()).is_equal(8)
