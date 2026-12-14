# Safe area (roadmap 6.4): window-pixel insets scaled to the 1080-wide viewport.
extends GdUnitTestSuite


func test_no_cutout_gives_zero() -> void:
	var v: Rect2 = Rect2(0, 0, 1080, 1920)
	var i: Vector4 = SafeArea.insets_for(v, Vector2(1080, 1920), Rect2i(0, 0, 1080, 1920))
	assert_vector(i).is_equal(Vector4.ZERO)


func test_tall_phone_with_punch_hole_and_gesture_bar() -> void:
	# 20:9 phone at 1080x2400 window; expand aspect makes the viewport 1080x2400 too.
	var v: Rect2 = Rect2(0, 0, 1080, 2400)
	var i: Vector4 = SafeArea.insets_for(v, Vector2(1080, 2400), Rect2i(0, 110, 1080, 2242))
	assert_vector(i).is_equal(Vector4(0, 110, 0, 48))


func test_scales_from_window_to_viewport_pixels() -> void:
	# Half-size window: 60 window px is 120 viewport px.
	var v: Rect2 = Rect2(0, 0, 1080, 2400)
	var i: Vector4 = SafeArea.insets_for(v, Vector2(540, 1200), Rect2i(0, 60, 540, 1140))
	assert_vector(i).is_equal(Vector4(0, 120, 0, 0))


func test_side_cutouts_in_landscape_style_rect() -> void:
	var v: Rect2 = Rect2(0, 0, 1080, 1920)
	var i: Vector4 = SafeArea.insets_for(v, Vector2(1080, 1920), Rect2i(40, 0, 1000, 1920))
	assert_vector(i).is_equal(Vector4(40, 0, 40, 0))


func test_bad_input_gives_zero() -> void:
	var v: Rect2 = Rect2(0, 0, 1080, 1920)
	assert_vector(SafeArea.insets_for(v, Vector2.ZERO, Rect2i(0, 0, 10, 10))).is_equal(Vector4.ZERO)
	assert_vector(SafeArea.insets_for(v, Vector2(1080, 1920), Rect2i())).is_equal(Vector4.ZERO)
