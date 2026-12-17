# Spawn rules: timing, live cap, weighted mix, off-screen ring, scaling and elites.
extends GdUnitTestSuite

var _table: WaveTable = preload("res://resources/waves/wave_table.tres")
var _config: BalanceConfig = preload("res://resources/balance_config.tres")
var _enemies: Dictionary[StringName, EnemyData] = {}
var _rules: SpawnRules


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func before_test() -> void:
	_enemies.clear()
	for id: String in ["chaser", "runner", "tank", "elite", "boss"]:
		_enemies[StringName(id)] = load("res://resources/enemies/enemy_%s.tres" % id)
	_rules = SpawnRules.new(_table, _config, _rng(7))


func test_spawns_once_per_interval_in_wave_one() -> void:
	assert_int(_rules.spawns_due(0.5, 1, 0)).is_equal(0)
	assert_int(_rules.spawns_due(0.5, 1, 0)).is_equal(1)  # interval 1.0 s, batch 1
	assert_int(_rules.spawns_due(3.0, 1, 0)).is_equal(3)


func test_batches_from_wave_four() -> void:
	# wave 4 interval = 0.92^3 = 0.7787 s, batch 2
	assert_int(_rules.spawns_due(0.78, 4, 0)).is_equal(2)


func test_live_cap_is_never_exceeded() -> void:
	assert_int(_rules.spawns_due(100.0, 1, 0)).is_equal(40)
	_rules.reset_timer()
	assert_int(_rules.spawns_due(100.0, 1, 39)).is_equal(1)
	_rules.reset_timer()
	assert_int(_rules.spawns_due(100.0, 1, 40)).is_equal(0)


func test_wave_one_only_spawns_chasers() -> void:
	for i: int in 500:
		assert_str(String(_rules.choose_enemy(1, _enemies))).is_equal("chaser")


func test_mix_distribution_matches_weights() -> void:
	var counts: Dictionary[StringName, int] = {}
	var n: int = 100000
	for i: int in n:
		var id: StringName = _rules.choose_enemy(5, _enemies)  # 60 / 25 / 15
		counts[id] = counts.get(id, 0) + 1
	assert_float(counts[&"chaser"] / float(n)).is_equal_approx(0.60, 0.01)
	assert_float(counts[&"runner"] / float(n)).is_equal_approx(0.25, 0.01)
	assert_float(counts[&"tank"] / float(n)).is_equal_approx(0.15, 0.01)


func test_same_seed_same_spawns() -> void:
	var a: SpawnRules = SpawnRules.new(_table, _config, _rng(99))
	var b: SpawnRules = SpawnRules.new(_table, _config, _rng(99))
	for i: int in 50:
		assert_str(String(a.choose_enemy(7, _enemies))).is_equal(
			String(b.choose_enemy(7, _enemies))
		)
		assert_vector(a.spawn_position(Vector2.ZERO, Vector2(270, 480))).is_equal(
			b.spawn_position(Vector2.ZERO, Vector2(270, 480))
		)


func test_spawn_position_is_off_screen_and_beyond_min_distance() -> void:
	var player: Vector2 = Vector2(500, -300)
	var half_view: Vector2 = Vector2(540, 960)  # 1080 x 1920 view
	for i: int in 1000:
		var d: float = _rules.spawn_position(player, half_view).distance_to(player)
		assert_float(d).is_greater_equal(_table.min_spawn_distance_px)
		assert_float(d).is_greater(half_view.length())


func test_no_elites_before_wave_four() -> void:
	for i: int in 2000:
		assert_bool(_rules.roll_elite(3)).is_false()


func test_enemy_stats_scale_with_wave() -> void:
	var s: EnemyStats = _rules.enemy_stats(_enemies[&"chaser"], 6, false)
	assert_float(s.hp).is_equal_approx(20.0 * 1.6, 0.001)
	assert_float(s.contact_damage).is_equal_approx(8.0 * 1.4, 0.001)
	assert_float(s.speed).is_equal(110.0)


func test_elite_stats() -> void:
	var s: EnemyStats = _rules.enemy_stats(_enemies[&"tank"], 1, true)
	assert_bool(s.is_elite).is_true()
	assert_float(s.hp).is_equal_approx(80.0 * 6.0, 0.001)
	assert_float(s.contact_damage).is_equal_approx(15.0 * 1.3, 0.001)
	assert_int(s.xp).is_equal(15)
	assert_float(s.coin_chance).is_equal(1.0)
	assert_int(s.coins_min).is_equal(3)
	assert_int(s.coins_max).is_equal(5)


func test_elite_character_keeps_its_own_values() -> void:
	var knight: EnemyData = SpawnRules.elite_character(_enemies)
	assert_str(String(knight.id)).is_equal("elite")
	var s: EnemyStats = _rules.enemy_stats(knight, 1, true)
	assert_float(s.hp).is_equal_approx(120.0, 0.001)
	assert_float(s.contact_damage).is_equal_approx(12.0, 0.001)
	assert_float(s.radius_px).is_equal(36.0)
	assert_float(s.lunge_range_px).is_equal(260.0)
	assert_int(s.xp).is_equal(15)
	assert_int(s.coins_min).is_equal(3)


func test_elite_character_never_in_the_normal_mix() -> void:
	for i: int in 500:
		assert_str(String(_rules.choose_enemy(10, _enemies))).is_not_equal("elite")


func test_boss_opens_the_last_wave_of_each_biome() -> void:
	var boss: EnemyData = SpawnRules.boss(_enemies)
	assert_str(String(boss.id)).is_equal("boss")
	var waves: Array[int] = []
	for wave: int in range(1, 10):
		if SpawnRules.boss_wave(boss, wave):
			waves.append(wave)
	assert_array(waves).is_equal([3, 6, 9])
	assert_int(boss.boss.every_n_waves).is_equal(_config.waves_per_biome)
	assert_bool(SpawnRules.boss_wave(null, 3)).is_false()


func test_boss_never_in_the_normal_mix() -> void:
	for i: int in 500:
		assert_str(String(_rules.choose_enemy(12, _enemies))).is_not_equal("boss")


func test_boss_stats_at_wave_three() -> void:
	var s: EnemyStats = _rules.enemy_stats(_enemies[&"boss"], 3, false)
	assert_float(s.hp).is_equal_approx(1500.0, 5.0)
	assert_float(s.radius_px).is_equal(90.0)
	assert_int(s.xp).is_equal(50)
	assert_int(s.coins_min).is_equal(20)
	assert_int(s.diamonds).is_equal(2)
	assert_float(s.item_chance).is_equal(1.0)
	assert_object(s.boss).is_not_null()
