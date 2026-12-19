class_name Hub
extends Control
## Camp (roadmap 4.9, UI kit v2 Figma "Camp"): coin and diamond chips, a settings knob, the
## title on parchment, the hero in lantern light, the best run (tap for Records), PLAY, and Gear
## and Upgrades buttons (badge: upgrades you can buy). Gear, Upgrades, Records and Settings open
## as their own screens over the camp with a close knob; Android Back closes them.
## Draws HubModel and forwards presses; holds no game rules. Every label is a tr() key (D-053).

## Emitted with the open tab and slot after every rebuild, so tests can follow navigation.
signal refreshed

const MARGIN: int = 48
const SPACING: int = 24
const BUTTON_HEIGHT: int = 120
const PLAY_HEIGHT: int = 200
const FONT_SIZE: int = 40
const SHOP_ROW_HEIGHT: int = 150
## Tint of the row just bought, for one redraw.
const SAVE_DEBOUNCE_S: float = 0.5
const SLIDER_STEP: float = 0.05
const PREVIEW_COLOR: Color = Color(1.0, 1.0, 1.0, 0.3)
const CONTROLS: ControlsConfig = preload("res://resources/controls_config.tres")
const BOUGHT_FLASH: Color = Color(0.7, 1.0, 0.7)
## Hero shown in the Hub (hub idle): box height and sprite scale (frames are 2x).
const HERO_BOX_HEIGHT: int = 560
const HERO_SCALE: float = 1.6
const CHIP_HEIGHT: int = 88
const KNOB_SIZE: int = 120
const TITLE_FONT_SIZE: int = 56
const SCREEN_TITLE_FONT_SIZE: int = 64
const BEST_HEIGHT: int = 170
const BADGE_SIZE: int = 72
const INK: Color = Color("#171719")

var model: HubModel
var catalog: GameCatalog

var _coin_label: Label
var _diamond_label: Label
var _best: Button
var _badge: TextureRect
var _badge_label: Label
var _screen: Control
var _screen_title: Label
var _stats_grid: GridContainer
var _content: VBoxContainer
var _buying: bool = false
var _just_bought: StringName = &""
## Item whose detail is open in the equip list, or &"".
var _open_item: StringName = &""
var _settings: SettingsModel
var _save_timer: Timer
## 0 = no reset asked, 1 = first confirm shown, 2 = second confirm shown.
var _reset_step: int = 0
var _hero_sprite: AnimatedSprite2D


func _ready() -> void:
	GameFlow.boot()
	catalog = GameCatalog.load_default()
	model = HubModel.new(catalog, Profile.data)
	theme = UiKit.theme()
	_build_frame()
	EventBus.currency_changed.connect(_on_currency_changed)
	GameFlow.back_requested_in_hub.connect(press_close)
	refresh()


## Rebuilds every changing part from the model. Cheap: the Hub has a few dozen nodes.
func refresh() -> void:
	_coin_label.text = str(model.coins())
	_diamond_label.text = str(int(Profile.data["wallet"].get("diamonds", 0)))
	_best.text = tr("UI_BEST_WAVE_N") % model.best_wave()
	var buyable: int = 0
	for row: ShopModel.Row in ShopModel.rows(Profile.data, catalog.permanent):
		if row.state == ShopModel.State.BUYABLE:
			buyable += 1
	_badge.visible = buyable > 0
	_badge_label.text = str(buyable)
	_screen.visible = model.is_screen_open()
	GameFlow.hub_screen_open = model.is_screen_open()
	_screen_title.text = tr(HubModel.tab_key(model.tab)).to_upper()
	_stats_grid.visible = model.tab == HubModel.Tab.EQUIPMENT
	_fill_stats()
	_clear(_content)
	match model.tab:
		HubModel.Tab.EQUIPMENT:
			_fill_equipment()
		HubModel.Tab.UPGRADES:
			_fill_upgrades()
		HubModel.Tab.STATS:
			_fill_records()
		HubModel.Tab.SETTINGS:
			_fill_settings()
	refreshed.emit()


