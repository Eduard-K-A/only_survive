class_name RunStateMachine
extends RefCounted
## Wave timing and run states (D-021, D-022, D-023). Pure logic: the Run scene calls tick(delta)
## from _physics_process and relays these signals to EventBus.
##
##   IDLE -start()-> WAVE_ACTIVE --45 active s--> WAVE_TRANSITION --1.5 s--> WAVE_ACTIVE (wave+1)
##   any wave state --player_died()--> PLAYER_DEAD
##
## Overlays (level-up, pause) are flags, not states: while either is open the simulation and the
## wave timer are frozen. WAVE_TRANSITION does not freeze combat; it only stops spawning.
## While `hold_wave` is set (the Boss is alive, D-079) the timer stops at 0:00 and the wave ends
## once the Boss is dead.

signal wave_started(wave: int)
signal wave_completed(wave: int)
signal state_changed(state: State)

enum State { IDLE, WAVE_ACTIVE, WAVE_TRANSITION, PLAYER_DEAD }

## Summing many frame deltas (e.g. 2700 x 1/60) drifts below the exact total by ~1e-12 s.
## Anything closer than this to a boundary counts as reaching it, so waves end on time.
const TIME_EPSILON_S: float = 0.000001

var state: State = State.IDLE
var wave: int = 0
var waves_completed: int = 0
## Active (unfrozen) time spent in the current wave, 0..wave_duration_s.
var wave_active_time_s: float = 0.0
var transition_left_s: float = 0.0
## Total unfrozen time since start(), including transitions.
var survival_time_s: float = 0.0
## Keeps the active wave open after its timer runs out (set by the Run each tick).
var hold_wave: bool = false

var _config: BalanceConfig
var _paused: bool = false
var _level_up_open: bool = false


func _init(config: BalanceConfig) -> void:
	_config = config


func start() -> void:
	waves_completed = 0
	survival_time_s = 0.0
	_paused = false
	_level_up_open = false
	_begin_wave(1)


func tick(delta: float) -> void:
	if is_simulation_frozen() or delta <= 0.0:
		return
	survival_time_s += delta
	# A long frame can cross several boundaries; spend the delta piece by piece so no wave is ever
	# longer or shorter than wave_duration_s.
	var remaining: float = delta
	while remaining > 0.0 and (state == State.WAVE_ACTIVE or state == State.WAVE_TRANSITION):
		if state == State.WAVE_ACTIVE:
			var left: float = _config.wave_duration_s - wave_active_time_s
			if remaining < left - TIME_EPSILON_S:
				wave_active_time_s += remaining
				return
			wave_active_time_s = _config.wave_duration_s
			if hold_wave:
				return
			remaining = maxf(0.0, remaining - left)
			_complete_wave()
		else:
			if remaining < transition_left_s - TIME_EPSILON_S:
				transition_left_s -= remaining
				return
			remaining = maxf(0.0, remaining - transition_left_s)
			_begin_wave(wave + 1)


func set_paused(paused: bool) -> void:
	_paused = paused


func set_level_up_open(open: bool) -> void:
	_level_up_open = open


func player_died() -> void:
	if state == State.WAVE_ACTIVE or state == State.WAVE_TRANSITION:
		_set_state(State.PLAYER_DEAD)


## True while an overlay is open or the run is not in a wave: nothing should move.
func is_simulation_frozen() -> bool:
	if state != State.WAVE_ACTIVE and state != State.WAVE_TRANSITION:
		return true
	return _paused or _level_up_open


func can_spawn() -> bool:
	return state == State.WAVE_ACTIVE and not is_simulation_frozen()


func wave_time_left_s() -> float:
	return maxf(0.0, _config.wave_duration_s - wave_active_time_s)


## Debug cheat: ends the active wave now, as if its timer ran out.
func skip_wave() -> void:
	if state == State.WAVE_ACTIVE and not is_simulation_frozen():
		wave_active_time_s = _config.wave_duration_s
		_complete_wave()


func _begin_wave(number: int) -> void:
	wave = number
	wave_active_time_s = 0.0
	transition_left_s = 0.0
	_set_state(State.WAVE_ACTIVE)
	wave_started.emit(wave)


func _complete_wave() -> void:
	waves_completed += 1
	transition_left_s = _config.wave_transition_s
	_set_state(State.WAVE_TRANSITION)
	wave_completed.emit(wave)


func _set_state(new_state: State) -> void:
	state = new_state
	state_changed.emit(state)
