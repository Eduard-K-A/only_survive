# Game-feel logic (roadmap 7.3): each effect and its on/off rule.
extends GdUnitTestSuite

const FEEL: FeelConfig = preload("res://resources/feel_config.tres")


func test_hit_stop_freezes_for_its_duration() -> void:
	var h: HitStop = HitStop.new()
	assert_bool(h.tick(0.016)).is_false()
	h.request(FEEL.hitstop_s)
	h.request(0.01)
	assert_bool(h.tick(0.03)).is_true()
	assert_bool(h.tick(0.03)).is_true()
	assert_bool(h.active()).is_false()
	assert_bool(h.tick(0.03)).is_false()


func test_shake_stays_within_max_and_decays() -> void:
	var s: ScreenShake = ScreenShake.new(FEEL, true)
	s.add(5.0)
	assert_float(s.trauma).is_equal(1.0)
	var o: Vector2 = s.tick(0.0)
	assert_float(absf(o.x)).is_less_equal(FEEL.shake_max_px)
	assert_float(absf(o.y)).is_less_equal(FEEL.shake_max_px)
	s.tick(FEEL.shake_decay_s)
	assert_float(s.trauma).is_equal(0.0)
	assert_vector(s.tick(0.016)).is_equal(Vector2.ZERO)


func test_shake_off_by_setting() -> void:
	var s: ScreenShake = ScreenShake.new(FEEL, false)
	s.add(1.0)
	assert_float(s.trauma).is_equal(0.0)
	assert_vector(s.tick(0.016)).is_equal(Vector2.ZERO)


func test_squash_pulses_and_returns() -> void:
	var q: Squash = Squash.new(FEEL)
	assert_vector(q.scale()).is_equal(Vector2.ONE)
	q.kick()
	assert_vector(q.scale()).is_equal_approx(
		Vector2(1.0 + FEEL.squash_amount, 1.0 - FEEL.squash_amount), Vector2(0.001, 0.001)
	)
	q.tick(FEEL.squash_s)
	assert_vector(q.scale()).is_equal(Vector2.ONE)


func test_damage_numbers_merge_on_same_enemy() -> void:
	var d: DamageNumbers = DamageNumbers.new(FEEL, true)
	d.add(7, Vector2.ZERO, 10.0)
	d.tick(FEEL.damage_number_merge_s * 0.5)
	d.add(7, Vector2.ONE, 5.0)
	d.add(8, Vector2.ZERO, 3.0)
	assert_int(d.live_count()).is_equal(2)
	var total: int = 0
	for e: DamageNumbers.Entry in d.entries:
		if e.live and e.key == 7:
			total = e.amount
	assert_int(total).is_equal(15)


func test_damage_numbers_pool_is_capped_and_expires() -> void:
	var d: DamageNumbers = DamageNumbers.new(FEEL, true)
	for i: int in FEEL.damage_number_pool * 2:
		d.add(i, Vector2.ZERO, 1.0)
	assert_int(d.entries.size()).is_equal(FEEL.damage_number_pool)
	assert_int(d.live_count()).is_equal(FEEL.damage_number_pool)
	d.tick(FEEL.damage_number_rise_s)
	assert_int(d.live_count()).is_equal(0)


func test_damage_numbers_off_by_setting() -> void:
	var d: DamageNumbers = DamageNumbers.new(FEEL, false)
	d.add(1, Vector2.ZERO, 10.0)
	assert_int(d.live_count()).is_equal(0)


func test_haptics_respect_setting() -> void:
	var on: Haptics = Haptics.new(FEEL, true)
	on.buzz()
	assert_int(on.buzzes).is_equal(1)
	var off: Haptics = Haptics.new(FEEL, false)
	off.buzz()
	assert_int(off.buzzes).is_equal(0)