func press_play() -> void:
	EventBus.play_requested.emit()


func press_tab(t: HubModel.Tab) -> void:
	model.select_tab(t)
	refresh()


## Close knob and Android Back: back to the camp.
func press_close() -> void:
	_open_item = &""
	_reset_step = 0
	model.close_screen()
	refresh()


func press_slot(slot: EquipmentData.Slot) -> void:
	model.open_equip_list(slot)
	refresh()


func press_item(item: EquipmentData) -> void:
	if model.choose_item(item):
		Profile.save()
	_open_item = &""
	refresh()


func press_clear_slot(slot: EquipmentData.Slot) -> void:
	model.clear_slot(slot)
	Profile.save()
	_open_item = &""
	refresh()


func press_buy(upgrade: PermanentUpgradeData) -> void:
	# Economy owns the purchase (wallet check, atomic save); the Hub only redraws after.
	# The lock stops a double tap from buying twice while the save is in progress.
	if _buying:
		return
	_buying = true
	if Economy.purchase_permanent(upgrade) == PermanentShop.Outcome.OK:
		_just_bought = upgrade.id
	_buying = false
	refresh()


func _build_frame() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var kit: UiKitConfig = UiKit.config()
	_add_backdrop(self, kit.camp_dim)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(margin)
	SafeArea.apply_margins(margin, MARGIN)
	var root: VBoxContainer = VBoxContainer.new()
	root.add_theme_constant_override("separation", SPACING)
	margin.add_child(root)

	var top: HBoxContainer = HBoxContainer.new()
	top.add_theme_constant_override("separation", SPACING)
	root.add_child(top)
	_coin_label = _chip(top, kit.coin_icon)
	_diamond_label = _chip(top, kit.diamond_icon)
	var gap: Control = Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(gap)
	var gear: Button = _knob(KnobGlyph.Kind.GEAR, press_tab.bind(HubModel.Tab.SETTINGS))
	gear.name = "SettingsKnob"
	top.add_child(gear)

	var title: Label = _label(tr("UI_TITLE"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.custom_minimum_size.y = kit.label_parchment.get_height()
	title.add_theme_font_size_override("font_size", UiText.px(TITLE_FONT_SIZE))
	title.add_theme_color_override("font_color", INK)
	title.add_theme_stylebox_override("normal", UiKit.frame(kit.label_parchment, kit.label_margins))
	UiKit.make_title(title)
	var title_row: CenterContainer = CenterContainer.new()
	title.custom_minimum_size.x = kit.label_parchment.get_width()
	title_row.add_child(title)
	root.add_child(title_row)
	_add_hero(root)
	if GameFlow.recovered_on_launch:
		# Shown once: the last run was banked after the app closed mid-run (D-041).
		GameFlow.recovered_on_launch = false
		var note: Label = _label(tr("UI_RECOVERED_RUN"))
		note.name = "RecoveredNote"
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		root.add_child(note)
	_best = _button("", press_tab.bind(HubModel.Tab.STATS))
	_best.name = "BestRun"
	_best.custom_minimum_size = Vector2(kit.panel.get_width(), BEST_HEIGHT)
	var best_style: StyleBoxTexture = UiKit.frame(kit.panel, kit.panel_margins)
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed"]:
		_best.add_theme_stylebox_override(state, best_style)
	var best_row: CenterContainer = CenterContainer.new()
	best_row.add_child(_best)
	root.add_child(best_row)
	var fill: Control = Control.new()
	fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(fill)

	var play: Button = _button(tr("UI_PLAY"), press_play)
	play.name = "PlayButton"
	play.custom_minimum_size.y = PLAY_HEIGHT
	UiKit.make_primary(play)
	root.add_child(play)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", SPACING)
	root.add_child(row)
	for t: HubModel.Tab in [HubModel.Tab.EQUIPMENT, HubModel.Tab.UPGRADES]:
		var b: Button = _button(tr(HubModel.tab_key(t)), press_tab.bind(t))
		b.name = "Open_%s" % HubModel.Tab.keys()[t]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)
		if t == HubModel.Tab.UPGRADES:
			_add_badge(b)
	_build_screen()


## The screen that opens over the camp: backdrop, close knob and title, content list.
func _build_screen() -> void:
	_screen = Control.new()
	_screen.name = "Screen"
	_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_screen)
	_add_backdrop(_screen, UiKit.config().scrim.a + 0.15)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	_screen.add_child(margin)
	SafeArea.apply_margins(margin, MARGIN)
	var root: VBoxContainer = VBoxContainer.new()
	root.add_theme_constant_override("separation", SPACING)
	margin.add_child(root)
	var head: HBoxContainer = HBoxContainer.new()
	head.add_theme_constant_override("separation", SPACING)
	root.add_child(head)
	var close: Button = _knob(KnobGlyph.Kind.CROSS, press_close)
	close.name = "CloseButton"
	head.add_child(close)
	_screen_title = _label("")
	_screen_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_screen_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_screen_title.add_theme_font_size_override("font_size", UiText.px(SCREEN_TITLE_FONT_SIZE))
	UiKit.make_title(_screen_title)
	head.add_child(_screen_title)
	var balance: Control = Control.new()
	balance.custom_minimum_size.x = KNOB_SIZE
	head.add_child(balance)
	_stats_grid = GridContainer.new()
	_stats_grid.columns = 2
	root.add_child(_stats_grid)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_content)


