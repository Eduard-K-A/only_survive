# Hero health rules (roadmap 3.4): DEF with minimum 1 damage, i-frames, death exactly once.
extends GdUnitTestSuite


func test_damage_is_reduced_by_def_but_at_least_one() -> void:
	var h: PlayerHealth = PlayerHealth.new(100, 5, 0.5)
	assert_int(h.take_hit(8.0)).is_equal(3)
	h.tick(0.5)
	assert_int(h.take_hit(2.0)).is_equal(1)
	assert_int(h.hp).is_equal(96)


func test_iframes_block_hits_until_they_expire() -> void:
	var h: PlayerHealth = PlayerHealth.new(100, 0, 0.5)
	assert_int(h.take_hit(10.0)).is_equal(10)
	assert_int(h.take_hit(10.0)).is_equal(0)
	h.tick(0.49)
	assert_bool(h.can_be_hit()).is_false()
	h.tick(0.01)
	assert_bool(h.can_be_hit()).is_true()
	assert_int(h.take_hit(10.0)).is_equal(10)
	assert_int(h.hp).is_equal(80)


func test_hp_stops_at_zero_and_death_fires_once() -> void:
	var h: PlayerHealth = PlayerHealth.new(10, 0, 0.0)
	var deaths: Array[int] = [0]
	h.died.connect(func() -> void: deaths[0] += 1)
	h.take_hit(25.0)
	h.take_hit(25.0)
	assert_int(h.hp).is_equal(0)
	assert_bool(h.dead).is_true()
	assert_int(deaths[0]).is_equal(1)


func test_damaged_signal_reports_new_hp() -> void:
	var h: PlayerHealth = PlayerHealth.new(50, 0, 0.5)
	var seen: Array[int] = []
	h.damaged.connect(
		func(amount: int, hp: int, max_hp: int) -> void: seen.append_array([amount, hp, max_hp])
	)
	h.take_hit(7.6)
	assert_array(seen).is_equal([8, 42, 50])


func test_heal_caps_at_max_and_reports() -> void:
	var h: PlayerHealth = PlayerHealth.new(100, 0, 0.0)
	h.take_hit(30.0)
	var seen: Array[int] = []
	h.healed.connect(func(a: int, hp: int, _m: int) -> void: seen.append_array([a, hp]))
	assert_int(h.heal(50.0)).is_equal(30)
	assert_array(seen).is_equal([30, 100])
	assert_int(h.heal(5.0)).is_equal(0)


func test_regen_carries_fractions() -> void:
	var h: PlayerHealth = PlayerHealth.new(100, 0, 0.0)
	h.take_hit(10.0)
	for i: int in 60:
		h.tick(1.0 / 60.0, 0.5)
	assert_int(h.hp).is_equal(90)
	for i: int in 60:
		h.tick(1.0 / 60.0, 0.5)
	assert_int(h.hp).is_equal(91)


func test_max_hp_raise_moves_current_hp() -> void:
	var h: PlayerHealth = PlayerHealth.new(100, 0, 0.0)
	h.take_hit(40.0)
	h.set_max_hp(120)
	assert_int(h.max_hp).is_equal(120)
	assert_int(h.hp).is_equal(80)


func test_def_change_applies_to_next_hit() -> void:
	var h: PlayerHealth = PlayerHealth.new(100, 0, 0.0)
	h.set_def(3)
	assert_int(h.take_hit(8.0)).is_equal(5)


func test_dead_hero_is_not_healed() -> void:
	var h: PlayerHealth = PlayerHealth.new(10, 0, 0.0)
	h.take_hit(50.0)
	assert_int(h.heal(5.0)).is_equal(0)
	h.tick(10.0, 5.0)
	assert_int(h.hp).is_equal(0)
