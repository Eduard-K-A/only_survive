# Pickups in the Run scene (roadmap 3.6): kill -> XP gem -> collect -> XP; coins with gain;
# frozen while paused; pool limit merges instead of losing XP.
extends GdUnitTestSuite

const RUN_SCENE: PackedScene = preload("res://scenes/run/run.tscn")
const STEP: float = 1.0 / 60.0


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


func _step_pickups(run: Run, frames: int) -> void:
	for i: int in frames:
		run.pickups.step(
			STEP, run.player.global_position, run.stats.get_stat(Stats.PICKUP_RADIUS), 32.0
		)


func test_kill_drops_xp_gem_at_enemy() -> void:
	var run: Run = _run()
	var at: Vector2 = run.player.global_position + Vector2(300, 0)
	var enemy: EnemyController = run.spawner.spawn_now(&"tank", 1, false, at)
	enemy.take_damage(10000.0)
	var gem: int = run.pickups.kinds.find(PickupSystem.XP)
	assert_int(gem).is_greater_equal(0)
	assert_int(run.pickups.amounts[gem]).is_equal(4)
	assert_vector(run.pickups.positions[gem]).is_equal(at)


func test_gem_out_of_range_stays_then_flies_when_hero_is_near() -> void:
	var run: Run = _run()
	var hero: Vector2 = run.player.global_position
	run.pickups.drop(PickupSystem.XP, 3, hero + Vector2(200, 0))
	_step_pickups(run, 30)
	assert_int(run.pickups.count()).is_equal(1)
	run.player.global_position = hero + Vector2(150, 0)
	_step_pickups(run, 30)
	assert_int(run.pickups.count()).is_equal(0)
	assert_int(run.progress.total_xp).is_equal(3)


func test_coins_go_to_run_wallet() -> void:
	var run: Run = _run()
	run.pickups.drop(PickupSystem.COIN, 5, run.player.global_position)
	_step_pickups(run, 1)
	assert_int(Economy.wallet.coins).is_equal(5)


func test_enough_xp_queues_a_level_up() -> void:
	var run: Run = _run()
	run.pickups.drop(PickupSystem.XP, run.progress.xp_required(), run.player.global_position)
	_step_pickups(run, 1)
	assert_int(run.progress.level).is_equal(2)
	# The queued level-up opens the cards at once (3.8).
	assert_bool(run.level_up.is_open()).is_true()


func test_paused_run_does_not_collect() -> void:
	var run: Run = _run()
	run.pickups.drop(PickupSystem.XP, 3, run.player.global_position)
	run.machine.set_paused(true)
	for i: int in 30:
		run._physics_process(STEP)
	assert_int(run.pickups.count()).is_equal(1)


func test_full_pool_merges_xp_into_oldest_gem() -> void:
	var run: Run = _run()
	var far: Vector2 = Vector2(10, 10)
	for i: int in _pool_size():
		run.pickups.drop(PickupSystem.XP, 1, far)
	run.pickups.drop(PickupSystem.XP, 5, far)
	assert_int(run.pickups.count()).is_equal(_pool_size())
	assert_int(run.pickups.amounts[0]).is_equal(6)


func _pool_size() -> int:
	return Run.BALANCE.max_live_pickups


func test_item_drops_as_pickup_and_goes_to_wallet_when_collected() -> void:
	var run: Run = _run()
	var id: StringName = run.catalog.equipment.keys()[0]
	var items_before: int = Economy.wallet.items.size()
	run.pickups.drop_item(id, 1, run.player.global_position + Vector2(300, 0))
	assert_int(run.pickups.kinds.count(PickupSystem.ITEM)).is_equal(1)
	assert_int(Economy.wallet.items.size()).is_equal(items_before)
	run.player.global_position += Vector2(300, 0)
	_step_pickups(run, 1)
	assert_int(Economy.wallet.items.size()).is_equal(items_before + 1)
	assert_int(int(Economy.wallet.items[-1]["rarity"])).is_equal(1)


func test_item_on_full_ground_is_collected_at_once() -> void:
	var run: Run = _run()
	for i: int in _pool_size():
		run.pickups.drop(PickupSystem.XP, 1, Vector2(10, 10))
	var before: int = Economy.wallet.items.size()
	run.pickups.drop_item(run.catalog.equipment.keys()[0], 0, Vector2(10, 10))
	assert_int(run.pickups.count()).is_equal(_pool_size())
	assert_int(Economy.wallet.items.size()).is_equal(before + 1)


func test_pickups_draw_as_atlas_sprites_above_enemies() -> void:
	var run: Run = _run()
	var far: Vector2 = run.player.global_position + Vector2(800, 0)
	run.pickups.drop(PickupSystem.XP, 1, far)
	run.pickups.drop(PickupSystem.XP, 4, far + Vector2(0, 40))
	run.pickups.drop(PickupSystem.XP, 15, far + Vector2(0, 80))
	run.pickups.drop(PickupSystem.COIN, 3, far + Vector2(0, 120))
	run.pickups.drop_item(&"helmet_basic", 2, far + Vector2(0, 160))
	assert_array([0, 1, 2, 3, 4].map(run.pickups.art_of)).is_equal(
		[&"xp_s", &"xp_m", &"xp_l", &"coin", &"item_epic"]
	)
	_step_pickups(run, 1)
	assert_int(run.pickups.get_node("SpriteBatch").count()).is_equal(5)
	assert_int(run.pickups.z_index).is_greater(0)
	assert_int(run.pickups.z_index).is_less(run.player.z_index)


func test_pickup_art_lands_then_idles_then_stretches_when_flying() -> void:
	var art: PickupArt = Run.PICKUP_ART
	assert_array(art.validate()).is_empty()
	var land_s: float = art.clip_seconds(&"coin", &"land", art.land_fps)
	assert_float(land_s).is_equal_approx(3.0 / art.land_fps, 0.001)
	var land_last: Vector4 = art.frame(&"coin", &"land", 99.0, art.land_fps, false)
	assert_bool(land_last == art.clips[&"coin_land"][2]).is_true()  # holds the settle frame
	var idle: Vector4 = art.frame(&"coin", &"idle", 7.0 / art.idle_fps, art.idle_fps, true)
	assert_bool(idle == art.clips[&"coin_idle"][1]).is_true()  # 7 wraps to frame 1 of 6
	for id: StringName in art.quad_px:
		for clip: String in ["idle", "land", "magnet"]:
			assert_bool(art.clips.has(StringName(str(id) + "_" + clip))).is_true()


func test_heart_heals_on_pickup_and_waits_at_full_hp() -> void:
	var run: Run = _run()
	var hero: Vector2 = run.player.global_position
	run.pickups.drop(PickupSystem.HEAL, Run.BALANCE.heal_amount, hero + Vector2(20, 0))
	for i: int in 30:
		run.pickups.step(STEP, hero, run.stats.get_stat(Stats.PICKUP_RADIUS), 32.0, false)
	assert_int(run.pickups.heal_count()).is_equal(1)  # full HP: left on the ground
	run.health.hp = run.health.max_hp - 50
	for i: int in 30:
		run.pickups.step(STEP, hero, run.stats.get_stat(Stats.PICKUP_RADIUS), 32.0, true)
	assert_int(run.pickups.heal_count()).is_equal(0)
	assert_int(run.health.hp).is_equal(run.health.max_hp - 50 + Run.BALANCE.heal_amount)
