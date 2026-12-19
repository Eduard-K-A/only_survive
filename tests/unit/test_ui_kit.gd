# UI kit (A-033): config is complete, every upgrade has its icon, rarity colours follow the bible.
extends GdUnitTestSuite


func test_config_is_valid() -> void:
	assert_array(Array(UiKit.config().validate())).is_empty()


func test_every_upgrade_has_an_icon() -> void:
	var catalog: GameCatalog = GameCatalog.load_default()
	for u: UpgradeData in catalog.upgrades:
		assert_object(u.icon).override_failure_message("%s has no icon" % u.id).is_not_null()
	for p: PermanentUpgradeData in catalog.permanent:
		assert_object(p.icon).override_failure_message("%s has no icon" % p.id).is_not_null()


func test_rarity_colors_follow_the_bible() -> void:
	assert_str(UiKit.rarity_color(UpgradeData.Rarity.COMMON).to_html(false)).is_equal("b6b5b1")
	assert_str(UiKit.rarity_color(UpgradeData.Rarity.RARE).to_html(false)).is_equal("53bceb")
	assert_str(UiKit.rarity_color(UpgradeData.Rarity.EPIC).to_html(false)).is_equal("8b50d8")
	assert_str(UiKit.rarity_color(99).to_html(false)).is_equal("f4c84a")


func test_theme_uses_the_inked_button_frames() -> void:
	var c: UiKitConfig = UiKit.config()
	var normal: StyleBoxTexture = (
		UiKit.theme().get_stylebox(&"normal", &"Button") as StyleBoxTexture
	)
	assert_object(normal.texture).is_same(c.button_default)
	assert_float(normal.texture_margin_left).is_equal(float(c.button_margins.x))
	var disabled: StyleBoxTexture = (
		UiKit.theme().get_stylebox(&"disabled", &"Button") as StyleBoxTexture
	)
	assert_object(disabled.texture).is_same(c.button_disabled)


func test_v2_primary_uses_its_own_art() -> void:
	var c: UiKitConfig = UiKit.config()
	var b: Button = auto_free(Button.new())
	UiKit.make_primary(b)
	var normal: StyleBoxTexture = b.get_theme_stylebox(&"normal") as StyleBoxTexture
	assert_object(normal.texture).is_same(c.button_primary_default)
	assert_float(normal.texture_margin_top).is_equal(float(c.button_margins.y))


func test_v2_frames_are_all_set() -> void:
	var c: UiKitConfig = UiKit.config()
	for t: Texture2D in [
		c.panel_stone,
		c.card_wide,
		c.tab_selected,
		c.tab_idle,
		c.chip,
		c.toggle_track,
		c.knob,
		c.joystick_base,
		c.toast_frame,
		c.badge,
		c.label_parchment,
		c.socket,
		c.divider,
	]:
		assert_object(t).is_not_null()
