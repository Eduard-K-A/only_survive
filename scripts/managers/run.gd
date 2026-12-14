class_name Run
extends Node2D
## Run scene root (roadmap 3.2). Owns the run's state and nodes, and is the only place that
## connects UI (joystick) to gameplay (player), so gameplay never references UI (S7).
## Enemies, weapons, pickups and HUD join in 3.3-3.9.

const BALANCE: BalanceConfig = preload("res://resources/balance_config.tres")
const CONTROLS: ControlsConfig = preload("res://resources/controls_config.tres")

var machine: RunStateMachine
var stats: StatAggregator
var arena: Arena
var player: PlayerController
var joystick: TouchJoystick


func _ready() -> void:
	var catalog: GameCatalog = GameCatalog.load_default()
	stats = HubStats.build(
		catalog.hero, catalog.weapon, Profile.data, catalog.permanent, catalog.equipment
	)
	machine = RunStateMachine.new(BALANCE)

	arena = Arena.new()
	arena.setup(BALANCE.arena_size)
	add_child(arena)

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

	machine.start()


func _physics_process(delta: float) -> void:
	machine.tick(delta)
	player.move(
		move_input(),
		stats.get_stat(Stats.MOVE_SPEED),
		delta,
		arena.rect,
		machine.is_simulation_frozen()
	)


## Joystick output; in debug builds the arrow keys also work (emulator and desktop testing).
func move_input() -> Vector2:
	if joystick.logic.active or not OS.is_debug_build():
		return joystick.logic.output
	return Input.get_vector(&"ui_left", &"ui_right", &"ui_up", &"ui_down")


func _unhandled_input(event: InputEvent) -> void:
	# Debug builds: Esc goes back to the Hub, like Android Back (until the pause menu, 3.9).
	if OS.is_debug_build() and event.is_action_pressed(&"ui_cancel"):
		GameFlow.return_to_hub()
