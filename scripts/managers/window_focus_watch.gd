class_name WindowFocusWatch
extends RefCounted
## Polls whether the app window has focus (roadmap 7.5). On Android, a ringing-call banner or the
## notification shade takes focus without pausing the app, and Godot sends no notification for
## it; the activity still knows, so we ask it a few times a second through Godot's built-in
## AndroidRuntime bridge (no plugin). Elsewhere the probe is unavailable and this does nothing.

signal focus_lost
signal focus_regained

## Seconds between polls: fast enough that a call pauses within a frame or two of a human noticing.
const POLL_S: float = 0.25

var _probe: Callable
var _focused: bool = true
var _left_s: float = 0.0


## `probe`: func() -> bool, true while the window has focus. An invalid Callable disables polling.
func _init(probe: Callable) -> void:
	_probe = probe


func tick(delta: float) -> void:
	if not _probe.is_valid():
		return
	_left_s -= delta
	if _left_s > 0.0:
		return
	_left_s = POLL_S
	var now: bool = bool(_probe.call())
	if now == _focused:
		return
	_focused = now
	if now:
		focus_regained.emit()
	else:
		focus_lost.emit()


## The Android activity's own focus flag, or an invalid Callable off Android / without the bridge.
static func android_probe() -> Callable:
	if not OS.has_feature("android") or not Engine.has_singleton("AndroidRuntime"):
		return Callable()
	var runtime: Object = Engine.get_singleton("AndroidRuntime")
	var activity: Object = runtime.call("getActivity")
	if activity == null:
		return Callable()
	return func() -> bool: return bool(activity.call("hasWindowFocus"))
