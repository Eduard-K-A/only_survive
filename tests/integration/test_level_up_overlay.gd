# Level-up cards view (roadmap 3.8, v2): shows 3 cards, ignores early taps, a first tap selects,
# a second tap or TAKE IT picks and hides.
extends GdUnitTestSuite

const RUN_SCENE: PackedScene = preload("res://scenes/run/run.tscn")


func before() -> void:
	GameFlow.switch_scenes = false


func after() -> void:
	GameFlow.switch_scenes = true


func _overlay(run: Run) -> LevelUpOverlay:
	return run.find_children("*", "LevelUpOverlay", true, false)[0] as LevelUpOverlay


func test_cards_show_and_tap_picks_after_delay() -> void:
	var run: Run = auto_free(RUN_SCENE.instantiate()) as Run
	add_child(run)
	run.set_physics_process(false)
	var view: LevelUpOverlay = _overlay(run)
	run.progress.add_xp(run.progress.xp_required())
	run.level_up.check()
	assert_bool(view.visible).is_true()
	assert_int(view.cards.size()).is_equal(3)
	view.press_card(0)
	assert_bool(run.level_up.is_open()).is_true()
	await get_tree().create_timer(0.4).timeout
	view.press_card(0)
	assert_int(view.selected).is_equal(0)
	assert_bool(run.level_up.is_open()).is_true()
	view.press_card(0)
	assert_bool(run.level_up.is_open()).is_false()
	assert_bool(view.visible).is_false()


func test_take_it_picks_the_selected_card() -> void:
	var run: Run = auto_free(RUN_SCENE.instantiate()) as Run
	add_child(run)
	run.set_physics_process(false)
	var view: LevelUpOverlay = _overlay(run)
	run.progress.add_xp(run.progress.xp_required())
	run.level_up.check()
	await get_tree().create_timer(0.4).timeout
	view.press_take()
	assert_bool(run.level_up.is_open()).is_true()
	view.press_card(2)
	view.press_take()
	assert_bool(run.level_up.is_open()).is_false()
