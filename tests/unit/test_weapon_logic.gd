# Weapon maths: nearest target in range, cooldown clamp, projectile damage penalty, spread, timer.
extends GdUnitTestSuite

var _weapon: WeaponData = preload("res://resources/weapons/weapon_default.tres")
var _logic: WeaponLogic


func before_test() -> void:
	_logic = WeaponLogic.new(_weapon)


func test_nearest_target_in_range() -> void:
	var targets: PackedVector2Array = [Vector2(300, 0), Vector2(100, 100), Vector2(-50, 0)]
	assert_int(WeaponLogic.nearest_target(Vector2.ZERO, targets, 450.0)).is_equal(2)


func test_targets_out_of_range_are_ignored() -> void:
	var targets: PackedVector2Array = [Vector2(500, 0), Vector2(0, 451)]
	assert_int(WeaponLogic.nearest_target(Vector2.ZERO, targets, 450.0)).is_equal(-1)
	assert_int(WeaponLogic.nearest_target(Vector2.ZERO, PackedVector2Array(), 450.0)).is_equal(-1)


func test_target_exactly_at_range_counts() -> void:
	assert_int(WeaponLogic.nearest_target(Vector2.ZERO, [Vector2(450, 0)], 450.0)).is_equal(0)


func test_cooldown_scales_with_attack_speed_and_clamps() -> void:
	assert_float(_logic.cooldown_s(1.0)).is_equal_approx(0.6, 0.0001)
	assert_float(_logic.cooldown_s(1.08)).is_equal_approx(0.6 / 1.08, 0.0001)
	assert_float(_logic.cooldown_s(100.0)).is_equal(0.15)
	assert_float(_logic.cooldown_s(0.0)).is_equal(600.0)  # guarded division


func test_damage_penalty_per_extra_projectile() -> void:
	assert_float(_logic.damage_per_projectile(10.0, 1)).is_equal_approx(10.0, 0.0001)
	assert_float(_logic.damage_per_projectile(10.0, 2)).is_equal_approx(8.5, 0.0001)
	assert_float(_logic.damage_per_projectile(10.0, 4)).is_equal_approx(5.5, 0.0001)


func test_spread_is_centred() -> void:
	var one: PackedFloat32Array = _logic.spread_offsets(1)
	assert_float(one[0]).is_equal(0.0)
	var three: PackedFloat32Array = _logic.spread_offsets(3)
	assert_float(three[0]).is_equal_approx(-deg_to_rad(10.0), 0.0001)
	assert_float(three[1]).is_equal_approx(0.0, 0.0001)
	assert_float(three[2]).is_equal_approx(deg_to_rad(10.0), 0.0001)


func test_fire_timer() -> void:
	assert_bool(_logic.tick(0.0)).is_true()  # ready at start
	_logic.on_fired(1.0)
	assert_bool(_logic.tick(0.3)).is_false()
	assert_bool(_logic.tick(0.3)).is_true()
	assert_bool(_logic.tick(5.0)).is_true()  # stays ready until it fires (no target yet)
