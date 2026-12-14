# Wave banner model (roadmap 3.7): text, 1.5 s on screen, fade over the last 0.4 s.
extends GdUnitTestSuite


func test_start_and_clear_text() -> void:
	var m: WaveBannerModel = WaveBannerModel.new(1.5, 0.4)
	m.on_wave_started(3)
	assert_str(m.text).contains("3")
	m.on_wave_cleared(3, 12)
	assert_str(m.text).contains("3").contains("12")


func test_visible_then_fades_then_hidden() -> void:
	var m: WaveBannerModel = WaveBannerModel.new(1.5, 0.4)
	m.on_wave_started(1)
	assert_float(m.alpha()).is_equal(1.0)
	m.tick(1.3)
	assert_float(m.alpha()).is_equal_approx(0.5, 0.001)
	m.tick(0.3)
	assert_bool(m.is_visible()).is_false()
	assert_float(m.alpha()).is_equal(0.0)
