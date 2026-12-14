# Regression: a permanent purchase must keep the same Profile.data dictionary, so screens that
# hold it (HubModel) see the new coins and later changes are saved (found in 4.7).
extends GdUnitTestSuite

var _saved: Dictionary


func before_test() -> void:
	_saved = Profile.data.duplicate(true)


func after_test() -> void:
	Profile.data = _saved
	Profile.save()


func test_purchase_updates_the_dictionary_screens_hold() -> void:
	var held: Dictionary = Profile.data
	held["wallet"]["coins"] = 1000
	var upgrade: PermanentUpgradeData = GameCatalog.load_default().permanent[0]
	var cost: int = upgrade.cost(PermanentShop.level_of(held, upgrade))
	assert_int(Economy.purchase_permanent(upgrade)).is_equal(PermanentShop.Outcome.OK)
	assert_bool(is_same(Profile.data, held)).is_true()
	assert_int(int(held["wallet"]["coins"])).is_equal(1000 - cost)
