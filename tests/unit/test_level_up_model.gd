# Level-up flow (roadmap 3.8): offers, picks, queue, caps, fallback, same cards after pause.
extends GdUnitTestSuite

const BALANCE: BalanceConfig = preload("res://resources/balance_config.tres")

var _stats: StatAggregator
var _progress: LevelProgress
var _upgrades: RunUpgrades
var _machine: RunStateMachine
var _model: LevelUpModel
var _pool: Array[UpgradeData]


func before_test() -> void:
	var catalog: GameCatalog = GameCatalog.load_default()
	_pool = catalog.upgrades
	_stats = StatAggregator.new(catalog.hero, catalog.weapon)
	_progress = LevelProgress.new(BALANCE)
	_upgrades = RunUpgrades.new(_stats)
	_machine = RunStateMachine.new(BALANCE)
	_machine.start()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 5
	_model = LevelUpModel.new(_progress, _upgrades, _pool, rng, _machine)


func _level_up(times: int) -> void:
	for i: int in times:
		_progress.add_xp(_progress.xp_required())


func test_nothing_opens_without_a_level_up() -> void:
	_model.check()
	assert_bool(_model.is_open()).is_false()


func test_level_up_offers_three_distinct_cards_and_freezes() -> void:
	_level_up(1)
	_model.check()
	assert_int(_model.offer.size()).is_equal(3)
	var ids: Dictionary = {}
	for u: UpgradeData in _model.offer:
		ids[u.id] = true
	assert_int(ids.size()).is_equal(3)
	assert_bool(_machine.is_simulation_frozen()).is_true()


func test_pick_applies_stat_and_resumes() -> void:
	_level_up(1)
	_model.check()
	var chosen: UpgradeData = _model.offer[0]
	_model.pick(0)
	assert_int(_upgrades.stacks_of(chosen.id)).is_equal(1)
	assert_bool(_model.is_open()).is_false()
	assert_bool(_machine.is_simulation_frozen()).is_false()


func test_queued_level_ups_show_offers_in_a_row() -> void:
	_level_up(2)
	_model.check()
	_model.pick(0)
	assert_bool(_model.is_open()).is_true()
	_model.pick(0)
	assert_bool(_model.is_open()).is_false()


func test_offer_survives_pause_and_resume() -> void:
	_level_up(1)
	_model.check()
	var before: Array[UpgradeData] = _model.offer.duplicate()
	_machine.set_paused(true)
	_machine.set_paused(false)
	_model.check()
	assert_array(_model.offer).is_equal(before)
	assert_bool(_machine.is_simulation_frozen()).is_true()


func test_capped_upgrade_is_never_offered_and_fallback_fills() -> void:
	for u: UpgradeData in _pool:
		if not u.is_fallback and u.id != &"armor" and u.id != &"magnet":
			for i: int in u.max_stacks:
				_upgrades.apply(u)
	_level_up(1)
	_model.check()
	var ids: Array[StringName] = []
	for u: UpgradeData in _model.offer:
		ids.append(u.id)
	assert_array(ids).has_size(3).contains([&"armor", &"magnet", &"patch_up"])


func test_rows_show_next_stack() -> void:
	_level_up(1)
	_model.check()
	var row: Dictionary = _model.rows()[0]
	assert_str(str(row["stack"])).starts_with("1/")


func test_rows_carry_icon_and_rarity() -> void:
	_level_up(1)
	_model.check()
	for row: Dictionary in _model.rows():
		assert_object(row["icon"]).is_not_null()
		assert_int(int(row["rarity"])).is_between(0, 2)
