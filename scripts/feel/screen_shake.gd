class_name ScreenShake
extends RefCounted
## Trauma-based camera shake (roadmap 7.3): events add trauma, it decays linearly, and the
## offset grows with trauma squared so small hits stay subtle. Off when the setting is off.

var enabled: bool = true
var trauma: float = 0.0

var _max_px: float
var _decay_s: float
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(config: FeelConfig, on: bool) -> void:
	_max_px = config.shake_max_px
	_decay_s = config.shake_decay_s
	enabled = on


func add(amount: float) -> void:
	if enabled:
		trauma = clampf(trauma + amount, 0.0, 1.0)


## Decays trauma and returns this frame's camera offset.
func tick(delta: float) -> Vector2:
	trauma = maxf(0.0, trauma - delta / _decay_s)
	if not enabled or trauma <= 0.0:
		return Vector2.ZERO
	var size: float = _max_px * trauma * trauma
	return Vector2(_rng.randf_range(-size, size), _rng.randf_range(-size, size))
