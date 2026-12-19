class_name SpawnRules
extends RefCounted
## Spawning decisions for EnemySpawner (GDD §5.4, balance_data.md "Waves"). Pure logic driven by
## WaveTable and the run RNG, so a seed reproduces every spawn.
##
## Per physics tick the spawner calls `spawns_due(delta)` and, for each due spawn,
## `choose_enemy`, `roll_elite`, `spawn_position` and `enemy_stats`. The live cap is checked
## per spawn so the cap is never exceeded even with batches.

var _table: WaveTable
var _config: BalanceConfig
var _rng: RandomNumberGenerator
var _spawn_timer_s: float = 0.0


func _init(table: WaveTable, config: BalanceConfig, rng: RandomNumberGenerator) -> void:
	_table = table
	_config = config
	_rng = rng


## Call at each wave start so the first spawn waits one full interval.
func reset_timer() -> void:
	_spawn_timer_s = 0.0


## Advances the spawn timer and returns how many enemies to spawn now, respecting the live cap.
func spawns_due(delta: float, wave: int, live_count: int) -> int:
	_spawn_timer_s += delta
	var interval: float = _table.spawn_interval(wave)
	var due: int = 0
	while _spawn_timer_s >= interval:
		_spawn_timer_s -= interval
		due += _table.batch(wave)
	return clampi(due, 0, maxi(0, _table.live_cap(wave) - live_count))


## Weighted pick of an enemy id from the wave's mix. Ids missing from `available` are skipped.
func choose_enemy(wave: int, available: Dictionary[StringName, EnemyData]) -> StringName:
	var weights: Dictionary[StringName, float] = _table.mix(wave)
	var total: float = 0.0
	for id: StringName in weights:
		if available.has(id) and _in_mix(available[id]):
			total += weights[id]
	if total <= 0.0:
		return &""
	# Walk the cumulative weights; keys are sorted so iteration order never changes the result.
	var roll: float = _rng.randf() * total
	var keys: Array[StringName] = weights.keys()
	keys.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))
	var last: StringName = &""
	for id: StringName in keys:
		if not available.has(id) or not _in_mix(available[id]) or weights[id] <= 0.0:
			continue
		last = id
		roll -= weights[id]
		if roll < 0.0:
			return id
	return last


## The Boss among `available` (D-079), or null.
static func boss(available: Dictionary[StringName, EnemyData]) -> EnemyData:
	for id: StringName in available:
		if available[id].boss != null:
			return available[id]
	return null


## True if the Boss opens this wave.
static func boss_wave(data: EnemyData, wave: int) -> bool:
	return data != null and wave > 0 and wave % data.boss.every_n_waves == 0


## The elite character and the Boss only come by their own rules, never from the mix.
static func _in_mix(data: EnemyData) -> bool:
	return not data.is_elite_character and data.boss == null


## The elite character among `available` (D-078), or null to promote base types instead.
static func elite_character(available: Dictionary[StringName, EnemyData]) -> EnemyData:
	for id: StringName in available:
		if available[id].is_elite_character:
			return available[id]
	return null


func roll_elite(wave: int) -> bool:
	return _rng.randf() < _table.elite_chance(wave)


## A point on a ring around the player: at least min_spawn_distance and always off screen.
## `view_half_size` is half the visible area in world units.
func spawn_position(player_pos: Vector2, view_half_size: Vector2) -> Vector2:
	var radius: float = maxf(
		_table.min_spawn_distance_px, view_half_size.length() + _table.offscreen_margin_px
	)
	var angle: float = _rng.randf() * TAU
	return player_pos + Vector2.from_angle(angle) * radius


func enemy_stats(data: EnemyData, wave: int, is_elite: bool) -> EnemyStats:
	var s: EnemyStats = EnemyStats.new()
	s.id = data.id
	s.is_elite = is_elite
	s.hp = data.hp * _table.hp_multiplier(wave)
	s.contact_damage = data.contact_damage * _table.damage_multiplier(wave)
	s.speed = data.speed
	s.radius_px = data.radius_px
	s.xp = data.xp
	s.coin_chance = data.coin_chance
	s.diamond_chance = data.diamond_chance
	s.item_chance = data.item_chance
	s.sprite_frames = data.sprite_frames
	s.sprite_scale = data.sprite_scale
	s.sprite_offset_px = data.sprite_offset_px
	s.death_fade_s = data.death_fade_s
	s.lunge_range_px = data.lunge_range_px
	s.lunge_windup_s = data.lunge_windup_s
	s.lunge_speed = data.lunge_speed
	s.lunge_duration_s = data.lunge_duration_s
	s.lunge_damage_multiplier = data.lunge_damage_multiplier
	s.lunge_cooldown_s = data.lunge_cooldown_s
	s.boss = data.boss
	if data.boss != null:
		s.slam_damage = data.boss.slam_damage * _table.damage_multiplier(wave)
		s.charge_damage = data.boss.charge_damage * _table.damage_multiplier(wave)
		s.coin_chance = 1.0
		s.coins_min = data.boss.coins
		s.coins_max = data.boss.coins
		s.diamonds = data.boss.diamonds
	if is_elite:
		if not data.is_elite_character:  # a base type promoted to elite (no elite character)
			s.hp *= _config.elite_hp_multiplier
			s.contact_damage *= _config.elite_damage_multiplier
			s.radius_px *= _config.elite_radius_multiplier
		s.xp = _config.elite_xp
		s.coin_chance = 1.0
		s.coins_min = _config.elite_coins_min
		s.coins_max = _config.elite_coins_max
		s.diamond_chance = _config.elite_diamond_chance
		s.item_chance = _config.elite_item_chance
	return s