## Forest ground tiled under Ink Black at `dim` alpha (Figma camp backdrop).
func _add_backdrop(parent: Control, dim: float) -> void:
	var kit: UiKitConfig = UiKit.config()
	var ground: TextureRect = TextureRect.new()
	ground.texture = kit.camp_ground
	ground.stretch_mode = TextureRect.STRETCH_TILE
	ground.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(ground)
	var shade: ColorRect = ColorRect.new()
	shade.color = Color(kit.scrim, clampf(dim, 0.0, 1.0))
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(shade)


## A currency chip in the top row; returns its number label.
func _chip(parent: HBoxContainer, icon_texture: Texture2D) -> Label:
	var kit: UiKitConfig = UiKit.config()
	var chip: PanelContainer = PanelContainer.new()
	chip.add_theme_stylebox_override(
		&"panel", UiKit.frame(kit.chip, kit.control_margins, 0, kit.tile_rails)
	)
	chip.custom_minimum_size = Vector2(0, CHIP_HEIGHT)
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(chip)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", SPACING)
	chip.add_child(row)
	var icon: TextureRect = TextureRect.new()
	icon.texture = icon_texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(kit.currency_icon_px, kit.currency_icon_px)
	row.add_child(icon)
	var label: Label = _label("")
	label.custom_minimum_size.x = 140
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(label)
	return label


## Round knob button with an inked glyph (gear, cross).
func _knob(kind: KnobGlyph.Kind, on_press: Callable) -> Button:
	var b: Button = Button.new()
	b.custom_minimum_size = Vector2(KNOB_SIZE, KNOB_SIZE)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var knob: StyleBoxTexture = StyleBoxTexture.new()
	knob.texture = UiKit.config().knob
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus"]:
		b.add_theme_stylebox_override(state, knob)
	b.draw.connect(KnobGlyph.paint.bind(b, kind))
	b.pressed.connect(on_press)
	return b


## Count badge on the top-right corner of `parent`.
func _add_badge(parent: Button) -> void:
	_badge = TextureRect.new()
	_badge.name = "Badge"
	_badge.texture = UiKit.config().badge
	_badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_badge.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_badge.offset_left = -BADGE_SIZE * 0.75
	_badge.offset_right = BADGE_SIZE * 0.25
	_badge.offset_top = -BADGE_SIZE * 0.35
	_badge.offset_bottom = BADGE_SIZE * 0.65
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(_badge)
	_badge_label = Label.new()
	_badge_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_badge_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_badge_label.add_theme_font_size_override("font_size", UiText.px(FONT_SIZE - 6))
	_badge_label.add_theme_color_override("font_color", INK)
	_badge.add_child(_badge_label)


