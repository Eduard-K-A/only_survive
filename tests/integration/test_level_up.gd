# Level-ups in the Run scene (roadmap 3.8): timer frozen while open, health upgrades apply now.
extends GdUnitTestSuite

const RUN_SCENE: PackedScene = preload("res://scenes/run/run.tscn")
const STEP: float = 1.0 / 60.0


func before() -> void:
	GameFlow.switch_scenes = false
	Debug.forced_seed = 3


func after() -> void:
	GameFlow.switch_scenes = true
	Debug.forced_seed = -1


func _run() -> Run:
	var run: Run = auto_free(RUN_SCENE.instantiate()) as Run
	add_child(run)
	run.set_physics_process(false)
	return run


func _upgrade(id: StringName) -> UpgradeData:
	return load("res://resources/upgrades/upg_%s.tres" % id) as UpgradeData


func test_wave_timer_holds_while_cards_are_open() -> void:
	var run: Run = _run()
	run.progress.add_xp(run.progress.xp_required())
	run.level_up.check()
	var left: float = run.machine.wave_time_left_s()
	for i: int in 120:
		run._physics_process(STEP)
	assert_float(run.machine.wave_time_left_s()).is_equal(left)


func test_vitality_raises_max_and_current_hp_and_heals() -> void:
	var run: Run = _run()
	run.health.take_hit(50.0)
	run.level_up.offer = [_upgrade(&"vitality")]
	run.level_up.pick(0)
	assert_int(run.health.max_hp).is_equal(120)
	assert_int(run.health.hp).is_equal(90)


func test_armor_reduces_next_hit() -> void:
	var run: Run = _run()
	run.level_up.offer = [_upgrade(&"armor")]
	run.level_up.pick(0)
	assert_int(run.health.take_hit(8.0)).is_equal(7)


func test_debug_level_up_cheat_opens_cards() -> void:
	var run: Run = _run()
	EventBus.debug_level_up.emit()
	assert_bool(run.level_up.is_open()).is_true()
	assert_int(run.progress.level).is_equal(2)
