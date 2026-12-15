class_name HeroAnim
extends RefCounted
## Which hero animation plays (pure logic, no nodes). One-shots (attack, hit, death) run to their
## end unless a higher one interrupts; death is final. Otherwise run while moving, else idle.

const IDLE: StringName = &"idle"
const RUN: StringName = &"run"
const ATTACK: StringName = &"attack"
const HIT: StringName = &"hit"
const DEATH: StringName = &"death"
const HUB_IDLE: StringName = &"hub_idle"


static func priority(anim: StringName) -> int:
	match anim:
		DEATH:
			return 3
		HIT:
			return 2
		ATTACK:
			return 1
	return 0


## current: playing now; finished: a one-shot reached its end; request: new one-shot or &"".
static func next(
	current: StringName, finished: bool, request: StringName, moving: bool
) -> StringName:
	if current == DEATH:
		return DEATH
	var busy: bool = priority(current) > 0 and not finished
	if request != &"" and (not busy or priority(request) >= priority(current)):
		return request
	if busy:
		return current
	return RUN if moving else IDLE
