# Pickup rules (roadmap 3.6): magnet range, contact, acceleration, gain multipliers.
extends GdUnitTestSuite


func test_magnet_range_uses_pickup_radius() -> void:
	assert_bool(PickupRules.in_magnet_range(Vector2(60, 0), Vector2.ZERO, 60.0)).is_true()
	assert_bool(PickupRules.in_magnet_range(Vector2(61, 0), Vector2.ZERO, 60.0)).is_false()


func test_collect_on_body_contact() -> void:
	assert_bool(PickupRules.touches(Vector2(44, 0), Vector2.ZERO, 32.0, 12.0)).is_true()
	assert_bool(PickupRules.touches(Vector2(45, 0), Vector2.ZERO, 32.0, 12.0)).is_false()


func test_flight_accelerates() -> void:
	var rules: PickupRules = PickupRules.new(900.0, 1800.0)
	assert_float(rules.speed_after(0.0)).is_equal(900.0)
	assert_float(rules.speed_after(0.5)).is_equal(1800.0)


func test_gain_multiplier_rounds_down_but_keeps_one() -> void:
	assert_int(PickupRules.scaled(4, 1.3)).is_equal(5)
	assert_int(PickupRules.scaled(1, 0.5)).is_equal(1)
	assert_int(PickupRules.scaled(0, 2.0)).is_equal(0)
