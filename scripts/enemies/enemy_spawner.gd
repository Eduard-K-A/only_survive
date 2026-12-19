class_name EnemySpawner
extends Node2D
## Spawns, moves and recycles enemies (roadmap 3.4 and the 3.5 node). Every decision comes from
## SpawnRules (seeded, tested); elites first show a warning circle for elite_telegraph_s.
## Every Nth wave opens with the Boss (D-079): it is announced by a red circle, slows normal
## spawning while alive, and its slam ring and charge arrow are drawn on the ground.

## For drops: the dead enemy's stats and where it died.
signal killed(stats: EnemyStats, at: Vector2)
## A hit landed: enemy instance id, where, how much (damage numbers, 7.3).
signal hit(key: int, at: Vector2, amount: float)
## The Boss's chain lands (D-079).
signal slammed(at: Vector2, radius_px: float, damage: float)

const TELEGRAPH_COLOR: Color = Color(1.0, 0.8, 0.2, 0.6)
const TELEGRAPH_WIDTH_PX: float = 6.0
## Boss warnings use the boss accent (art bible: crimson), filled faintly so the area reads.
const BOSS_WARN_COLOR: Color = Color(0.85, 0.26, 0.26, 0.8)
const BOSS_WARN_FILL: Color = Color(0.85, 0.26, 0.26, 0.18)
const BOSS_ARROW_WIDTH_PX: float = 10.0
const BOSS_ARROW_HEAD_PX: float = 60.0

var live: Array[EnemyController] = []
## False when sprite warnings (VfxPlayer, A-030) replace the drawn rings; the charge arrow stays.
var draw_warning_rings: bool = true
var kills: int = 0
## Below 1 slows spawning (first-run tutorial, 6.5); 0.5 doubles the spawn interval.
var spawn_time_scale: float = 1.0
## How much a hit enemy swells for a moment (squash on hit, 7.3); 0 = off.
var hit_squash: float = 0.0
## How far the hit flash goes towards white (Reduced motion lowers it, 7.4).
var flash_strength: float = 1.0
## The live Boss, or null.
var boss: EnemyController

var _rules: SpawnRules
var _config: BalanceConfig
var _enemies: Dictionary[StringName, EnemyData]
var _pool: Pool
## Death clips of sprite enemies, played after the enemy itself is recycled.
var _corpses: Pool
## Pending elites: [{"at": Vector2, "left": float, "stats": EnemyStats}, ...]
var _telegraphs: Array[Dictionary] = []
## All enemies and elite auras in one draw call (roadmap 7.2).
var _batch: ShapeBatch
var _boss_data: EnemyData
## The Boss still has to be announced this wave.
var _boss_due: bool = false


func setup(
	table: WaveTable,
	config: BalanceConfig,
	rng: RandomNumberGenerator,
	enemies: Dictionary[StringName, EnemyData]
) -> void:
	_rules = SpawnRules.new(table, config, rng)
	_config = config
	_enemies = enemies
	_boss_data = SpawnRules.boss(enemies)
	_pool = Pool.new()
	add_child(_pool)
	_pool.setup(_make_enemy, table.live_cap_max)
	_corpses = Pool.new()
	add_child(_corpses)
	_corpses.setup(_make_corpse, table.live_cap_max * _config.corpses_per_live_slot)
	move_child(_corpses, 0)  # corpses draw under live enemies
	_batch = ShapeBatch.new()
	_batch.setup(table.live_cap_max * 2)
	add_child(_batch)


## Pause, level-up and hit-stop freeze the sprites too (animations and corpse fades).
func set_frozen(frozen: bool) -> void:
	var mode: Node.ProcessMode = Node.PROCESS_MODE_DISABLED if frozen else Node.PROCESS_MODE_INHERIT
	_pool.process_mode = mode
	_corpses.process_mode = mode


func on_wave_started(wave: int) -> void:
	_rules.reset_timer()
	_boss_due = SpawnRules.boss_wave(_boss_data, wave) and boss == null


## True while the Boss is due, announced or alive: the wave waits for it (D-079).
func boss_active() -> bool:
	if boss != null or _boss_due:
		return true
	for t: Dictionary in _telegraphs:
		if (t["stats"] as EnemyStats).boss != null:
			return true
	return false


