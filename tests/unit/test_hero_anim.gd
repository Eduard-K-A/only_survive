# Hero animation choice (art P1 step 3): idle/run by movement, one-shots by priority, death final.
extends GdUnitTestSuite


func test_idle_when_still_and_run_when_moving() -> void:
	assert_str(HeroAnim.next(HeroAnim.IDLE, false, &"", false)).is_equal(HeroAnim.IDLE)
	assert_str(HeroAnim.next(HeroAnim.IDLE, false, &"", true)).is_equal(HeroAnim.RUN)
	assert_str(HeroAnim.next(HeroAnim.RUN, false, &"", false)).is_equal(HeroAnim.IDLE)


func test_one_shot_plays_to_its_end() -> void:
	var a: StringName = HeroAnim.next(HeroAnim.RUN, false, HeroAnim.ATTACK, true)
	assert_str(a).is_equal(HeroAnim.ATTACK)
	assert_str(HeroAnim.next(a, false, &"", true)).is_equal(HeroAnim.ATTACK)
	assert_str(HeroAnim.next(a, true, &"", true)).is_equal(HeroAnim.RUN)


func test_hit_interrupts_attack_but_not_the_reverse() -> void:
	assert_str(HeroAnim.next(HeroAnim.ATTACK, false, HeroAnim.HIT, false)).is_equal(HeroAnim.HIT)
	assert_str(HeroAnim.next(HeroAnim.HIT, false, HeroAnim.ATTACK, false)).is_equal(HeroAnim.HIT)
	assert_str(HeroAnim.next(HeroAnim.HIT, true, HeroAnim.ATTACK, false)).is_equal(HeroAnim.ATTACK)


func test_death_is_final() -> void:
	assert_str(HeroAnim.next(HeroAnim.HIT, false, HeroAnim.DEATH, false)).is_equal(HeroAnim.DEATH)
	assert_str(HeroAnim.next(HeroAnim.DEATH, true, HeroAnim.HIT, true)).is_equal(HeroAnim.DEATH)
	assert_str(HeroAnim.next(HeroAnim.DEATH, true, &"", true)).is_equal(HeroAnim.DEATH)


func test_default_hero_has_every_clip() -> void:
	var hero: HeroData = load("res://resources/heroes/hero_default.tres")
	assert_object(hero.sprite_frames).is_not_null()
	for anim: StringName in [
		HeroAnim.IDLE,
		HeroAnim.RUN,
		HeroAnim.ATTACK,
		HeroAnim.HIT,
		HeroAnim.DEATH,
		HeroAnim.HUB_IDLE
	]:
		assert_bool(hero.sprite_frames.has_animation(anim)).is_true()
	assert_bool(hero.sprite_frames.get_animation_loop(HeroAnim.DEATH)).is_false()
	assert_bool(hero.sprite_frames.get_animation_loop(HeroAnim.RUN)).is_true()
