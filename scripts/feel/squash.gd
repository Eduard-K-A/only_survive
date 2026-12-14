class_name Squash
extends RefCounted
## Squash/stretch pulse (roadmap 7.3): kick() starts it, scale() eases back to Vector2.ONE.

var _amount: float
var _length_s: float
var _left_s: float = 0.0


func _init(config: FeelConfig) -> void:
	_amount = config.squash_amount
	_length_s = config.squash_s


func kick() -> void:
	_left_s = _length_s


func tick(delta: float) -> void:
	_left_s = maxf(0.0, _left_s - delta)


## Wider and flatter at the start of the pulse, back to 1:1 at the end.
func scale() -> Vector2:
	var k: float = _amount * (_left_s / _length_s)
	return Vector2(1.0 + k, 1.0 - k)
