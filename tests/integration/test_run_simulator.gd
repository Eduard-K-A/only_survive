# The simulator plays whole runs with the real rules: deterministic per seed, and sane output.
extends GdUnitTestSuite


func test_same_seed_gives_identical_run() -> void:
	var sim: RunSimulator = RunSimulator.new()
	var a: RunSimulator.Result = sim.simulate(1234)
	var b: RunSimulator.Result = sim.simulate(1234)
	assert_int(a.death_wave).is_equal(b.death_wave)
	assert_int(a.kills).is_equal(b.kills)
	assert_int(a.coins).is_equal(b.coins)
	assert_float(a.survival_s).is_equal(b.survival_s)
	assert_dict(a.picks).is_equal(b.picks)


func test_runs_end_and_report_sane_values() -> void:
	var sim: RunSimulator = RunSimulator.new()
	for seed_value: int in [1, 2, 3]:
		var r: RunSimulator.Result = sim.simulate(seed_value)
		assert_int(r.death_wave).is_between(1, RunSimulator.MAX_WAVES + 1)
		assert_int(r.waves_completed).is_equal(r.death_wave - 1)
		assert_float(r.survival_s).is_greater(0.0)
		assert_int(r.kills).is_greater(0)
		assert_int(r.level).is_greater_equal(1)


func test_stronger_hero_survives_longer() -> void:
	# Sanity check that balance data actually drives the outcome.
	var weak: RunSimulator = RunSimulator.new()
	var strong: RunSimulator = RunSimulator.new()
	strong.bot_kite = 0.95
	strong.bot_crowd = 200.0
	var weak_total: int = 0
	var strong_total: int = 0
	for s: int in 10:
		weak_total += weak.simulate(s).death_wave
		strong_total += strong.simulate(s).death_wave
	assert_int(strong_total).is_greater(weak_total)
