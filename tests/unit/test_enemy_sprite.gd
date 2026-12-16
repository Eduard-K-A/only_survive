# Enemy animation sets (art P1 step 4): sprite enemies play move/hit and leave a death corpse.
extends GdUnitTestSuite

const CHASER: String = "res://resources/enemies/enemy_chaser.tres"
const RUNNER: String = "res://resources/enemies/enemy_runner.tres"
const TANK: String = "res://resources/enemies/enemy_tank.tres"
const ELITE: String = "res://resources/enemies/enemy_elite.tres"


func _stats(with_frames: bool) -> EnemyStats:
	var data: EnemyData = load(CHASER) as EnemyData
	var s: EnemyStats = EnemyStats.new()
	s.id = data.id
	s.hp = 10.0
	s.speed = data.speed
	s.radius_px = data.radius_px
	s.sprite_frames = data.sprite_frames if with_frames else null
	s.sprite_scale = data.sprite_scale
	s.sprite_offset_px = data.sprite_offset_px
	s.death_fade_s = data.death_fade_s
	return s


func test_chaser_has_every_clip() -> void:
	_assert_clips((load(CHASER) as EnemyData).sprite_frames)


func test_runner_has_every_clip() -> void:
	_assert_clips((load(RUNNER) as EnemyData).sprite_frames)


func test_tank_has_every_clip() -> void:
	_assert_clips((load(TANK) as EnemyData).sprite_frames)


func test_elite_has_every_clip_and_the_lunge_clips() -> void:
	var frames: SpriteFrames = (load(ELITE) as EnemyData).sprite_frames
	_assert_clips(frames)
	for clip: StringName in [EnemyController.ANIM_TELEGRAPH, EnemyController.ANIM_ATTACK]:
		assert_bool(frames.has_animation(clip)).is_true()
		assert_bool(frames.get_animation_loop(clip)).is_false()


func _elite_stats() -> EnemyStats:
	var rules: SpawnRules = SpawnRules.new(
		load("res://resources/waves/wave_table.tres"),
		load("res://resources/balance_config.tres"),
		RandomNumberGenerator.new()
	)
	return rules.enemy_stats(load(ELITE) as EnemyData, 1, true)


func test_elite_winds_up_then_dashes_straight_then_cools_down() -> void:
	var enemy: EnemyController = auto_free(EnemyController.new())
	add_child(enemy)
	var s: EnemyStats = _elite_stats()
	enemy.spawn(s, Vector2.ZERO, 0.08)
	var target: Vector2 = Vector2(-200, 0)  # inside the 260 px range
	enemy.step(0.016, target)
	assert_int(enemy.lunge_state()).is_equal(EnemyController.Lunge.WINDUP)
	assert_bool(enemy.facing_left()).is_true()
	var is_sprite: Callable = func(n: Node) -> bool: return n is AnimatedSprite2D
	var sprite: AnimatedSprite2D = enemy.get_children().filter(is_sprite)[0]
	assert_str(sprite.animation).is_equal(EnemyController.ANIM_TELEGRAPH)
	assert_bool(sprite.flip_h).is_false()  # the telegraph art already faces left
	# Stands still through the wind-up; a hit does not cancel it.
	enemy.take_damage(1.0)
	var steps: int = 0
	while enemy.lunge_state() == EnemyController.Lunge.WINDUP and steps < 100:
		enemy.step(0.05, target)
		steps += 1
	assert_int(steps).is_between(12, 13)  # 0.6 s at 0.05 s, float rounding
	assert_vector(enemy.global_position).is_equal(Vector2.ZERO)
	assert_int(enemy.lunge_state()).is_equal(EnemyController.Lunge.DASH)
	assert_float(enemy.contact_damage()).is_equal_approx(s.contact_damage * 1.5, 0.001)
	# The dash is a straight line: moving the target does not steer it.
	steps = 0
	while enemy.lunge_state() == EnemyController.Lunge.DASH and steps < 100:
		enemy.step(0.05, Vector2(0, 500))
		steps += 1
	assert_float(enemy.global_position.y).is_equal_approx(0.0, 0.001)
	assert_float(enemy.global_position.x).is_less(-140.0)
	assert_int(enemy.lunge_state()).is_equal(EnemyController.Lunge.CHASE)
	assert_float(enemy.contact_damage()).is_equal_approx(s.contact_damage, 0.001)
	# Cooldown: no new wind-up right away.
	enemy.step(0.016, enemy.global_position + Vector2(-50, 0))
	assert_int(enemy.lunge_state()).is_equal(EnemyController.Lunge.CHASE)


