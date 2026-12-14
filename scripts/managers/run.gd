class_name Run
extends Node2D
## Run scene root (roadmap 3.2-3.4). Owns the run's state and nodes, and is the only place that
## connects UI (joystick) to gameplay (player), so gameplay never references UI (S7).
## Pickups, level-ups and HUD join in 3.6-3.9.

const BALANCE: BalanceConfig = preload("res://resources/balance_config.tres")
const CONTROLS: ControlsConfig = preload("res://resources/controls_config.tres")
const WAVES: WaveTable = preload("res://resources/waves/wave_table.tres")

var machine: RunStateMachine
var stats: StatAggregator
var health: PlayerHealth
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var arena: Arena
var player: PlayerController
var spawner: EnemySpawner
var weapon: WeaponSystem
var joystick: TouchJoystick

var _exit_left_s: float = -1.0


func _ready() -> void:
	var catalog: GameCatalog = GameCatalog.load_default()
	stats = HubStats.build(
		catalog.hero, catalog.weapon, Profile.data, catalog.permanent, catalog.equipment
	)
	health = PlayerHealth.new(
		int(stats.get_stat(Stats.MAX_HP)), int(stats.get_stat(Stats.DEF)), catalog.hero.iframes_s
	)
	health.died.connect(_on_player_died)
	machine = RunStateMachine.new(BALANCE)
	rng.seed = Debug.forced_seed if Debug.forced_seed >= 0 else randi()

	arena = Arena.new()
	arena.setup(BALANCE.arena_size)
	add_child(arena)

	spawner = EnemySpawner.new()
	spawner.setup(WAVES, BALANCE, rng, catalog.enemies)
	add_child(spawner)
	machine.wave_started.connect(func(_wave: int) -> void: spawner.on_wave_started())

	weapon = WeaponSystem.new()
	weapon.setup(catalog.weapon)
	add_child(weapon)

	player = PlayerController.new()
	player.name = "Player"
	player.setup(catalog.hero)
	player.position = BALANCE.arena_size / 2.0
	add_child(player)
	var camera: Camera2D = Camera2D.new()
	# Physics interpolation is on, so the camera follows in physics frames.
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(BALANCE.arena_size.x)
	camera.limit_bottom = int(BALANCE.arena_size.y)
	player.add_child(camera)

	var ui: CanvasLayer = CanvasLayer.new()
	add_child(ui)
	joystick = TouchJoystick.new()
	joystick.setup(CONTROLS, Profile.data.get("settings", {}))
	ui.add_child(joystick)

	EventBus.run_started.emit("run-%d" % rng.seed, rng.seed)
	machine.start()


func _physics_process(delta: float) -> void:
	if _exit_left_s >= 0.0:
		_exit_left_s -= delta
		if _exit_left_s < 0.0:
			GameFlow.return_to_hub()
		return
	machine.tick(delta)
	var frozen: bool = machine.is_simulation_frozen()
	player.move(move_input(), stats.get_stat(Stats.MOVE_SPEED), delta, arena.rect, frozen)
	if frozen:
		return
	spawner.step(
		delta,
		machine.wave,
		machine.can_spawn(),
		player.global_position,
		get_viewport_rect().size / 2.0,
		arena.rect
	)
	weapon.step(delta, player.global_position, spawner.live_positions(), stats)
	health.tick(delta)
	var contact: float = player.contact_damage()
	if contact > 0.0 and not Debug.god_mode:
		health.take_hit(contact)
	player.hurt = not health.can_be_hit() and not health.dead
	Debug.enemy_count = spawner.live.size()
	Debug.player_hp = health.hp
	Debug.player_max_hp = health.max_hp


## Joystick output; in debug builds the arrow keys also work (emulator and desktop testing).
func move_input() -> Vector2:
	if joystick.logic.active or not OS.is_debug_build():
		return joystick.logic.output
	return Input.get_vector(&"ui_left", &"ui_right", &"ui_up", &"ui_down")


func _exit_tree() -> void:
	# The debug overlay outlives the run; clear what only a run can show.
	Debug.enemy_count = 0
	Debug.player_hp = 0
	Debug.player_max_hp = 0


func _on_player_died() -> void:
	machine.player_died()
	EventBus.player_died.emit()
	_exit_left_s = BALANCE.death_exit_delay_s


func _unhandled_input(event: InputEvent) -> void:
	# Debug builds: Esc goes back to the Hub, like Android Back (until the pause menu, 3.9).
	if OS.is_debug_build() and event.is_action_pressed(&"ui_cancel"):
		GameFlow.return_to_hub()
