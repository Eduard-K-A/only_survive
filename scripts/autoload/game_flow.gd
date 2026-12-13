extends Node
## Screen transitions (Boot -> Hub <-> Run -> Results) and app lifecycle.
## Stub for P2; screens are wired up in P4 (roadmap 4.9).

enum Screen { BOOT, HUB, RUN, RESULTS }

var current_screen: Screen = Screen.BOOT


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED:
			EventBus.app_backgrounded.emit()
		NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED:
			EventBus.app_resumed.emit()
