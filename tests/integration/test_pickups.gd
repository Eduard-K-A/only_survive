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
