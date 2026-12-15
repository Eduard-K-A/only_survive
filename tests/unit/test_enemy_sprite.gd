# Enemy animation sets (art P1 step 4): sprite enemies play move/hit and leave a death corpse.
extends GdUnitTestSuite

const CHASER: String = "res://resources/enemies/enemy_chaser.tres"
const RUNNER: String = "res://resources/enemies/enemy_runner.tres"
const TANK: String = "res://resources/enemies/enemy_tank.tres"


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
