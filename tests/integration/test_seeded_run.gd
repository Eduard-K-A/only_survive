# Seeded 3-wave run (roadmap 3.10): a bot plays three full waves headless with real physics.
# Proves the core loop runs end to end and is deterministic for a seed (BP-37).
extends GdUnitTestSuite

const RUN_SCENE: PackedScene = preload("res://scenes/run/run.tscn")
## Simulated seconds per real second. Ticks are raised by the same factor so every physics step
## is still exactly 1/60 s of game time; only wall-clock time shrinks.
const SPEED: int = 16
const BASE_TICKS: int = 60
const SEED_A: int = 2024
const SEED_B: int = 777
const WAVES: int = 3

var _saved_ticks: int
var _saved_steps: int
var _saved_tutorial: Variant


func before() -> void:
	GameFlow.switch_scenes = false
	# The expected numbers are for a normal run; the first-run tutorial slows spawning (6.5).
	_saved_tutorial = Profile.data.get("tutorial_done")
	Profile.data["tutorial_done"] = true
	_saved_ticks = Engine.physics_ticks_per_second
	_saved_steps = Engine.max_physics_steps_per_frame
	Engine.physics_ticks_per_second = BASE_TICKS * SPEED
	Engine.max_physics_steps_per_frame = SPEED * 2
	Engine.time_scale = SPEED


func after() -> void:
	Engine.time_scale = 1.0
	Engine.physics_ticks_per_second = _saved_ticks
	Engine.max_physics_steps_per_frame = _saved_steps
	GameFlow.switch_scenes = true
	Debug.forced_seed = -1
	Debug.god_mode = false
	Profile.data["tutorial_done"] = _saved_tutorial


## Plays until `waves` are completed; returns [kills, coins, level, waves_completed].
func _play(run_seed: int, waves: int) -> Array[int]:
	Debug.forced_seed = run_seed
	Debug.god_mode = true  # the bot must survive to test the loop, not its own skill
	var run: Run = RUN_SCENE.instantiate() as Run
	run.input_source = func() -> Vector2:
		# Slow circle around the arena centre, from game time only (deterministic).
		return Vector2.RIGHT.rotated(run.machine.survival_time_s * 0.4)
	add_child(run)
	while run.machine.waves_completed < waves:
		if run.level_up.is_open():
			run.level_up.pick(0)
		if run.spawner.boss != null:  # the wave-3 Boss (D-079) holds the wave; the bot cannot kill it
			run.spawner.boss.take_damage(run.spawner.boss.hp)
		await get_tree().physics_frame
		assert_int(run.spawner.live.size()).is_less_equal(Run.WAVES.live_cap_max)
		assert_int(run.pickups.count()).is_less_equal(Run.BALANCE.max_live_pickups)
	var out: Array[int] = [
		run.spawner.kills, Economy.wallet.coins, run.progress.level, run.machine.waves_completed
	]
	run.queue_free()
	await get_tree().process_frame
	return out


func test_three_waves_are_deterministic_for_a_seed() -> void:
	var first: Array[int] = await _play(SEED_A, WAVES)
	var second: Array[int] = await _play(SEED_A, WAVES)
	assert_int(first[3]).is_equal(WAVES)
	assert_int(first[0]).is_greater(0)
	assert_int(first[2]).is_greater(1)
	assert_array(second).is_equal(first)


func test_another_seed_plays_differently() -> void:
	var a: Array[int] = await _play(SEED_A, 1)
	var b: Array[int] = await _play(SEED_B, 1)
	assert_bool(a == b).is_false()
