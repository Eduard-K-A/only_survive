# Accessibility logic (roadmap 7.4): settings, text size, shapes that don't rely on colour.
extends GdUnitTestSuite

const CONTROLS: ControlsConfig = preload("res://resources/controls_config.tres")


func after_test() -> void:
	UiText.scale = 1.0


func _profile() -> Dictionary:
	return ProfileStore.default_profile()


func test_reduced_motion_is_off_by_default_and_toggles() -> void:
	var p: Dictionary = _profile()
	var s: SettingsModel = SettingsModel.new(p, CONTROLS)
	assert_bool(s.flag("reduced_motion")).is_false()
	s.toggle("reduced_motion")
	assert_bool(bool(p["settings"]["reduced_motion"])).is_true()


func test_text_scale_cycles_and_applies() -> void:
	var p: Dictionary = _profile()
	var s: SettingsModel = SettingsModel.new(p, CONTROLS)
	assert_float(s.text_scale()).is_equal(1.0)
	s.next_text_scale()
	assert_float(s.text_scale()).is_equal(1.15)
	assert_int(UiText.px(40)).is_equal(46)
	s.next_text_scale()
	s.next_text_scale()
	assert_float(s.text_scale()).is_equal(1.0)


func test_unknown_text_scale_falls_back() -> void:
	var p: Dictionary = _profile()
	p["settings"]["text_scale"] = 7.0
	var s: SettingsModel = SettingsModel.new(p, CONTROLS)
	assert_float(s.text_scale()).is_equal(1.0)
	s.apply_all()
	assert_float(UiText.scale).is_equal(1.0)


func test_enemy_types_have_distinct_shapes() -> void:
	var shapes: Dictionary = {}
	for id: StringName in EnemyController.SHAPES:
		shapes[EnemyController.SHAPES[id]] = true
	assert_int(shapes.size()).is_equal(EnemyController.SHAPES.size())


func test_item_rarities_have_distinct_shapes() -> void:
	var shapes: Dictionary = {}
	for s: ShapeBatch.Shape in PickupSystem.RARITY_SHAPES:
		shapes[s] = true
	assert_int(shapes.size()).is_equal(EquipmentData.RARITY_COUNT)
	(
		assert_bool(shapes.has(ShapeBatch.Shape.DIAMOND) and shapes.has(ShapeBatch.Shape.STAR))
		. is_true()
	)


func test_soft_flash_stays_closer_to_body_colour() -> void:
	var e: EnemyController = auto_free(EnemyController.new()) as EnemyController
	var stats: EnemyStats = EnemyStats.new()
	stats.id = &"chaser"
	stats.hp = 10.0
	e.spawn(stats, Vector2.ZERO, 0.1)
	e.take_damage(1.0)
	assert_object(e.draw_color()).is_equal(EnemyController.FLASH_COLOR)
	var soft: Color = e.draw_color(0.35)
	assert_float(soft.r).is_less(1.0)
