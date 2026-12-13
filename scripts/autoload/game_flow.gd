extends Node
## Screen transitions (Boot -> Hub <-> Run -> Results) and app lifecycle.
## Stub for P2; screens are wired up in P4 (roadmap 4.9).

enum Screen { BOOT, HUB, RUN, RESULTS }

var current_screen: Screen = Screen.BOOT
var _booted: bool = false


## Loads the profile and finishes any run that crashed before settling. Safe to call twice:
## only the first call does anything (the Hub calls it in _ready; tests may call it again).
func boot() -> void:
	if _booted:
		return
	_booted = true
	Profile.load_from_disk()
	Economy.recover_on_launch()
	current_screen = Screen.HUB


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED:
			EventBus.app_backgrounded.emit()
		NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED:
			EventBus.app_resumed.emit()
