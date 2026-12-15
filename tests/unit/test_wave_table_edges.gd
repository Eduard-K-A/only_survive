extends GdUnitTestSuite


func test_pacing_reaches_caps_and_batch_thresholds() -> void:
	var table: WaveTable = WaveTable.new()
	assert_int(table.batch(3)).is_equal(1)
	assert_int(table.batch(4)).is_equal(2)
	assert_int(table.batch(7)).is_equal(3)
	assert_int(table.live_cap(100)).is_equal(table.live_cap_max)
	assert_float(table.spawn_interval(100)).is_equal(table.spawn_interval_min_s)
	assert_float(table.elite_chance(3)).is_equal(0.0)
	assert_float(table.elite_chance(100)).is_equal(table.elite_chance_max)


func test_mix_uses_latest_eligible_band_regardless_of_array_order() -> void:
	var table: WaveTable = WaveTable.new()
	var first: WaveMixBand = WaveMixBand.new()
	first.from_wave = 1
	first.weights = {&"a": 1.0}
	var later: WaveMixBand = WaveMixBand.new()
	later.from_wave = 4
	later.weights = {&"b": 1.0}
	table.mix_bands = [later, first]
	assert_bool(table.mix(3).has(&"a")).is_true()
	assert_bool(table.mix(4).has(&"b")).is_true()


func test_validate_reports_invalid_fields_and_band_errors() -> void:
	var table: WaveTable = WaveTable.new()
	table.spawn_interval_min_s = 0.0
	table.spawn_interval_decay = 1.1
	table.batch_size = []
	table.live_cap_start = 0
	table.elite_chance_max = 1.1
	var band: WaveMixBand = WaveMixBand.new()
	band.from_wave = 2
	band.weights = {&"a": -1.0}
	table.mix_bands = [band]
	var errors: PackedStringArray = table.validate()
	assert_bool(errors.has("spawn interval start must be >= min > 0")).is_true()
	assert_bool(errors.has("spawn_interval_decay must be in (0, 1]")).is_true()
	(
		assert_bool(
			errors.has("batch_from_wave and batch_size must be non-empty and the same length")
		)
		. is_true()
	)
	assert_bool(errors.has("live cap must be > 0 and max >= start")).is_true()
	assert_bool(errors.has("elite_chance_max must be in [0, 1]")).is_true()
	assert_bool(errors.has("a mix band must start at wave 1")).is_true()
	assert_bool(errors.has("weight for a must be >= 0")).is_true()
	assert_bool(errors.has("weights must sum to > 0")).is_true()
