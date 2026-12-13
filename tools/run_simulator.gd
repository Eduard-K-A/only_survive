class_name RunSimulator
extends RefCounted
## Headless balance simulator (roadmap 4.11, BP-21). Plays whole runs with a simple bot using the
## real rule classes (RunStateMachine, SpawnRules, DropRoller, LevelProgress, UpgradePicker,
## RunUpgrades, WeaponLogic, StatAggregator), so balance changes in .tres files show up here.
##
## Movement is NOT simulated in 2D. It is a deliberately rough 1-D model, useful for comparing
## balance changes, not for absolute truth:
## - each enemy has a distance to the player; it closes in at (enemy speed - bot kiting speed),
## - kiting gets worse as the crowd grows (bot_kite / (1 + live / bot_crowd)), and enemies
##   always close at >= MIN_APPROACH_FRACTION of their speed,
## - the weapon hits the nearest enemies instantly (no travel time, no misses),
## - every drop is collected immediately; the bot always picks the first offered card.
## Playtests (roadmap §12) remain the source of truth for feel.

const STEP_S: float = 0.05
const MAX_WAVES: int = 30
const PLAYER_RADIUS_PX: float = 30.0
const MIN_APPROACH_FRACTION: float = 0.25
const VIEW_HALF_SIZE: Vector2 = Vector2(540, 960)


class Result:
	var run_seed: int
	var death_wave: int = 0
	var waves_completed: int = 0
	var survival_s: float = 0.0
	var first_level_up_s: float = -1.0
	var level: int = 1
	var kills: int = 0
	var coins: int = 0
	var diamonds: int = 0
	var picks: Dictionary[StringName, int] = {}


class SimEnemy:
	var stats: EnemyStats
	var hp: float
	var distance: float


## Bot skill: how much of the player's speed turns into keeping distance, and how fast that
## advantage fades as enemies pile up. UNCALIBRATED: set these so the simulated death wave and
## first level-up match the first graybox playtests (roadmap P3), then use the simulator to compare
## balance changes. Until then its absolute numbers are not evidence.
var bot_kite: float = 0.6
var bot_crowd: float = 25.0

var _hero: HeroData = preload("res://resources/heroes/hero_default.tres")
var _weapon: WeaponData = preload("res://resources/weapons/weapon_default.tres")
var _config: BalanceConfig = preload("res://resources/balance_config.tres")
var _table: WaveTable = preload("res://resources/waves/wave_table.tres")
var _rewards: RewardTable = preload("res://resources/rewards/reward_table.tres")
var _enemies: Dictionary[StringName, EnemyData] = {}
var _upgrades: Array[UpgradeData] = []
var _catalog: Array[EquipmentData] = []


func _init() -> void:
	for id: String in ["chaser", "runner", "tank"]:
		_enemies[StringName(id)] = load("res://resources/enemies/enemy_%s.tres" % id)
	for path: String in _list("res://resources/upgrades", "upg_"):
		_upgrades.append(load(path))
	for path: String in _list("res://resources/equipment", "eq_"):
		_catalog.append(load(path))