func _add_hero(root: VBoxContainer) -> void:
	if catalog.hero.sprite_frames == null:
		return
	var kit: UiKitConfig = UiKit.config()
	var box: Control = Control.new()
	box.custom_minimum_size = Vector2(0, HERO_BOX_HEIGHT)
	root.add_child(box)
	var glow: TextureRect = TextureRect.new()
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(kit.lantern_glow_color, kit.lantern_glow_alpha))
	grad.set_color(1, Color(kit.lantern_glow_color, 0.0))
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	glow.texture = tex
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.size = Vector2.ONE * kit.lantern_glow_px
	box.add_child(glow)
	_hero_sprite = AnimatedSprite2D.new()
	_hero_sprite.sprite_frames = catalog.hero.sprite_frames
	_hero_sprite.scale = Vector2.ONE * HERO_SCALE
	box.add_child(_hero_sprite)
	box.resized.connect(
		func() -> void:
			var mid: Vector2 = box.size / 2.0
			_hero_sprite.position = mid
			glow.position = mid - glow.size / 2.0
	)
	_hero_sprite.play(HeroAnim.HUB_IDLE)


func _fill_stats() -> void:
	_clear(_stats_grid)
	var stats: StatAggregator = model.stats()
	for stat: StringName in HubModel.STAT_ROWS:
		_stats_grid.add_child(_label(tr(HubModel.stat_key(stat))))
		_stats_grid.add_child(_label(HubModel.format_stat(stat, stats.get_stat(stat))))


func _fill_equipment() -> void:
	if model.open_slot >= 0:
		_fill_equip_list(model.open_slot as EquipmentData.Slot)
		return
	for slot: EquipmentData.Slot in EquipmentData.EXPOSED_SLOTS:
		var id: StringName = model.equipped_in(slot)
		var item_name: String = tr("UI_EMPTY")
		if catalog.equipment.has(id):
			item_name = tr(catalog.equipment[id].name_key)
		var text: String = "%s: %s" % [tr(HubModel.slot_key(slot)), item_name]
		_content.add_child(_button(text, press_slot.bind(slot)))


func _fill_equip_list(slot: EquipmentData.Slot) -> void:
	_content.add_child(_label(tr(HubModel.slot_key(slot))))
	var rows: Array[InventoryModel.Entry] = InventoryModel.entries(
		Profile.data, catalog.equipment, slot
	)
	if _open_item != &"":
		for e: InventoryModel.Entry in rows:
			if e.item.id == _open_item:
				_fill_item_detail(e)
				return
		_open_item = &""
	if rows.is_empty():
		_content.add_child(_label(tr("UI_NO_ITEMS")))
	for e: InventoryModel.Entry in rows:
		var note: String = tr("UI_EQUIPPED")
		if not e.equipped:
			note = tr("UI_VS_EQUIPPED") % InventoryModel.amount_text(e.item.primary_op, e.delta)
		var text: String = (
			"%s  %s\n%s   %s" % [_rarity_text(e.rarity), tr(e.item.name_key), e.primary_text, note]
		)
		var b: Button = _button(text, press_open_item.bind(e.item.id))
		b.name = "Item_%s" % e.item.id
		b.custom_minimum_size.y = SHOP_ROW_HEIGHT
		_content.add_child(b)
	_content.add_child(_button(tr("UI_UNEQUIP"), press_clear_slot.bind(slot)))
	_content.add_child(_button(tr("UI_BACK"), _close_list))


## Item detail: rarity (symbol and label, not colour alone), both bonuses, Equip or Unequip.
func _fill_item_detail(e: InventoryModel.Entry) -> void:
	_content.add_child(_label(tr(e.item.name_key)))
	_content.add_child(_label(_rarity_text(e.rarity)))
	_content.add_child(_label(e.primary_text))
	if e.secondary_text != "":
		_content.add_child(_label(e.secondary_text))
	if e.equipped:
		var off: Button = _button(tr("UI_UNEQUIP"), press_clear_slot.bind(e.item.slot))
		off.name = "UnequipButton"
		_content.add_child(off)
	else:
		var on: Button = _button(tr("UI_EQUIP"), press_item.bind(e.item))
		on.name = "EquipButton"
		_content.add_child(on)
	_content.add_child(_button(tr("UI_BACK"), press_open_item.bind(&"")))


