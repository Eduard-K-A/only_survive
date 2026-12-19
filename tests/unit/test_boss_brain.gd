# Boss (D-079): attack choice by range, locked aim, slam and charge timing, separate cooldowns
# and the invulnerable phase-two roar. Pure BossBrain driven tick by tick.
extends GdUnitTestSuite

const S := BossBrain.State
const STEP: float = 1.0 / 60.0
const BOSS: String = "res://resources/enemies/enemy_boss.tres"

var _data: BossData
var _brain: BossBrain
var _slams: Array[Vector2] = []


func before_test() -> void:
	_data = (load(BOSS) as EnemyData).boss
	_brain = BossBrain.new(_data)
	_slams.clear()
	_brain.slammed.connect(func(at: Vector2, _r: float) -> void: _slams.append(at))


## Steps `seconds` with the target fixed; returns the summed movement.
func _run(seconds: float, target: Vector2, hp_ratio: float = 1.0) -> Vector2:
	var moved: Vector2 = Vector2.ZERO
	for i: int in roundi(seconds / STEP):
		moved += _brain.step(STEP, moved, target, hp_ratio, 60.0)
	return moved


func test_chases_when_out_of_range() -> void:
	var moved: Vector2 = _run(1.0, Vector2(2000, 0))
	assert_int(_brain.state).is_equal(S.CHASE)
	assert_float(moved.x).is_equal_approx(60.0, 0.5)


func test_slams_close_target_after_the_windup() -> void:
	_brain.step(STEP, Vector2.ZERO, Vector2(200, 0), 1.0, 60.0)
	assert_int(_brain.state).is_equal(S.SLAM_WINDUP)
	assert_vector(_brain.aim).is_equal(Vector2(200, 0))
	_run(_data.slam_windup_s - 0.05, Vector2(-500, 0))  # aim stays locked when the target moves
	assert_array(_slams).is_empty()
	_run(0.1, Vector2(-500, 0))
	assert_int(_brain.state).is_equal(S.SLAM)
	assert_array(_slams).is_equal([Vector2(200, 0)])


func test_charges_mid_range_target_in_a_straight_line() -> void:
	_brain.step(STEP, Vector2.ZERO, Vector2(500, 0), 1.0, 60.0)
	assert_int(_brain.state).is_equal(S.CHARGE_WINDUP)
	assert_vector(_run(_data.charge_windup_s, Vector2(0, 500))).is_equal(Vector2.ZERO)
	assert_int(_brain.state).is_equal(S.CHARGE)
	var moved: Vector2 = _run(_data.charge_duration_s, Vector2(0, 500))
	assert_float(moved.x).is_equal_approx(_data.charge_speed * _data.charge_duration_s, 10.0)
	assert_float(moved.y).is_equal_approx(0.0, 0.01)
	assert_int(_brain.state).is_equal(S.CHASE)


func test_each_attack_has_its_own_cooldown() -> void:
	_brain.step(STEP, Vector2.ZERO, Vector2(200, 0), 1.0, 60.0)
	_run(_data.slam_windup_s + _data.slam_recover_s + 0.05, Vector2(200, 0))
	assert_int(_brain.state).is_equal(S.CHASE)
	_brain.step(STEP, Vector2.ZERO, Vector2(200, 0), 1.0, 60.0)  # slam still cooling down
	assert_int(_brain.state).is_equal(S.CHASE)
	_brain.step(STEP, Vector2.ZERO, Vector2(500, 0), 1.0, 60.0)  # but the charge is ready
	assert_int(_brain.state).is_equal(S.CHARGE_WINDUP)


func test_roars_once_at_half_hp_and_shortens_cooldowns() -> void:
	_brain.step(STEP, Vector2.ZERO, Vector2(2000, 0), 0.5, 60.0)
	assert_int(_brain.state).is_equal(S.ROAR)
	assert_bool(_brain.is_invulnerable()).is_true()
	assert_bool(_brain.phase_two).is_true()
	_run(_data.roar_s + STEP, Vector2(2000, 0), 0.4)
	assert_int(_brain.state).is_equal(S.CHASE)
	assert_bool(_brain.is_invulnerable()).is_false()
	_brain.step(STEP, Vector2.ZERO, Vector2(200, 0), 0.4, 60.0)
	assert_int(_brain.state).is_equal(S.SLAM_WINDUP)
	_run(_data.slam_windup_s + _data.slam_recover_s + 0.05, Vector2(200, 0), 0.4)
	var ready_after: float = _data.slam_cooldown_s * _data.phase_two_cooldown_multiplier
	# just past the phase-two cooldown, still well short of the normal one
	_run(ready_after - _data.slam_windup_s - _data.slam_recover_s, Vector2(2000, 0), 0.4)
	_brain.step(STEP, Vector2.ZERO, Vector2(200, 0), 0.4, 60.0)
	assert_int(_brain.state).is_equal(S.SLAM_WINDUP)  # no second roar, shorter cooldown