## One physics step. Does nothing while the run is frozen (pause, level-up).
func step(
	delta: float, wave: int, can_spawn: bool, target: Vector2, view_half: Vector2, arena: Rect2
) -> void:
	_tick_telegraphs(delta)
	if can_spawn and _boss_due:
		_boss_due = false
		var s: EnemyStats = _rules.enemy_stats(_boss_data, wave, false)
		var at: Vector2 = _rules.spawn_position(target, view_half).clamp(arena.position, arena.end)
		var boss_s: float = _boss_data.boss.spawn_telegraph_s
		_telegraphs.append({"at": at, "left": boss_s, "total": boss_s, "stats": s})
	if can_spawn:
		var rate: float = spawn_time_scale
		if boss != null:
			rate *= _boss_data.boss.spawn_rate_while_alive
		var due: int = _rules.spawns_due(delta * rate, wave, live.size() + _telegraphs.size())
		for i: int in due:
			_queue_spawn(wave, target, view_half, arena)
	for enemy: EnemyController in live:
		enemy.step(delta, target)
	redraw_enemies()
	queue_redraw()


## Refills the enemy batch from the live enemies (auras first, so bodies draw on top).
func redraw_enemies() -> void:
	_batch.begin()
	for enemy: EnemyController in live:
		var aura: float = enemy.aura_radius()
		if aura > 0.0:
			var width: float = EnemyController.AURA_WIDTH_PX / aura
			_batch.add(
				to_local(enemy.global_position),
				aura,
				EnemyController.AURA_COLOR,
				ShapeBatch.Shape.CIRCLE,
				width
			)
	for enemy: EnemyController in live:
		if enemy.has_sprite():
			continue
		_batch.add(
			to_local(enemy.global_position),
			enemy.stats.radius_px * (1.0 + hit_squash * enemy.hit_pulse()),
			enemy.draw_color(flash_strength),
			enemy.draw_shape()
		)
	_batch.end()


## Positions of live enemies, in the same order as `live` (for weapon targeting).
func live_positions() -> PackedVector2Array:
	var out: PackedVector2Array = []
	for enemy: EnemyController in live:
		out.append(enemy.global_position)
	return out


## Spawns one enemy now (tests and debug); returns null if the pool is empty.
func spawn_now(id: StringName, wave: int, is_elite: bool, at: Vector2) -> EnemyController:
	return _spawn(_rules.enemy_stats(_enemies[id], wave, is_elite), at)


func _queue_spawn(wave: int, target: Vector2, view_half: Vector2, arena: Rect2) -> void:
	var id: StringName = _rules.choose_enemy(wave, _enemies)
	if id == &"":
		return
	var elite: bool = _rules.roll_elite(wave)
	var data: EnemyData = _enemies[id]
	if elite:
		var knight: EnemyData = SpawnRules.elite_character(_enemies)
		if knight != null:
			data = knight
	var s: EnemyStats = _rules.enemy_stats(data, wave, elite)
	var at: Vector2 = _rules.spawn_position(target, view_half).clamp(arena.position, arena.end)
	if elite:
		var elite_s: float = _config.elite_telegraph_s
		_telegraphs.append({"at": at, "left": elite_s, "total": elite_s, "stats": s})
	else:
		_spawn(s, at)


func _tick_telegraphs(delta: float) -> void:
	for i: int in range(_telegraphs.size() - 1, -1, -1):
		var t: Dictionary = _telegraphs[i]
		t["left"] = float(t["left"]) - delta
		if float(t["left"]) <= 0.0:
			_telegraphs.remove_at(i)
			_spawn(t["stats"] as EnemyStats, t["at"] as Vector2)


func _spawn(s: EnemyStats, at: Vector2) -> EnemyController:
	var enemy: EnemyController = _pool.acquire() as EnemyController
	if enemy == null:
		return null
	enemy.spawn(s, at, _config.hit_flash_s)
	live.append(enemy)
	if s.boss != null:
		boss = enemy
	return enemy


