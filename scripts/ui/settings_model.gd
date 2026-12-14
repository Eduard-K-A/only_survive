class_name SettingsModel
extends RefCounted
## Player settings (roadmap 6.3): clamped setters over profile.settings and the audio apply.
## Node-free; the Hub screen calls these and saves. Unknown keys in the dictionary are kept.

const VOLUME_KEYS: Array[String] = ["music", "sfx"]
const FLAG_KEYS: Array[String] = ["vibration", "damage_numbers", "screen_shake"]
const SIDES: Array[String] = ["center", "left", "right"]
## Bus that each volume key drives.
const BUS_FOR: Dictionary[String, StringName] = {"music": &"Music", "sfx": &"SFX"}

var _settings: Dictionary
var _controls: ControlsConfig


func _init(profile: Dictionary, controls: ControlsConfig) -> void:
	_settings = profile["settings"]
	_controls = controls


func volume(key: String) -> float:
	return clampf(float(_settings.get(key, 1.0)), 0.0, 1.0)


func set_volume(key: String, value: float) -> void:
	if VOLUME_KEYS.has(key):
		_settings[key] = clampf(value, 0.0, 1.0)


func flag(key: String) -> bool:
	return bool(_settings.get(key, true))


func toggle(key: String) -> void:
	if FLAG_KEYS.has(key):
		_settings[key] = not flag(key)


func joystick_size() -> float:
	return clampf(
		float(_settings.get("joystick_size", 1.0)), _controls.size_min, _controls.size_max
	)


func set_joystick_size(value: float) -> void:
	_settings["joystick_size"] = clampf(value, _controls.size_min, _controls.size_max)


func side() -> String:
	var s: String = str(_settings.get("joystick_side", "center"))
	return s if SIDES.has(s) else "center"


## Center → Left → Right → Center.
func next_side() -> void:
	_settings["joystick_side"] = SIDES[(SIDES.find(side()) + 1) % SIDES.size()]


## Volume in dB for a 0..1 slider; silent at 0.
static func to_db(linear: float) -> float:
	return linear_to_db(maxf(linear, 0.0001))


## Pushes the volumes to the audio buses that exist.
func apply_audio() -> void:
	for key: String in BUS_FOR:
		var index: int = AudioServer.get_bus_index(BUS_FOR[key])
		if index >= 0:
			AudioServer.set_bus_volume_db(index, to_db(volume(key)))
