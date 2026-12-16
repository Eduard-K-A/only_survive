# Run state machine (D-022, D-023): exactly 45.0 s of active time per wave, frozen by overlays,
# non-blocking transition, automatic next wave.
extends GdUnitTestSuite

const S := RunStateMachine.State
const STEP: float = 1.0 / 60.0

var _config: BalanceConfig
var _run: RunStateMachine
var _events: Array[String] = []


func before_test() -> void:
	_config = BalanceConfig.new()
	_config.wave_duration_s = 45.0
	_config.wave_transition_s = 1.5
	_run = RunStateMachine.new(_config)
	_events.clear()
	_run.wave_started.connect(func(w: int) -> void: _events.append("start %d" % w))
	_run.wave_completed.connect(func(w: int) -> void: _events.append("done %d" % w))


func _advance(seconds: float) -> void:
	var steps: int = roundi(seconds / STEP)
	for i: int in steps:
		_run.tick(STEP)


func test_start_enters_wave_one() -> void:
	_run.start()
	assert_int(_run.state).is_equal(S.WAVE_ACTIVE)
	assert_int(_run.wave).is_equal(1)
	assert_array(_events).is_equal(["start 1"])


func test_wave_lasts_exactly_45_active_seconds() -> void:
	_run.start()
	_advance(44.9)
	assert_int(_run.state).is_equal(S.WAVE_ACTIVE)
	_advance(0.2)
	assert_int(_run.state).is_equal(S.WAVE_TRANSITION)
	assert_float(_run.wave_active_time_s).is_equal(45.0)
	assert_array(_events).is_equal(["start 1", "done 1"])


func test_large_delta_carries_over_without_skipping_a_wave() -> void:
	_run.start()
	_run.tick(50.0)  # a very long frame: 45 s wave + 1.5 s transition + 3.5 s into wave 2
	assert_int(_run.wave).is_equal(2)
	assert_int(_run.waves_completed).is_equal(1)
	assert_float(_run.wave_active_time_s).is_equal_approx(3.5, 0.0001)
	assert_array(_events).is_equal(["start 1", "done 1", "start 2"])


func test_transition_then_next_wave_starts_automatically() -> void:
	_run.start()
	_advance(45.0)
	assert_bool(_run.can_spawn()).is_false()
	assert_bool(_run.is_simulation_frozen()).is_false()  # combat continues during transition
	_advance(1.5)
	assert_int(_run.state).is_equal(S.WAVE_ACTIVE)
	assert_int(_run.wave).is_equal(2)
	assert_float(_run.wave_active_time_s).is_less(0.1)
	assert_array(_events).is_equal(["start 1", "done 1", "start 2"])


func test_pause_freezes_timer_and_simulation() -> void:
	_run.start()
	_advance(10.0)
	_run.set_paused(true)
	_advance(30.0)
	assert_float(_run.wave_active_time_s).is_equal_approx(10.0, 0.001)
	assert_bool(_run.is_simulation_frozen()).is_true()
	assert_bool(_run.can_spawn()).is_false()
	_run.set_paused(false)
	_advance(5.0)
	assert_float(_run.wave_active_time_s).is_equal_approx(15.0, 0.001)


func test_level_up_freezes_and_stacks_with_pause() -> void:
	_run.start()
	_run.set_level_up_open(true)
	_run.set_paused(true)
	_run.set_paused(false)  # level-up still open: stays frozen
	_advance(5.0)
	assert_float(_run.wave_active_time_s).is_equal(0.0)
	_run.set_level_up_open(false)
	_advance(1.0)
	assert_float(_run.wave_active_time_s).is_equal_approx(1.0, 0.001)


func test_death_ends_run_and_stops_everything() -> void:
	_run.start()
	_advance(3.0)
	_run.player_died()
	assert_int(_run.state).is_equal(S.PLAYER_DEAD)
	_advance(60.0)
	assert_int(_run.wave).is_equal(1)
	assert_bool(_run.can_spawn()).is_false()
	assert_int(_run.waves_completed).is_equal(0)


func test_counts_completed_waves_and_survival_time() -> void:
	_run.start()
	_advance(45.0 + 1.5 + 45.0 + 1.5 + 20.0)
	assert_int(_run.wave).is_equal(3)
	assert_int(_run.waves_completed).is_equal(2)
	assert_float(_run.survival_time_s).is_equal_approx(113.0, 0.01)


func test_ticks_before_start_do_nothing() -> void:
	_run.tick(10.0)
	assert_int(_run.state).is_equal(S.IDLE)
	assert_int(_run.wave).is_equal(0)


func test_hold_keeps_the_wave_open_until_released() -> void:
	_run.start()
	_run.hold_wave = true
	_advance(50.0)
	assert_int(_run.state).is_equal(S.WAVE_ACTIVE)
	assert_float(_run.wave_time_left_s()).is_equal(0.0)
	_run.hold_wave = false
	_advance(STEP)
	assert_int(_run.state).is_equal(S.WAVE_TRANSITION)
	assert_array(_events).is_equal(["start 1", "done 1"])
