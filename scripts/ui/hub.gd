class_name Hub
extends Control
## Graybox Hub (roadmap 4.9). Draws HubModel and forwards presses; holds no game rules.
## Built in code so the layout stays in one reviewable file until the Figma pass (P5) replaces
## it with a designed scene. Every label is a tr() key (D-053).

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
const HERO_BOX_HEIGHT: int = 280
const HERO_SCALE: float = 0.9

var model: HubModel
var catalog: GameCatalog

var _header: Label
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
	refresh()


## Rebuilds every changing part from the model. Cheap: the Hub has a few dozen nodes.
func refresh() -> void:
	_header.text = (
		"%s  %d    %s  %d" % [tr("UI_COINS"), model.coins(), tr("UI_BEST_WAVE"), model.best_wave()]
	)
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
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(margin)
	SafeArea.apply_margins(margin, MARGIN)
	var root: VBoxContainer = VBoxContainer.new()
	root.add_theme_constant_override("separation", SPACING)
	margin.add_child(root)

	var title: Label = _label(tr("UI_TITLE"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(title)
	_header = _label("")
	_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_header)
	_add_hero(root)
	if GameFlow.recovered_on_launch:
		# Shown once: the last run was banked after the app closed mid-run (D-041).
		GameFlow.recovered_on_launch = false
		var note: Label = _label(tr("UI_RECOVERED_RUN"))
		note.name = "RecoveredNote"
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		root.add_child(note)
	_stats_grid = GridContainer.new()
	_stats_grid.columns = 2
	root.add_child(_stats_grid)

	var play: Button = _button(tr("UI_PLAY"), press_play)
	play.name = "PlayButton"
	play.custom_minimum_size.y = PLAY_HEIGHT
	UiKit.make_primary(play)
	root.add_child(play)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_content)

	var tabs: HBoxContainer = HBoxContainer.new()
	for t: HubModel.Tab in HubModel.Tab.values():
		var b: Button = _button(tr(HubModel.tab_key(t)), press_tab.bind(t))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tabs.add_child(b)
	root.add_child(tabs)


func _add_hero(root: VBoxContainer) -> void:
	if catalog.hero.sprite_frames == null:
		return
	var box: Control = Control.new()
	box.custom_minimum_size = Vector2(0, HERO_BOX_HEIGHT)
	root.add_child(box)
	_hero_sprite = AnimatedSprite2D.new()
	_hero_sprite.sprite_frames = catalog.hero.sprite_frames
	_hero_sprite.scale = Vector2.ONE * HERO_SCALE
	box.add_child(_hero_sprite)
	box.resized.connect(
		func() -> void: _hero_sprite.position = Vector2(box.size.x / 2.0, box.size.y / 2.0)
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