func test_enemy_without_lunge_never_winds_up() -> void:
	var enemy: EnemyController = auto_free(EnemyController.new())
	add_child(enemy)
	enemy.spawn(_stats(true), Vector2.ZERO, 0.08)
	enemy.step(0.016, Vector2(-10, 0))
	assert_int(enemy.lunge_state()).is_equal(EnemyController.Lunge.CHASE)


func _assert_clips(frames: SpriteFrames) -> void:
	assert_object(frames).is_not_null()
	for clip: StringName in [
		EnemyController.ANIM_MOVE, EnemyController.ANIM_HIT, EnemyController.ANIM_DEATH
	]:
		assert_bool(frames.has_animation(clip)).is_true()
	assert_bool(frames.get_animation_loop(EnemyController.ANIM_MOVE)).is_true()
	assert_bool(frames.get_animation_loop(EnemyController.ANIM_DEATH)).is_false()


func test_sprite_enemy_moves_hits_and_faces_its_target() -> void:
	var enemy: EnemyController = auto_free(EnemyController.new())
	add_child(enemy)
	enemy.spawn(_stats(true), Vector2.ZERO, 0.08)
	assert_bool(enemy.has_sprite()).is_true()
	enemy.step(0.016, Vector2(-100, 0))
	assert_bool(enemy.facing_left()).is_true()
	assert_bool(enemy.take_damage(1.0)).is_false()
	var is_sprite: Callable = func(n: Node) -> bool: return n is AnimatedSprite2D
	var sprite: AnimatedSprite2D = enemy.get_children().filter(is_sprite)[0]
	assert_str(sprite.animation).is_equal(EnemyController.ANIM_HIT)


func test_enemy_without_frames_stays_a_shape() -> void:
	var enemy: EnemyController = auto_free(EnemyController.new())
	add_child(enemy)
	enemy.spawn(_stats(false), Vector2.ZERO, 0.08)
	assert_bool(enemy.has_sprite()).is_false()


func test_corpse_plays_death_where_the_enemy_fell() -> void:
	var corpse: EnemyCorpse = auto_free(EnemyCorpse.new())
	add_child(corpse)
	corpse.start(_stats(true), Vector2(40, 50), true)
	assert_str(corpse.animation).is_equal(EnemyController.ANIM_DEATH)
	assert_bool(corpse.flip_h).is_true()
	assert_vector(corpse.global_position).is_equal(Vector2(40, 50))


func test_offset_mirrors_with_facing() -> void:
	var enemy: EnemyController = auto_free(EnemyController.new())
	add_child(enemy)
	var s: EnemyStats = _stats(true)
	enemy.spawn(s, Vector2.ZERO, 0.08)
	var is_sprite: Callable = func(n: Node) -> bool: return n is AnimatedSprite2D
	var sprite: AnimatedSprite2D = enemy.get_children().filter(is_sprite)[0]
	assert_float(sprite.offset.x).is_equal(s.sprite_offset_px.x)
	enemy.step(0.016, Vector2(-100, 0))
	assert_float(sprite.offset.x).is_equal(-s.sprite_offset_px.x)
	var corpse: EnemyCorpse = auto_free(EnemyCorpse.new())
	add_child(corpse)
	corpse.start(s, Vector2.ZERO, true)
	assert_float(corpse.offset.x).is_equal(-s.sprite_offset_px.x)
