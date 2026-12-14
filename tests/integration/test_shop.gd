# Shop on the Hub (roadmap 4.7): buying raises the level, spends coins, redraws, persists.
extends GdUnitTestSuite

const HUB_SCENE: PackedScene = preload("res://scenes/hub.tscn")

var _saved: Dictionary


func before_test() -> void:
	GameFlow.switch_scenes = false
	_saved = Profile.data.duplicate(true)


func after_test() -> void:
	GameFlow.switch_scenes = true
	Profile.data = _saved
	Profile.save()


func test_buy_spends_coins_and_raises_level() -> void:
	var hub: Hub = auto_free(HUB_SCENE.instantiate()) as Hub
	add_child(hub)  # first boot loads the profile from disk, so set coins after
	Profile.data["wallet"]["coins"] = 500
	hub.press_tab(HubModel.Tab.UPGRADES)
	var up: PermanentUpgradeData = hub.catalog.permanent[0]
	var level: int = PermanentShop.level_of(Profile.data, up)
	var cost: int = up.cost(level)
	hub.press_buy(up)
	assert_int(PermanentShop.level_of(Profile.data, up)).is_equal(level + 1)
	assert_int(hub.model.coins()).is_equal(500 - cost)
	var on_disk: Dictionary = ProfileStore.new(Profile.SAVE_PATH).load_profile()
	assert_int(int(on_disk["wallet"]["coins"])).is_equal(500 - cost)


func test_too_expensive_button_is_disabled() -> void:
	var hub: Hub = auto_free(HUB_SCENE.instantiate()) as Hub
	add_child(hub)
	Profile.data["wallet"]["coins"] = 0
	hub.press_tab(HubModel.Tab.UPGRADES)
	var up: PermanentUpgradeData = hub.catalog.permanent[0]
	var button: Button = hub.find_child("Buy_%s" % up.id, true, false) as Button
	assert_bool(button.disabled).is_true()
