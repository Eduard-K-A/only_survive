# Combat effects (A-030): art data, one-shot lifetime, follow, warning rings and bolt sprites.
extends GdUnitTestSuite

const RUN_SCENE: PackedScene = preload("res://scenes/run/run.tscn")
const ART: VfxArt = preload("res://resources/vfx/vfx_art.tres")
const CLIPS: Array[StringName] = [
	&"bolt_fly",
	&"bolt_muzzle",
	&"bolt_impact",
	&"hit_spark",
	&"death_dust",
	&"heal",
	&"level_up",
	&"rare_sparkle",
	&"biome_wipe",
	&"elite_warn",
	&"boss_warn",
]


func before() -> void:
	GameFlow.switch_scenes = false
	Debug.forced_seed = 7


func after() -> void:
	GameFlow.switch_scenes = true
	Debug.forced_seed = -1


func _run() -> Run:
	var run: Run = auto_free(RUN_SCENE.instantiate()) as Run
	add_child(run)
	run.set_physics_process(false)
	return run


func test_art_has_every_approved_clip() -> void:
	assert_array(ART.validate()).is_empty()
	for clip: StringName in CLIPS:
		assert_bool(ART.frame_count(clip) > 0).is_true()
	assert_int(ART.frame_count(&"bolt_impact")).is_equal(5)
	assert_int(ART.atlas.get_height()).is_less_equal(4096)


func test_frames_loop_end_and_hold() -> void:
	var n: int = ART.frame_count(&"bolt_fly")
	var lap: float = n / ART.clip_fps(&"bolt_fly")
	assert_bool(ART.frame(&"bolt_fly", lap + 0.001, true) == ART.clips[&"bolt_fly"][0]).is_true()
	(
		assert_bool(ART.frame(&"hit_spark", ART.duration(&"hit_spark") + 0.01) == Vector4.ZERO)
		. is_true()
	)
	var last: Vector4 = ART.clips[&"boss_warn"][ART.frame_count(&"boss_warn") - 1]
	assert_bool(ART.frame_at(&"boss_warn", 1.0) == last).is_true()


func test_one_shot_ends_and_follow_tracks_the_anchor() -> void:
	var player: VfxPlayer = auto_free(VfxPlayer.new()) as VfxPlayer
	player.setup(ART)
	add_child(player)
	player.play(&"heal", Vector2.ZERO, 1.0, 0.0, true)
	player.play(&"hit_spark", Vector2(50, 50))
	player.step(0.01, Vector2(300, 200))
	assert_int(player.live_count()).is_equal(2)
	assert_int(player.get_node("SpriteBatch").count()).is_equal(2)
	player.step(ART.duration(&"hit_spark"), Vector2(300, 200))
	assert_int(player.live_count()).is_equal(1)  # the spark ended, the heal is longer
	player.step(ART.duration(&"heal"), Vector2.ZERO)
	assert_int(player.live_count()).is_equal(0)


func test_held_ring_draws_for_one_frame_only() -> void:
	var player: VfxPlayer = auto_free(VfxPlayer.new()) as VfxPlayer
	player.setup(ART)
	add_child(player)
	player.hold(&"elite_warn", Vector2.ZERO, 0.5, 160.0)
	player.step(0.016, Vector2.ZERO)
	assert_int(player.get_node("SpriteBatch").count()).is_equal(1)
	player.step(0.016, Vector2.ZERO)
	assert_int(player.get_node("SpriteBatch").count()).is_equal(0)


func test_bolts_are_sprites_and_shots_play_effects() -> void:
	var run: Run = _run()
	var hero: Vector2 = run.player.global_position
	var target: PackedVector2Array = [hero + Vector2(200, 0)]
	for i: int in 120:
		run.weapon.step(1.0 / 60.0, hero, target, run.stats)
		if run.weapon.live.size() > 0:
			break
	assert_int(run.weapon.live.size()).is_greater(0)
	assert_int(run.weapon.get_node("SpriteBatch").count()).is_equal(run.weapon.live.size())
	assert_int(run.vfx.live_count()).is_greater(0)  # the muzzle flash


func test_elite_spawn_shows_a_warning_ring() -> void:
	var run: Run = _run()
	assert_bool(run.spawner.draw_warning_rings).is_false()
	(
		run
		. spawner
		. _telegraphs
		. append(
			{
				"at": Vector2(100, 100),
				"left": 0.4,
				"total": 0.8,
				"stats": EnemyStats.new(),
			}
		)
	)
	var w: Array[Dictionary] = run.spawner.warnings()
	assert_int(w.size()).is_equal(1)
	assert_float(float(w[0]["ratio"])).is_equal_approx(0.5, 0.001)
	assert_bool(w[0]["boss"]).is_false()
