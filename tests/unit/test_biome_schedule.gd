# Biome every 3 waves, A/B/C variant every wave, rotation after the last biome (acceptance §B).
extends GdUnitTestSuite

var _schedule: BiomeSchedule


func before_test() -> void:
	var biomes: Array[BiomeData] = []
	for id: String in ["jungle", "pyramid", "graveyard", "tundra"]:
		biomes.append(load("res://resources/biomes/biome_%s.tres" % id))
	_schedule = BiomeSchedule.new(biomes, 3)


func _id(wave: int) -> String:
	return String(_schedule.biome_for_wave(wave).id)


func test_biome_changes_every_three_waves_and_rotates() -> void:
	var expected: Array[String] = [
		"jungle",
		"jungle",
		"jungle",
		"pyramid",
		"pyramid",
		"pyramid",
		"graveyard",
		"graveyard",
		"graveyard",
		"tundra",
		"tundra",
		"tundra",
		"jungle",
	]
	for i: int in expected.size():
		assert_str(_id(i + 1)).is_equal(expected[i])


func test_variant_cycles_a_b_c_each_wave() -> void:
	for wave: int in range(1, 13):
		assert_int(_schedule.variant_for_wave(wave)).is_equal((wave - 1) % 3)


func test_biome_change_flags() -> void:
	var changes: Array[int] = []
	for wave: int in range(1, 14):
		if _schedule.is_biome_change(wave):
			changes.append(wave)
	assert_array(changes).is_equal([4, 7, 10, 13])


func test_variant_seed_is_reproducible_and_varies() -> void:
	assert_int(BiomeSchedule.variant_seed(42, 5)).is_equal(BiomeSchedule.variant_seed(42, 5))
	assert_int(BiomeSchedule.variant_seed(42, 5)).is_not_equal(BiomeSchedule.variant_seed(42, 6))
	assert_int(BiomeSchedule.variant_seed(42, 5)).is_not_equal(BiomeSchedule.variant_seed(43, 5))


func test_fewer_variants_than_waves_per_biome() -> void:
	var two: BiomeData = BiomeData.new()
	two.id = &"small"
	two.variant_count = 2
	var biomes: Array[BiomeData] = [two]
	var s: BiomeSchedule = BiomeSchedule.new(biomes, 3)
	assert_array([s.variant_for_wave(1), s.variant_for_wave(2), s.variant_for_wave(3)]).is_equal(
		[0, 1, 0]
	)
