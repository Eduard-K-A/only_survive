extends GdUnitTestSuite


func test_cap_discards_due_spawns_without_backlog() -> void:
	var table: WaveTable = WaveTable.new()
	var rules: SpawnRules = SpawnRules.new(table, BalanceConfig.new(), RandomNumberGenerator.new())
	assert_int(rules.spawns_due(5.0, 1, table.live_cap(1))).is_equal(0)
	assert_int(rules.spawns_due(0.0, 1, 0)).is_equal(0)
	assert_int(rules.spawns_due(1.0, 1, 0)).is_equal(1)


func test_reset_timer_requires_full_interval_again() -> void:
	var rules: SpawnRules = SpawnRules.new(
		WaveTable.new(), BalanceConfig.new(), RandomNumberGenerator.new()
	)
	assert_int(rules.spawns_due(0.75, 1, 0)).is_equal(0)
	rules.reset_timer()
	assert_int(rules.spawns_due(0.25, 1, 0)).is_equal(0)
	assert_int(rules.spawns_due(0.75, 1, 0)).is_equal(1)
