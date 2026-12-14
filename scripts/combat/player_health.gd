class_name PlayerHealth
extends RefCounted
## Hero HP during a run (balance_data.md "Hero"). Each hit deals its damage minus DEF, at least
## 1, then the hero cannot be hit again until the i-frames run out.

signal damaged(amount: int, hp: int, max_hp: int)
signal died

## Frame deltas don't sum exactly; i-frames this close to 0 count as over.
const TIME_EPSILON_S: float = 0.000001

var hp: int
var max_hp: int
var dead: bool = false
var iframes_left_s: float = 0.0

var _def: int
var _iframes_s: float


func _init(max_health: int, def: int, iframes_s: float) -> void:
	max_hp = maxi(1, max_health)
	hp = max_hp
	_def = maxi(0, def)
	_iframes_s = maxf(0.0, iframes_s)


func tick(delta: float) -> void:
	iframes_left_s = maxf(0.0, iframes_left_s - delta)


func can_be_hit() -> bool:
	return not dead and iframes_left_s <= TIME_EPSILON_S


## Applies one hit. Returns the damage taken, 0 if the hit was blocked by i-frames or death.
func take_hit(raw_damage: float) -> int:
	if not can_be_hit():
		return 0
	var amount: int = maxi(1, roundi(raw_damage) - _def)
	hp = maxi(0, hp - amount)
	iframes_left_s = _iframes_s
	damaged.emit(amount, hp, max_hp)
	if hp == 0:
		dead = true
		died.emit()
	return amount