func press_open_item(id: StringName) -> void:
	_open_item = id
	refresh()


static func _rarity_text(rarity: int) -> String:
	return "%s %s" % [tr_static("UI_RARITY_ICON_%d" % rarity), tr_static("UI_RARITY_%d" % rarity)]


static func tr_static(key: String) -> String:
	return TranslationServer.translate(key)


func _fill_upgrades() -> void:
	for row: ShopModel.Row in ShopModel.rows(Profile.data, catalog.permanent):
		var effect: String = row.effect_now
		if row.state != ShopModel.State.MAXED:
			effect = tr("UI_SHOP_EFFECT") % [row.effect_now, row.effect_next]
		var text: String = (
			"%s  %s %d/%d\n%s"
			% [tr(row.upgrade.name_key), tr("UI_LEVEL"), row.level, row.upgrade.max_level, effect]
		)
		var b: Button
		if row.state == ShopModel.State.MAXED:
			b = _button("%s  %s" % [text, tr("UI_MAX")], press_buy.bind(row.upgrade))
			b.disabled = true
		else:
			b = _button(tr("UI_SHOP_BUY") % [text, row.cost], press_buy.bind(row.upgrade))
			b.disabled = row.state == ShopModel.State.TOO_EXPENSIVE or _buying
		b.name = "Buy_%s" % row.upgrade.id
		b.icon = row.upgrade.icon
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_constant_override(&"icon_max_width", int(UiKit.config().shop_icon_px))
		b.custom_minimum_size.y = SHOP_ROW_HEIGHT
		if row.upgrade.id == _just_bought:
			b.modulate = BOUGHT_FLASH
		_content.add_child(b)
	_just_bought = &""


func _fill_records() -> void:
	var records: Dictionary = Profile.data["records"]
	for key: String in records:
		_content.add_child(_label("%s  %d" % [tr("RECORD_" + key.to_upper()), int(records[key])]))


func _close_list() -> void:
	_open_item = &""
	model.close_equip_list()
	refresh()


func _on_currency_changed(_currency: StringName, _run: int, _banked: int) -> void:
	refresh()


func _label(text: String) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", UiText.px(FONT_SIZE))
	return l


func _button(text: String, on_press: Callable) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.custom_minimum_size.y = BUTTON_HEIGHT
	b.add_theme_font_size_override("font_size", UiText.px(FONT_SIZE))
	b.pressed.connect(on_press)
	return b


static func _clear(node: Node) -> void:
	for child: Node in node.get_children():
		node.remove_child(child)
		child.queue_free()


