class_name Haptics
extends RefCounted
## Short vibrations (roadmap 7.3). Respects the vibration setting; on Android it also needs the
## VIBRATE permission in the export preset, and stays silent without it.

const ANDROID_PERMISSION: String = "android.permission.VIBRATE"

var enabled: bool = true
## Times buzz() actually vibrated (for tests and the debug overlay).
var buzzes: int = 0

var _ms: int


func _init(config: FeelConfig, on: bool) -> void:
	_ms = config.haptic_ms
	enabled = on


func buzz() -> void:
	if not enabled or _ms <= 0:
		return
	buzzes += 1
	if can_vibrate():
		Input.vibrate_handheld(_ms)


static func can_vibrate() -> bool:
	if OS.has_feature("android"):
		return OS.get_granted_permissions().has(ANDROID_PERMISSION)
	return OS.has_feature("ios")
