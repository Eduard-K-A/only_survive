extends Node
## Dev-build tools (roadmap 2.7): overlay with FPS, frame time, node and enemy counts and run seed,
## plus cheats. Does nothing in release builds. Toggle the overlay with F3 or the corner button.
## Text here is developer-only, so it is not localized (D-053 covers player-facing text).

const REFRESH_INTERVAL_S: float = 0.25
const OVERLAY_LAYER: int = 128
const PANEL_MARGIN_PX: int = 16
const FONT_SIZE: int = 26
const ADD_COINS_AMOUNT: int = 100
const ADD_DIAMONDS_AMOUNT: int = 10
## Frames kept for the frame-time percentiles (10 s at 60 FPS).
const FRAME_WINDOW: int = 600
## Length of one stress capture (roadmap 7.2).
const STRESS_S: float = 60.0
const PERF_LOG_PATH: String = "user://perf_last.txt"

## Set by EnemySpawner each frame (P3).
var enemy_count: int = 0
## Hero HP, set by the Run scene (shown until the HUD exists, 3.9).
var player_hp: int = 0
var player_max_hp: int = 0
## Level, XP and run coins, set by the Run scene (until the HUD, 3.9).
var run_line: String = ""
## Seed of the current run, set on EventBus.run_started.
var run_seed: int = 0
## When >= 0, the next run uses this seed instead of a random one.
var forced_seed: int = -1
var god_mode: bool = false
## Live projectiles and pickups, set by the Run scene (roadmap 7.2).
var projectile_count: int = 0
var pickup_count: int = 0
## Seconds left in the current stress capture; < 0 when none is running.
var stress_left_s: float = -1.0

var _enabled: bool = false
var _layer: CanvasLayer
var _panel: PanelContainer
var _stats_label: Label
var _refresh_left_s: float = 0.0
var _frames: FrameStats = FrameStats.new(FRAME_WINDOW)
var _capture: FrameStats = FrameStats.new(int(STRESS_S * 120.0))


func _ready() -> void:
	_enabled = OS.is_debug_build()
	if not _enabled:
		set_process(false)
		set_process_unhandled_input(false)
		return
	EventBus.run_started.connect(_on_run_started)
	_build_overlay()


func is_enabled() -> bool:
	return _enabled


func toggle_overlay() -> void:
	if _panel != null:
		_panel.visible = not _panel.visible


## Starts a stress capture: frame times are collected for STRESS_S seconds, then logged.
func begin_stress() -> void:
	_capture.clear()
	stress_left_s = STRESS_S


func _process(delta: float) -> void:
	var ms: float = delta * 1000.0
	_frames.add(ms)
	if stress_left_s >= 0.0:
		_capture.add(ms)
		stress_left_s -= delta
		if stress_left_s < 0.0:
			_log_capture()
	_refresh_left_s -= delta
	if _refresh_left_s > 0.0 or not _panel.visible:
		return
	_refresh_left_s = REFRESH_INTERVAL_S
	var fps: float = Engine.get_frames_per_second()
	var frame_ms: float = Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	var nodes: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	_stats_label.text = (
		(
			(
				"FPS %d  |  proc %.1f  phys %.1f ms\nFrame p50 %.1f  p95 %.1f  p99 %.1f\n"
				+ "Draws %d  |  Nodes %d  |  Objs %d\nEnemies %d  Shots %d  Loot %d%s\n"
				+ "HP %d/%d\nSeed %d  |  God %s"
			)
			% [
				fps,
				frame_ms,
				Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
				_frames.percentile(50.0),
				_frames.percentile(95.0),
				_frames.percentile(99.0),
				int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
				nodes,
				int(Performance.get_monitor(Performance.OBJECT_COUNT)),
				enemy_count,
				projectile_count,
				pickup_count,
				"  STRESS %ds" % ceili(stress_left_s) if stress_left_s >= 0.0 else "",
				player_hp,
				player_max_hp,
				run_seed,
				"ON" if god_mode else "off",
			]
		)
		+ ("\n" + run_line if run_line != "" else "")
	)


func _unhandled_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key != null and key.pressed and not key.echo and key.keycode == KEY_F3:
		toggle_overlay()


func _on_run_started(_run_id: String, new_seed: int) -> void:
	run_seed = new_seed


func _build_overlay() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = OVERLAY_LAYER
	add_child(_layer)

	var toggle: Button = _make_button("DBG", toggle_overlay)
	toggle.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE)
	_layer.add_child(toggle)

	_panel = PanelContainer.new()
	_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT, Control.PRESET_MODE_MINSIZE)
	_panel.position = Vector2(PANEL_MARGIN_PX, PANEL_MARGIN_PX * 8)
	_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	_layer.add_child(_panel)

	var box: VBoxContainer = VBoxContainer.new()
	_panel.add_child(box)
	_stats_label = Label.new()
	_stats_label.add_theme_font_size_override("font_size", FONT_SIZE)
	box.add_child(_stats_label)
	box.add_child(_make_button("God mode", func() -> void: god_mode = not god_mode))
	box.add_child(_make_button("Skip wave", EventBus.debug_skip_wave.emit))
	box.add_child(_make_button("Level up", EventBus.debug_level_up.emit))
	box.add_child(_make_button("Stress %ds" % int(STRESS_S), EventBus.debug_stress.emit))
	box.add_child(
		_make_button(
			"+%d coins" % ADD_COINS_AMOUNT,
			EventBus.debug_add_currency.emit.bind(Economy.COINS, ADD_COINS_AMOUNT)
		)
	)
	box.add_child(
		_make_button(
			"+%d diamonds" % ADD_DIAMONDS_AMOUNT,
			EventBus.debug_add_currency.emit.bind(Economy.DIAMONDS, ADD_DIAMONDS_AMOUNT)
		)
	)


func _make_button(text: String, on_pressed: Callable) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	button.add_theme_font_size_override("font_size", FONT_SIZE)
	button.custom_minimum_size = Vector2(0, 96)
	button.pressed.connect(on_pressed)
	return button


func _log_capture() -> void:
	var line: String = (
		"PERF frames=%d p50=%.2f p95=%.2f p99=%.2f max=%.2f ms enemies=%d shots=%d loot=%d draws=%d"
		% [
			_capture.count(),
			_capture.percentile(50.0),
			_capture.percentile(95.0),
			_capture.percentile(99.0),
			_capture.percentile(100.0),
			enemy_count,
			projectile_count,
			pickup_count,
			int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		]
	)
	print(line)
	var f: FileAccess = FileAccess.open(PERF_LOG_PATH, FileAccess.WRITE)
	if f != null:
		f.store_line(line)
