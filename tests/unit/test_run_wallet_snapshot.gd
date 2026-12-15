extends GdUnitTestSuite


func test_snapshot_does_not_share_items_with_wallet() -> void:
	var wallet: RunWallet = RunWallet.new("run-1")
	wallet.add_item(&"boots", 1)
	var snapshot: Dictionary = wallet.to_snapshot()
	snapshot["items"][0]["rarity"] = 2
	assert_int(wallet.items[0]["rarity"]).is_equal(1)


func test_restore_clamps_negative_currency_and_preserves_item_order() -> void:
	var snapshot: Dictionary = {
		"run_id": "run-2",
		"coins": -5,
		"diamonds": -2,
		"items": [{"id": "head", "rarity": 2}, {"id": "boots", "rarity": 0}],
	}
	var wallet: RunWallet = RunWallet.from_snapshot(snapshot)
	assert_str(wallet.run_id).is_equal("run-2")
	assert_int(wallet.coins).is_equal(0)
	assert_int(wallet.diamonds).is_equal(0)
	assert_str(wallet.items[0]["id"]).is_equal("head")
	assert_str(wallet.items[1]["id"]).is_equal("boots")
