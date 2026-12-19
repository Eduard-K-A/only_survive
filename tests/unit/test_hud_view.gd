# HUD views on UI kit v2 (plan P1-ui-kit-v2-wiring step 3): they build without errors, the
# pause knob is a full touch target, and the toast and banner wear their v2 frames.
extends GdUnitTestSuite

const MIN_TOUCH_PX: float = 96.0


func _model() -> HudModel:
	var m: HudModel = HudModel.new()
	m.hp = 28
	m.max_hp = 200
	m.low_hp_ratio = 0.25
	m.wave = 2
	m.boss_ratio = 0.5
	m.boss_name_key = "ENEMY_BOSS_NAME"
	return m


func test_hud_builds_with_a_full_size_pause_knob() -> void:
	var hud: Hud = auto_free(Hud.new())
	add_child(hud)
	hud.setup(_model())
	await get_tree().process_frame
	var pause: Button = hud.get_node("PauseButton") as Button
	assert_float(pause.offset_right - pause.offset_left).is_greater_equal(MIN_TOUCH_PX)
	assert_float(pause.offset_bottom - pause.offset_top).is_greater_equal(MIN_TOUCH_PX)


func test_hud_mirrors_the_pause_knob_for_left_handed_play() -> void:
	var hud: Hud = auto_free(Hud.new())
	add_child(hud)
	hud.setup(_model(), true)
	var pause: Button = hud.get_node("PauseButton") as Button
	assert_float(pause.anchor_left).is_equal(0.0)


func test_toast_and_banner_use_the_v2_frames() -> void:
	var kit: UiKitConfig = UiKit.config()
	var toast: ToastView = auto_free(ToastView.new())
	add_child(toast)
	toast.setup(ToastQueue.new(3, 0.5))
	var t: StyleBoxTexture = toast.get_theme_stylebox(&"normal") as StyleBoxTexture
	assert_object(t.texture).is_same(kit.toast_frame)
	var banner: WaveBanner = auto_free(WaveBanner.new())
	add_child(banner)
	banner.setup(WaveBannerModel.new(1.0, 0.5))
	var b: StyleBoxTexture = banner.get_theme_stylebox(&"normal") as StyleBoxTexture
	assert_object(b.texture).is_same(kit.label_parchment)
