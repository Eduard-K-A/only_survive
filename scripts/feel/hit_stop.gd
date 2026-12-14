class_name HitStop
extends RefCounted
## Short simulation freeze (roadmap 7.3). The run skips its simulation while active(); UI and
## the engine clock keep running, so it never touches Engine.time_scale.

var _left_s: float = 0.0


## Starts (or extends) a freeze of `duration` seconds.
func request(duration: float) -> void:
	_left_s = maxf(_left_s, duration)


func active() -> bool:
	return _left_s > 0.0


## Counts the freeze down; returns true if this frame is frozen.
func tick(delta: float) -> bool:
	if _left_s <= 0.0:
		return false
	_left_s = maxf(0.0, _left_s - delta)
	return true
