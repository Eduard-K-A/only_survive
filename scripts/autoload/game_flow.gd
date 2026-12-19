extends Node
## Screen transitions (Boot -> Hub <-> Run -> Results) and app lifecycle.

## Android Back pressed during a run; the Run opens its pause menu.
signal back_requested_in_run
## Android Back on the camp while one of its screens (shop, gear, settings) is open.
signal back_requested_in_hub

enum Screen { BOOT, HUB, RUN, RESULTS }

const HUB_SCENE: String = "res://scenes/main.tscn"
const RUN_SCENE: String = "res://scenes/run/run.tscn"
const RESULTS_SCENE: String = "res://scenes/results.tscn"
const CONTROLS: ControlsConfig = preload("res://resources/controls_config.tres")

var current_screen: Screen = Screen.BOOT
## Tests turn this off so a transition never replaces the test runner's scene.
var switch_scenes: bool = true
## The finished run shown by Results (already settled).
var last_summary: RunSummary
var last_result: Settlement.Result
## True once after launch banked a run the app was killed during (D-041); the Hub shows a note.
var recovered_on_launch: bool = false
## Set by the Hub while a camp screen is open, so Back closes it instead of the app.
var hub_screen_open: bool = false
var _booted: bool = false
var _focus_watch: WindowFocusWatch


func _ready() -> void:
	EventBus.play_requested.connect(start_run)
	# Calls and the notification shade on Android (7.5): see WindowFocusWatch.
	_focus_watch = WindowFocusWatch.new(WindowFocusWatch.android_probe())
	_focus_watch.focus_lost.connect(EventBus.app_backgrounded.emit)
	_focus_watch.focus_regained.connect(EventBus.app_resumed.emit)


func _process(delta: float) -> void:
	_focus_watch.tick(delta)


## Loads the profile and finishes any run that crashed before settling. Safe to call twice:
## only the first call does anything (the Hub calls it in _ready; tests may call it again).
func boot() -> void:
	if _booted:
		return
	_booted = true
	Profile.load_from_disk()
	SettingsModel.new(Profile.data, CONTROLS).apply_all()
	recovered_on_launch = Economy.recover_on_launch().settled
	current_screen = Screen.HUB


func start_run() -> void:
	_go(Screen.RUN, RUN_SCENE)


func show_results(summary: RunSummary, result: Settlement.Result) -> void:
	last_summary = summary
	last_result = result
	_go(Screen.RESULTS, RESULTS_SCENE)


func return_to_hub() -> void:
	_go(Screen.HUB, HUB_SCENE)


func _go(screen: Screen, path: String) -> void:
	current_screen = screen
	if switch_scenes:
		get_tree().change_scene_to_file.call_deferred(path)


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED:
			EventBus.app_backgrounded.emit()
		NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED:
			EventBus.app_resumed.emit()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			# Android Back (quit_on_go_back is off): in a run it opens the pause menu; anywhere
			# else Back closes the app (Results goes Home), as Android users expect.
			if current_screen == Screen.RUN:
				back_requested_in_run.emit()
			elif current_screen == Screen.RESULTS:
				return_to_hub()
			elif current_screen == Screen.HUB and hub_screen_open:
				back_requested_in_hub.emit()
			elif switch_scenes:
				get_tree().quit()