func simulate(run_seed: int) -> Result:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = run_seed
	var stats: StatAggregator = StatAggregator.new(_hero, _weapon)
	var run: RunStateMachine = RunStateMachine.new(_config)
	var spawner: SpawnRules = SpawnRules.new(_table, _config, rng)
	var drops: DropRoller = DropRoller.new(_rewards, _catalog, rng)
	var levels: LevelProgress = LevelProgress.new(_config)
	var upgrades: RunUpgrades = RunUpgrades.new(stats)
	var weapon: WeaponLogic = WeaponLogic.new(_weapon)
	var result: Result = Result.new()
	result.run_seed = run_seed

	var live: Array[SimEnemy] = []
	var hp: float = stats.get_stat(Stats.MAX_HP)
	var iframes_left_s: float = 0.0
	var spawn_radius: float = spawner.spawn_position(Vector2.ZERO, VIEW_HALF_SIZE).length()
	run.wave_started.connect(func(_w: int) -> void: spawner.reset_timer())
	run.wave_completed.connect(
		func(w: int) -> void:
			var reward: DropRoller.Drop = drops.roll_wave(w)
			result.coins += reward.coins
			result.diamonds += reward.diamonds
	)
	run.start()

	while run.state != RunStateMachine.State.PLAYER_DEAD and run.wave <= MAX_WAVES:
		run.tick(STEP_S)
		var max_hp: float = stats.get_stat(Stats.MAX_HP)
		hp = minf(max_hp, hp + stats.get_stat(Stats.HP_REGEN) * STEP_S)
		iframes_left_s = maxf(0.0, iframes_left_s - STEP_S)

		# Spawning
		if run.can_spawn():
			for i: int in spawner.spawns_due(STEP_S, run.wave, live.size()):
				var id: StringName = spawner.choose_enemy(run.wave, _enemies)
				var e: SimEnemy = SimEnemy.new()
				e.stats = spawner.enemy_stats(_enemies[id], run.wave, spawner.roll_elite(run.wave))
				e.hp = e.stats.hp
				e.distance = spawn_radius
				live.append(e)

		# Movement (1-D) and contact damage
		var kite: float = (
			stats.get_stat(Stats.MOVE_SPEED) * bot_kite / (1.0 + live.size() / bot_crowd)
		)
		for e: SimEnemy in live:
			var approach: float = maxf(e.stats.speed - kite, e.stats.speed * MIN_APPROACH_FRACTION)
			var contact: float = PLAYER_RADIUS_PX + e.stats.radius_px
			e.distance = maxf(contact, e.distance - approach * STEP_S)
			if e.distance <= contact and iframes_left_s <= 0.0:
				hp -= maxf(1.0, e.stats.contact_damage - stats.get_stat(Stats.DEF))
				iframes_left_s = _hero.iframes_s
		if hp <= 0.0:
			run.player_died()
			break

		# Weapon: nearest enemies first, one per projectile
		if weapon.tick(STEP_S):
			live.sort_custom(func(a: SimEnemy, b: SimEnemy) -> bool: return a.distance < b.distance)
			var count: int = int(stats.get_stat(Stats.PROJECTILE_COUNT))
			var damage: float = weapon.damage_per_projectile(stats.get_stat(Stats.ATK), count)
			var fired: bool = false
			for i: int in mini(count, live.size()):
				if live[i].distance > _weapon.range_px:
					break
				live[i].hp -= damage
				fired = true
			if fired:
				weapon.on_fired(stats.get_stat(Stats.ATTACK_SPEED))

		# Deaths, drops, level-ups
		var survivors: Array[SimEnemy] = []
		for e: SimEnemy in live:
			if e.hp > 0.0:
				survivors.append(e)
				continue
			result.kills += 1
			var drop: DropRoller.Drop = drops.roll_enemy(e.stats)
			result.coins += floori(drop.coins * stats.get_stat(Stats.COIN_GAIN))
			result.diamonds += drop.diamonds
			levels.add_xp(drop.xp, stats.get_stat(Stats.XP_GAIN))
		live = survivors
		while levels.consume_level_up():
			if result.first_level_up_s < 0.0:
				result.first_level_up_s = run.survival_time_s
			var offer: Array[UpgradeData] = UpgradePicker.pick(_upgrades, upgrades.stacks(), rng)
			if offer.is_empty():
				continue
			var chosen: UpgradeData = offer[0]
			result.picks[chosen.id] = result.picks.get(chosen.id, 0) + 1
			hp = minf(stats.get_stat(Stats.MAX_HP), hp + upgrades.apply(chosen))

	result.death_wave = run.wave
	result.waves_completed = run.waves_completed
	result.survival_s = run.survival_time_s
	result.level = levels.level
	return result


static func _list(dir_path: String, prefix: String) -> PackedStringArray:
	var out: PackedStringArray = []
	var dir: DirAccess = DirAccess.open(dir_path)
	for file: String in dir.get_files():
		if file.begins_with(prefix) and file.ends_with(".tres"):
			out.append(dir_path.path_join(file))
	out.sort()
	return out