## Settings tab (roadmap 6.3): every change applies at once; sliders save after a short pause.
func _fill_settings() -> void:
	_settings = SettingsModel.new(Profile.data, CONTROLS)
	if _reset_step > 0:
		_fill_reset_confirm()
		return
	for key: String in SettingsModel.VOLUME_KEYS:
		_content.add_child(_label(tr("UI_SET_%s" % key.to_upper())))
		var slider: HSlider = _slider(0.0, 1.0, _settings.volume(key))
		slider.name = "Slider_%s" % key
		slider.value_changed.connect(_on_volume.bind(key))
		_content.add_child(slider)
	for key: String in SettingsModel.FLAG_KEYS:
		var state: String = tr("UI_ON") if _settings.flag(key) else tr("UI_OFF")
		var b: Button = _button(
			"%s: %s" % [tr("UI_SET_%s" % key.to_upper()), state], press_toggle.bind(key)
		)
		b.name = "Toggle_%s" % key
		_content.add_child(b)
	_content.add_child(_label(tr("UI_SET_JOYSTICK_SIZE")))
	var size: HSlider = _slider(CONTROLS.size_min, CONTROLS.size_max, _settings.joystick_size())
	size.name = "Slider_joystick_size"
	_content.add_child(size)
	var preview: JoystickPreview = JoystickPreview.new()
	preview.radius = CONTROLS.joystick_radius_px * _settings.joystick_size()
	preview.color = PREVIEW_COLOR
	_content.add_child(preview)
	size.value_changed.connect(_on_joystick_size.bind(preview))
	var side: Button = _button(
		"%s: %s" % [tr("UI_SET_SIDE"), tr("UI_SIDE_%s" % _settings.side().to_upper())], press_side
	)
	side.name = "SideButton"
	_content.add_child(side)
	var text: Button = _button(
		"%s: %d%%" % [tr("UI_SET_TEXT_SCALE"), roundi(_settings.text_scale() * 100.0)],
		press_text_scale
	)
	text.name = "TextScaleButton"
	_content.add_child(text)
	var queued: bool = not bool(Profile.data.get("tutorial_done", true))
	var replay: Button = _button(
		tr("UI_TUT_REPLAY_SET") if queued else tr("UI_SET_REPLAY_TUTORIAL"), press_replay_tutorial
	)
	replay.name = "ReplayTutorial"
	replay.disabled = queued
	_content.add_child(replay)
	var reset: Button = _button(tr("UI_RESET_SAVE"), press_reset)
	reset.name = "ResetButton"
	_content.add_child(reset)


func _fill_reset_confirm() -> void:
	var key: String = "UI_RESET_CONFIRM_1" if _reset_step == 1 else "UI_RESET_CONFIRM_2"
	var l: Label = _label(tr(key))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	_content.add_child(l)
	var yes: Button = _button(tr("UI_RESET_YES"), press_reset)
	yes.name = "ResetYes"
	_content.add_child(yes)
	var no: Button = _button(tr("UI_RESET_NO"), press_reset_cancel)
	no.name = "ResetNo"
	_content.add_child(no)


func press_toggle(key: String) -> void:
	_settings.toggle(key)
	Profile.save()
	refresh()


func press_text_scale() -> void:
	_settings.next_text_scale()
	Profile.save()
	refresh()


func press_side() -> void:
	_settings.next_side()
	Profile.save()
	refresh()


## The tutorial plays again at the start of the next run (6.5).
func press_replay_tutorial() -> void:
	Profile.data["tutorial_done"] = false
	Profile.save()
	refresh()


## Two confirmations before anything is deleted; the third press resets.
func press_reset() -> void:
	_reset_step += 1
	if _reset_step > 2:
		_reset_step = 0
		Profile.reset()
		SettingsModel.new(Profile.data, CONTROLS).apply_all()
		model = HubModel.new(catalog, Profile.data)
	refresh()


func press_reset_cancel() -> void:
	_reset_step = 0
	refresh()


func _on_volume(value: float, key: String) -> void:
	_settings.set_volume(key, value)
	_settings.apply_audio()
	_queue_save()


func _on_joystick_size(value: float, preview: JoystickPreview) -> void:
	_settings.set_joystick_size(value)
	preview.radius = CONTROLS.joystick_radius_px * _settings.joystick_size()
	preview.queue_redraw()
	_queue_save()


func _queue_save() -> void:
	if _save_timer == null:
		_save_timer = Timer.new()
		_save_timer.one_shot = true
		_save_timer.wait_time = SAVE_DEBOUNCE_S
		_save_timer.timeout.connect(Profile.save)
		add_child(_save_timer)
	_save_timer.start()


func _exit_tree() -> void:
	GameFlow.hub_screen_open = false
	if GameFlow.back_requested_in_hub.is_connected(press_close):
		GameFlow.back_requested_in_hub.disconnect(press_close)
	# A slider change still waiting to save is not lost when the screen closes.
	if _save_timer != null and not _save_timer.is_stopped():
		Profile.save()


func _slider(lo: float, hi: float, value: float) -> HSlider:
	var s: HSlider = HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = SLIDER_STEP
	s.value = value
	s.custom_minimum_size.y = BUTTON_HEIGHT
	return s
