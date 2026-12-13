# StatAggregator: (base + all flat) x (1 + pct_permanent) x (1 + pct_equipment) x (1 + pct_run),
# then clamped. See architecture.md "Stat aggregation".
extends GdUnitTestSuite

const L := StatAggregator.Layer

var _hero: HeroData
var _weapon: WeaponData
var _stats: StatAggregator


func before_test() -> void:
	_hero = HeroData.new()
	_hero.id = &"test_hero"
	_hero.max_hp = 100
	_hero.atk = 10.0
	_hero.move_speed = 220.0
	_hero.move_speed_max = 400.0
	_hero.pickup_radius = 60.0
	_hero.pickup_radius_max = 240.0
	_weapon = WeaponData.new()
	_weapon.projectile_count = 1
	_stats = StatAggregator.new(_hero, _weapon)


func test_base_values_come_from_data() -> void:
	assert_float(_stats.get_stat(Stats.MAX_HP)).is_equal(100.0)
	assert_float(_stats.get_stat(Stats.ATK)).is_equal(10.0)
	assert_float(_stats.get_stat(Stats.MOVE_SPEED)).is_equal(220.0)
	assert_float(_stats.get_stat(Stats.ATTACK_SPEED)).is_equal(1.0)
	assert_float(_stats.get_stat(Stats.PROJECTILE_COUNT)).is_equal(1.0)
	assert_float(_stats.get_stat(Stats.XP_GAIN)).is_equal(1.0)


func test_percent_stacks_add_within_a_layer() -> void:
	_stats.add_modifier(L.RUN, Stats.ATK, Stats.Op.PCT, 0.10, &"a")
	_stats.add_modifier(L.RUN, Stats.ATK, Stats.Op.PCT, 0.10, &"b")
	assert_float(_stats.get_stat(Stats.ATK)).is_equal_approx(12.0, 0.0001)  # 10 x 1.2


func test_percent_layers_multiply() -> void:
	_stats.add_modifier(L.PERMANENT, Stats.ATK, Stats.Op.PCT, 0.10, &"perm")
	_stats.add_modifier(L.EQUIPMENT, Stats.ATK, Stats.Op.PCT, 0.10, &"eq")
	_stats.add_modifier(L.RUN, Stats.ATK, Stats.Op.PCT, 0.10, &"run")
	assert_float(_stats.get_stat(Stats.ATK)).is_equal_approx(13.31, 0.0001)  # 10 x 1.1^3


func test_flat_is_added_before_percent() -> void:
	_stats.add_modifier(L.PERMANENT, Stats.MAX_HP, Stats.Op.FLAT, 20.0, &"perm")
	_stats.add_modifier(L.RUN, Stats.MAX_HP, Stats.Op.PCT, 0.5, &"run")
	assert_float(_stats.get_stat(Stats.MAX_HP)).is_equal_approx(180.0, 0.0001)  # (100+20) x 1.5


func test_clamps_to_hero_maximums() -> void:
	_stats.add_modifier(L.RUN, Stats.MOVE_SPEED, Stats.Op.PCT, 5.0, &"fast")
	assert_float(_stats.get_stat(Stats.MOVE_SPEED)).is_equal(400.0)
	_stats.add_modifier(L.RUN, Stats.PICKUP_RADIUS, Stats.Op.PCT, 10.0, &"big")
	assert_float(_stats.get_stat(Stats.PICKUP_RADIUS)).is_equal(240.0)


func test_defense_never_negative_and_projectiles_whole() -> void:
	_stats.add_modifier(L.RUN, Stats.DEF, Stats.Op.FLAT, -5.0, &"curse")
	assert_float(_stats.get_stat(Stats.DEF)).is_equal(0.0)
	_stats.add_modifier(L.RUN, Stats.PROJECTILE_COUNT, Stats.Op.PCT, 0.5, &"odd")
	assert_float(_stats.get_stat(Stats.PROJECTILE_COUNT)).is_equal(1.0)  # floor(1.5)


func test_remove_source_and_clear_layer() -> void:
	_stats.add_modifier(L.RUN, Stats.ATK, Stats.Op.FLAT, 5.0, &"run_a")
	_stats.add_modifier(L.EQUIPMENT, Stats.ATK, Stats.Op.FLAT, 2.0, &"eq_a")
	_stats.remove_source(&"run_a")
	assert_float(_stats.get_stat(Stats.ATK)).is_equal(12.0)
	_stats.add_modifier(L.RUN, Stats.ATK, Stats.Op.FLAT, 5.0, &"run_b")
	_stats.clear_layer(L.RUN)
	assert_float(_stats.get_stat(Stats.ATK)).is_equal(12.0)


func test_changed_signal_fires_once_per_change() -> void:
	var calls: Array[int] = [0]
	_stats.changed.connect(func() -> void: calls[0] += 1)
	_stats.add_modifier(L.RUN, Stats.ATK, Stats.Op.FLAT, 1.0, &"x")
	_stats.remove_source(&"x")
	_stats.remove_source(&"missing")  # no-op, no signal
	assert_int(calls[0]).is_equal(2)


func test_unknown_stat_is_rejected() -> void:
	_stats.add_modifier(L.RUN, &"not_a_stat", Stats.Op.FLAT, 1.0, &"bad")
	assert_int(_stats.modifier_count()).is_equal(0)
