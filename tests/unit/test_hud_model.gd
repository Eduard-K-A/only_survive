# HUD values (roadmap 3.9): bars, timer text, low-HP warning.
extends GdUnitTestSuite


func test_bars() -> void:
	var m: HudModel = HudModel.new()
	m.hp = 30
	m.max_hp = 120
	m.xp = 3
	m.xp_required = 6
	assert_float(m.hp_ratio()).is_equal(0.25)
	assert_float(m.xp_ratio()).is_equal(0.5)
	assert_str(m.hp_text()).is_equal("30/120")


func test_timer_rounds_up() -> void:
	var m: HudModel = HudModel.new()
	m.time_left_s = 44.2
	assert_str(m.time_text()).is_equal("0:45")
	m.time_left_s = 0.0
	assert_str(m.time_text()).is_equal("0:00")
	m.time_left_s = 61.0
	assert_str(m.time_text()).is_equal("1:01")


func test_low_hp_warning() -> void:
	var m: HudModel = HudModel.new()
	m.max_hp = 100
	m.hp = 24
	assert_bool(m.is_low_hp()).is_true()
	m.hp = 25
	assert_bool(m.is_low_hp()).is_false()
	m.hp = 0
	assert_bool(m.is_low_hp()).is_false()


func test_labels_use_numbers() -> void:
	var m: HudModel = HudModel.new()
	m.wave = 3
	m.level = 4
	assert_str(m.wave_text()).contains("3")
	assert_str(m.level_text()).contains("4")
