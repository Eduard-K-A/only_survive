class_name BossBrain
extends RefCounted
## The Boss's attack cycle (D-079). Pure logic: EnemyController calls step() each physics tick
## and moves by what it returns, so tests drive the cycle tick by tick.
##
##   CHASE --target within slam range, slam ready--> SLAM_WINDUP --> SLAM (one hit) --> CHASE
##   CHASE --target within charge range, charge ready--> CHARGE_WINDUP --> CHARGE --> CHASE
##   CHASE --HP at or below the phase-two share, once--> ROAR (invulnerable) --> CHASE
## Each attack has its own cooldown, shorter in phase two. Both lock their aim when the wind-up
## starts, so the player can dodge the read.

## The chain lands: everything within radius_px of `at` is hit.
signal slammed(at: Vector2, radius_px: float)

enum State { CHASE, SLAM_WINDUP, SLAM, CHARGE_WINDUP, CHARGE, ROAR }

var state: State = State.CHASE
var phase_two: bool = false
## Slam: where the chain lands. Charge: the unit direction.
var aim: Vector2 = Vector2.ZERO

var _data: BossData
var _left_s: float = 0.0
var _slam_cooldown_s: float = 0.0
var _charge_cooldown_s: float = 0.0


func _init(data: BossData) -> void:
	_data = data


## Advances the cycle; returns how far the Boss moves this tick.
func step(delta: float, pos: Vector2, target: Vector2, hp_ratio: float, speed: float) -> Vector2:
	_slam_cooldown_s = maxf(0.0, _slam_cooldown_s - delta)
	_charge_cooldown_s = maxf(0.0, _charge_cooldown_s - delta)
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
				state = State.CHASE
			return move
		State.SLAM, State.ROAR:
			if _tick(delta):
				state = State.CHASE
	return Vector2.ZERO


func is_attacking() -> bool:
	return state != State.CHASE


## True while the phase-change roar plays: hits do no damage.
func is_invulnerable() -> bool:
	return state == State.ROAR


## Where the charge will end, for the ground line.
func charge_length_px() -> float:
	return _data.charge_speed * _data.charge_duration_s


func _chase(delta: float, pos: Vector2, target: Vector2, hp_ratio: float, speed: float) -> Vector2:
	if not phase_two and hp_ratio <= _data.phase_two_hp_ratio:
		phase_two = true
		state = State.ROAR
		_left_s = _data.roar_s
		return Vector2.ZERO
	var to_target: Vector2 = target - pos
	var dist: float = to_target.length()
	var multiplier: float = _data.phase_two_cooldown_multiplier if phase_two else 1.0
	if dist > 0.0 and dist <= _data.slam_range_px and _slam_cooldown_s <= 0.0:
		state = State.SLAM_WINDUP
		_left_s = _data.slam_windup_s
		_slam_cooldown_s = _data.slam_cooldown_s * multiplier
		aim = target
		return Vector2.ZERO
	if dist > _data.slam_range_px and dist <= _data.charge_max_px and _charge_cooldown_s <= 0.0:
		state = State.CHARGE_WINDUP
		_left_s = _data.charge_windup_s
		_charge_cooldown_s = _data.charge_cooldown_s * multiplier
		aim = to_target / dist
		return Vector2.ZERO
	return to_target.limit_length(speed * delta)


## Counts down the current state; true when it is over.
func _tick(delta: float) -> bool:
	_left_s -= delta
	return _left_s <= 0.0


## Progress 0..1 through the slam wind-up, or -1 when not winding up (for the warning ring).
func slam_windup_ratio() -> float:
	if state != State.SLAM_WINDUP or _data.slam_windup_s <= 0.0:
		return -1.0
	return 1.0 - _left_s / _data.slam_windup_s
