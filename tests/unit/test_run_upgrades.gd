# Applying a chosen upgrade: stacks counted, stat modifier added in the RUN layer, heal returned.
extends GdUnitTestSuite

var _stats: StatAggregator
var _run: RunUpgrades


func _upgrade(id: StringName, stat: StringName, op: Stats.Op, value: float) -> UpgradeData:
	var u: UpgradeData = UpgradeData.new()
	u.id = id
	u.name_key = "K"
	u.stat = stat
	u.op = op
	u.value = value
	u.max_stacks = 5
	return u


func before_test() -> void:
	var hero: HeroData = HeroData.new()
	hero.atk = 10.0
	hero.max_hp = 100
	_stats = StatAggregator.new(hero, WeaponData.new())
	_run = RunUpgrades.new(_stats)


func test_apply_counts_stacks_and_changes_stat() -> void:
	var sharp: UpgradeData = _upgrade(&"sharp_edge", Stats.ATK, Stats.Op.PCT, 0.10)
	_run.apply(sharp)
	_run.apply(sharp)
	assert_int(_run.stacks_of(&"sharp_edge")).is_equal(2)
	assert_float(_stats.get_stat(Stats.ATK)).is_equal_approx(12.0, 0.0001)


func test_apply_returns_heal_amount() -> void:
	var vitality: UpgradeData = _upgrade(&"vitality", Stats.MAX_HP, Stats.Op.FLAT, 20.0)
	vitality.heal_on_pick = 20.0
	assert_float(_run.apply(vitality)).is_equal(20.0)
	assert_float(_stats.get_stat(Stats.MAX_HP)).is_equal(120.0)


func test_heal_only_card_changes_no_stat() -> void:
	var patch: UpgradeData = _upgrade(&"patch_up", &"", Stats.Op.FLAT, 0.0)
	patch.heal_on_pick = 30.0
	assert_float(_run.apply(patch)).is_equal(30.0)
	assert_int(_stats.modifier_count()).is_equal(0)


func test_capped_upgrade_is_refused() -> void:
	var sharp: UpgradeData = _upgrade(&"sharp_edge", Stats.ATK, Stats.Op.PCT, 0.10)
	sharp.max_stacks = 1
	_run.apply(sharp)
	_run.apply(sharp)
	assert_int(_run.stacks_of(&"sharp_edge")).is_equal(1)


func test_reset_removes_all_run_upgrades() -> void:
	_run.apply(_upgrade(&"sharp_edge", Stats.ATK, Stats.Op.PCT, 0.10))
	_run.reset()
	assert_int(_run.stacks_of(&"sharp_edge")).is_equal(0)
	assert_float(_stats.get_stat(Stats.ATK)).is_equal(10.0)
	assert_array(_run.chosen_ids()).is_empty()
