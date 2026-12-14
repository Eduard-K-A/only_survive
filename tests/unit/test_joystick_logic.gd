# Floating joystick rules (roadmap 3.2, D-020): dead zone, radius, zone, side, first finger only.
extends GdUnitTestSuite

const SCREEN: Rect2 = Rect2(0, 0, 1080, 1920)
const IN_ZONE: Vector2 = Vector2(540, 1600)


func _config() -> ControlsConfig:
	var c: ControlsConfig = ControlsConfig.new()
	c.joystick_radius_px = 100.0
	c.dead_zone = 0.2
	c.zone_height_fraction = 0.4
	c.size_min = 0.75
	c.size_max = 1.5
	return c


func _stick(size: float = 1.0, side: StringName = &"center") -> JoystickLogic:
	return JoystickLogic.new(_config(), size, side)


func test_press_in_zone_starts_at_touch_point() -> void:
	var j: JoystickLogic = _stick()
	assert_bool(j.press(0, IN_ZONE, SCREEN)).is_true()
	assert_bool(j.active).is_true()
	assert_vector(j.center).is_equal(IN_ZONE)
	assert_vector(j.output).is_equal(Vector2.ZERO)


func test_press_above_zone_is_ignored() -> void:
	var j: JoystickLogic = _stick()
	assert_bool(j.press(0, Vector2(540, 900), SCREEN)).is_false()
	assert_bool(j.active).is_false()


func test_zone_is_bottom_part_of_safe_area() -> void:
	var safe: Rect2 = Rect2(0, 100, 1080, 1700)
	var zone: Rect2 = _stick().zone_for(safe)
	assert_float(zone.position.y).is_equal_approx(100.0 + 1700.0 * 0.6, 0.001)
	assert_float(zone.end.y).is_equal_approx(1800.0, 0.001)
	assert_float(zone.size.x).is_equal(1080.0)


func test_side_limits_zone_to_one_half() -> void:
	var left: Rect2 = _stick(1.0, &"left").zone_for(SCREEN)
	var right: Rect2 = _stick(1.0, &"right").zone_for(SCREEN)
	assert_float(left.end.x).is_equal(540.0)
	assert_float(right.position.x).is_equal(540.0)
	assert_bool(_stick(1.0, &"left").press(0, Vector2(900, 1600), SCREEN)).is_false()


func test_unknown_side_falls_back_to_center() -> void:
	assert_float(_stick(1.0, &"sideways").zone_for(SCREEN).size.x).is_equal(1080.0)


func test_dead_zone_gives_no_output() -> void:
	var j: JoystickLogic = _stick()
	j.press(0, IN_ZONE, SCREEN)
	j.drag(0, IN_ZONE + Vector2(19, 0))
	assert_vector(j.output).is_equal(Vector2.ZERO)


func test_output_rises_smoothly_past_dead_zone() -> void:
	var j: JoystickLogic = _stick()
	j.press(0, IN_ZONE, SCREEN)
	j.drag(0, IN_ZONE + Vector2(60, 0))
	assert_float(j.output.x).is_equal_approx(0.5, 0.0001)
	j.drag(0, IN_ZONE + Vector2(21, 0))
	assert_float(j.output.x).is_less(0.02)


func test_output_never_exceeds_one() -> void:
	var j: JoystickLogic = _stick()
	j.press(0, IN_ZONE, SCREEN)
	j.drag(0, IN_ZONE + Vector2(400, -300))
	assert_float(j.output.length()).is_equal_approx(1.0, 0.0001)


func test_eight_directions() -> void:
	var dirs: Array[Vector2] = [
		Vector2.RIGHT,
		Vector2.LEFT,
		Vector2.UP,
		Vector2.DOWN,
		Vector2(1, 1),
		Vector2(-1, 1),
		Vector2(1, -1),
		Vector2(-1, -1),
	]
	for d: Vector2 in dirs:
		var j: JoystickLogic = _stick()
		j.press(0, IN_ZONE, SCREEN)
		j.drag(0, IN_ZONE + d.normalized() * 100.0)
		assert_float(j.output.length()).is_equal_approx(1.0, 0.0001)
		assert_float(j.output.angle_to(d)).is_equal_approx(0.0, 0.0001)


func test_release_resets() -> void:
	var j: JoystickLogic = _stick()
	j.press(0, IN_ZONE, SCREEN)
	j.drag(0, IN_ZONE + Vector2(100, 0))
	j.release(0)
	assert_bool(j.active).is_false()
	assert_vector(j.output).is_equal(Vector2.ZERO)


func test_second_finger_is_ignored() -> void:
	var j: JoystickLogic = _stick()
	j.press(0, IN_ZONE, SCREEN)
	assert_bool(j.press(1, IN_ZONE + Vector2(100, 0), SCREEN)).is_false()
	j.drag(1, IN_ZONE + Vector2(100, 0))
	assert_vector(j.output).is_equal(Vector2.ZERO)
	j.release(1)
	assert_bool(j.active).is_true()


func test_size_setting_scales_and_clamps_radius() -> void:
	assert_float(_stick(1.2).radius()).is_equal_approx(120.0, 0.0001)
	assert_float(_stick(9.0).radius()).is_equal_approx(150.0, 0.0001)
	assert_float(_stick(0.1).radius()).is_equal_approx(75.0, 0.0001)