func _on_enemy_died(enemy: EnemyController) -> void:
	kills += 1
	EventBus.enemy_killed.emit(enemy.stats.id, enemy.global_position, enemy.stats.is_elite)
	killed.emit(enemy.stats, enemy.global_position)
	live.erase(enemy)
	if enemy == boss:
		boss = null
	if enemy.has_sprite():
		var corpse: EnemyCorpse = _corpses.acquire() as EnemyCorpse
		if corpse != null:
			corpse.start(enemy.stats, enemy.global_position, enemy.facing_left())
	_pool.release.call_deferred(enemy)


func _make_enemy() -> Node:
	var enemy: EnemyController = EnemyController.new()
	enemy.died.connect(_on_enemy_died)
	enemy.damaged.connect(_on_enemy_damaged)
	enemy.slammed.connect(slammed.emit)
	return enemy


func _make_corpse() -> Node:
	var corpse: EnemyCorpse = EnemyCorpse.new()
	corpse.done.connect(func() -> void: _corpses.release(corpse))
	return corpse


## Warning rings to show now: [{"at", "ratio" 0..1, "radius", "boss": bool}, ...]. Spawn
## telegraphs, elite lunge wind-ups and the Boss's slam wind-up. Presentation only.
func warnings() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for t: Dictionary in _telegraphs:
		var s: EnemyStats = t["stats"] as EnemyStats
		var total: float = maxf(float(t["total"]), 0.001)
		(
			out
			. append(
				{
					"at": t["at"],
					"ratio": 1.0 - float(t["left"]) / total,
					"radius": s.radius_px,
					"boss": s.boss != null,
				}
			)
		)
	for e: EnemyController in live:
		var r: float = e.lunge_windup_ratio()
		if r >= 0.0:
			out.append(
				{"at": e.global_position, "ratio": r, "radius": e.stats.radius_px, "boss": false}
			)
	if boss != null:
		var slam: float = boss.brain.slam_windup_ratio()
		if slam >= 0.0:
			(
				out
				. append(
					{
						"at": boss.brain.aim,
						"ratio": slam,
						"radius": boss.stats.boss.slam_radius_px,
						"boss": true,
					}
				)
			)
	return out


func _draw() -> void:
	if not draw_warning_rings:
		if boss != null and boss.brain.state == BossBrain.State.CHARGE_WINDUP:
			_draw_boss_warning()
		return
	for t: Dictionary in _telegraphs:
		var s: EnemyStats = t["stats"] as EnemyStats
		draw_arc(
			to_local(t["at"] as Vector2),
			s.radius_px,
			0.0,
			TAU,
			32,
			BOSS_WARN_COLOR if s.boss != null else TELEGRAPH_COLOR,
			TELEGRAPH_WIDTH_PX
		)
	if boss != null:
		_draw_boss_warning()


## The slam's landing ring or the charge's path, for as long as the wind-up lasts.
func _draw_boss_warning() -> void:
	var brain: BossBrain = boss.brain
	if brain.state == BossBrain.State.SLAM_WINDUP:
		var centre: Vector2 = to_local(brain.aim)
		var radius: float = boss.stats.boss.slam_radius_px
		draw_circle(centre, radius, BOSS_WARN_FILL)
		draw_arc(centre, radius, 0.0, TAU, 48, BOSS_WARN_COLOR, TELEGRAPH_WIDTH_PX)
	elif brain.state == BossBrain.State.CHARGE_WINDUP:
		var from: Vector2 = to_local(boss.global_position)
		var to: Vector2 = from + brain.aim * brain.charge_length_px()
		draw_line(from, to, BOSS_WARN_COLOR, BOSS_ARROW_WIDTH_PX)
		var back: Vector2 = -brain.aim * BOSS_ARROW_HEAD_PX
		draw_line(to, to + back.rotated(PI / 6.0), BOSS_WARN_COLOR, BOSS_ARROW_WIDTH_PX)
		draw_line(to, to + back.rotated(-PI / 6.0), BOSS_WARN_COLOR, BOSS_ARROW_WIDTH_PX)


func _on_enemy_damaged(enemy: EnemyController, amount: float) -> void:
	hit.emit(enemy.get_instance_id(), enemy.global_position, amount)
