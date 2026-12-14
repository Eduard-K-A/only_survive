# Projectile pierce rules (roadmap 3.3): pierce N hits N + 1 enemies, never the same one twice.
extends GdUnitTestSuite


func test_no_pierce_hits_one_enemy() -> void:
	var p: ProjectileHits = ProjectileHits.new(0)
	assert_bool(p.try_hit(1)).is_true()
	assert_bool(p.is_spent()).is_true()
	assert_bool(p.try_hit(2)).is_false()


func test_pierce_two_hits_three_enemies() -> void:
	var p: ProjectileHits = ProjectileHits.new(2)
	for id: int in [1, 2, 3]:
		assert_bool(p.try_hit(id)).is_true()
	assert_bool(p.try_hit(4)).is_false()


func test_same_enemy_is_never_hit_twice() -> void:
	var p: ProjectileHits = ProjectileHits.new(3)
	assert_bool(p.try_hit(7)).is_true()
	assert_bool(p.try_hit(7)).is_false()
	assert_bool(p.is_spent()).is_false()


func test_reset_for_pool_reuse() -> void:
	var p: ProjectileHits = ProjectileHits.new(0)
	p.try_hit(1)
	p.reset(1)
	assert_bool(p.try_hit(1)).is_true()
	assert_bool(p.try_hit(2)).is_true()
	assert_bool(p.is_spent()).is_true()
