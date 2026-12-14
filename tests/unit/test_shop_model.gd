# Shop rows (roadmap 4.7): effect now and next, cost, buyable / too expensive / maxed.
extends GdUnitTestSuite


func _profile(coins: int, levels: Dictionary = {}) -> Dictionary:
	return {"wallet": {"coins": coins}, "permanent_upgrades": levels}


func _upgrades() -> Array[PermanentUpgradeData]:
	return GameCatalog.load_default().permanent


func _row(rows: Array[ShopModel.Row], id: StringName) -> ShopModel.Row:
	for r: ShopModel.Row in rows:
		if r.upgrade.id == id:
			return r
	return null


func test_effects_and_cost() -> void:
	var rows: Array[ShopModel.Row] = ShopModel.rows(_profile(0), _upgrades())
	var hp: ShopModel.Row = _row(rows, &"starting_health")
	assert_str(hp.effect_now).is_equal("+0")
	assert_str(hp.effect_next).is_equal("+5")
	assert_int(hp.cost).is_equal(hp.upgrade.cost(0))
	var xp: ShopModel.Row = _row(rows, &"xp_gain")
	assert_str(xp.effect_next).is_equal("+2.5%")


func test_states() -> void:
	var ups: Array[PermanentUpgradeData] = _upgrades()
	var first: PermanentUpgradeData = ups[0]
	var cost: int = first.cost(0)
	assert_int(ShopModel.rows(_profile(cost - 1), ups)[0].state).is_equal(
		ShopModel.State.TOO_EXPENSIVE
	)
	assert_int(ShopModel.rows(_profile(cost), ups)[0].state).is_equal(ShopModel.State.BUYABLE)
	var maxed: Dictionary = _profile(99999, {String(first.id): first.max_level})
	var row: ShopModel.Row = ShopModel.rows(maxed, ups)[0]
	assert_int(row.state).is_equal(ShopModel.State.MAXED)
	assert_str(row.effect_next).is_equal("")
