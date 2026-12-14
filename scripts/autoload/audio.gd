extends Node
## Audio buses, pooled SFX players and duplicate-SFX cap.
## Stub for P2; implemented with the audio pass in P5.

const BUS_MASTER: StringName = &"Master"
const BUS_MUSIC: StringName = &"Music"
const BUS_SFX: StringName = &"SFX"
const BUS_UI: StringName = &"UI"

const MASTER_INDEX: int = 0


func _ready() -> void:
	# Nothing plays while the app is in the background (roadmap 4.6).
	EventBus.app_backgrounded.connect(AudioServer.set_bus_mute.bind(MASTER_INDEX, true))
	EventBus.app_resumed.connect(AudioServer.set_bus_mute.bind(MASTER_INDEX, false))
