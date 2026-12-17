class_name BossBrain
extends RefCounted
## The Boss's attack cycle (D-079). Pure logic: EnemyController calls step() each physics tick
## and moves by what it returns, so tests drive the cycle tick by tick.
##
##   CHASE --target within slam range--> SLAM_WINDUP --> SLAM (one hit) --> CHASE
##   CHASE --target within charge range--> CHARGE_WINDUP --> CHARGE --> CHASE
##   CHASE --HP at or below the phase-two share, once--> ROAR --> CHASE (faster, shorter cooldowns)
## Both attacks lock their aim at the start of the wind-up, so the player can dodge the read.

## The chain lands: everything within radius_px of `at` is hit.
signal slammed(at: Vector2, radius_px: float)

enum State { CHASE, SLAM_WINDUP, SLAM, CHARGE_WINDUP, CHARGE, ROAR }

var state: State = State.CHASE
var phase_two: bool = false
## Slam: where the chain lands. Charge: the unit direction.
var aim: Vector2 = Vector2.ZERO

var _data: BossData
var _left_s: float = 0.0
var _cooldown_s: float = 0.0


func _init(data: BossData) -> void:
	_data = data


## Advances the cycle; returns how far the Boss moves this tick.
func step(delta: float, pos: Vector2, target: Vector2, hp_ratio: float, speed: float) -> Vector2:
	match state:
		State.CHASE:
			return _chase(delta, pos, target, hp_ratio, speed)
		State.SLAM_WINDUP:
			if _tick(delta):
				state = State.SLAM
				_left_s = _data.slam_recover_s
				slammed.emit(aim, _data.slam_radius_px)
		State.CHARGE_WINDUP:
			if _tick(delta):
				state = State.CHARGE
				_left_s = _data.charge_duration_s
		State.CHARGE:
			var move: Vector2 = aim * _data.charge_speed * delta
			if _tick(delta):
				_end_attack()
			return move
		State.SLAM:
			if _tick(delta):
				_end_attack()
		State.ROAR:
			if _tick(delta):
				state = State.CHASE
	return Vector2.ZERO


func is_attacking() -> bool:
	return state != State.CHASE


## Where the charge will end, for the ground arrow.
func charge_length_px() -> float:
	return _data.charge_speed * _data.charge_duration_s


func _chase(delta: float, pos: Vector2, target: Vector2, hp_ratio: float, speed: float) -> Vector2:
	if not phase_two and hp_ratio <= _data.phase_two_hp_ratio:
		phase_two = true
		state = State.ROAR
		_left_s = _data.roar_s
		return Vector2.ZERO
	_cooldown_s = maxf(0.0, _cooldown_s - delta)
	var to_target: Vector2 = target - pos
	var dist: float = to_target.length()
	if _cooldown_s <= 0.0 and dist > 0.0:
		if dist <= _data.slam_range_px:
			state = State.SLAM_WINDUP
			_left_s = _data.slam_windup_s
			aim = target
			return Vector2.ZERO
		if dist <= _data.charge_max_px:
			state = State.CHARGE_WINDUP
			_left_s = _data.charge_windup_s
			aim = to_target / dist
			return Vector2.ZERO
	var multiplier: float = _data.phase_two_speed_multiplier if phase_two else 1.0
	return to_target.limit_length(speed * multiplier * delta)


func _end_attack() -> void:
	state = State.CHASE
	var multiplier: float = _data.phase_two_cooldown_multiplier if phase_two else 1.0
	_cooldown_s = _data.attack_cooldown_s * multiplier


## Counts down the current state; true when it is over.
func _tick(delta: float) -> bool:
	_left_s -= delta
	return _left_s <= 0.0
