class_name Results
extends Control
## Results screen (roadmap 4.5, UI kit v2 Figma "Results"): the title, the wave reached on
## parchment, an iron panel with the score breakdown (NEW badges on new bests) and what was banked
## as chips, then Run Again (primary) and Home. The run was settled before this screen opened;
## buttons only navigate.

const MARGIN: int = 60
const SPACING: int = 20
const TITLE_SIZE: int = 72
const FONT_SIZE: int = 40
const BUTTON_HEIGHT: int = 140
const SMALL_FONT_SIZE: int = 32
const BADGE_PX: int = 64
const DIVIDER_HEIGHT: int = 40
const CHIP_HEIGHT: int = 88
const INK: Color = Color("#171719")
## Taps ignored this long after the screen opens (a finger may still be on the joystick).
const INPUT_DELAY_S: float = 0.5

var model: ResultsModel

var _input_left_s: float = INPUT_DELAY_S


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	if GameFlow.last_summary != null:
		model = ResultsModel.new(GameFlow.last_summary, GameFlow.last_result, Run.BALANCE)
		_build()


func press_run_again() -> void:
	if _input_left_s <= 0.0:
		GameFlow.start_run()


func press_home() -> void:
	if _input_left_s <= 0.0:
		GameFlow.return_to_hub()


func _process(delta: float) -> void:
	_input_left_s = maxf(0.0, _input_left_s - delta)


func _build() -> void:
	theme = UiKit.theme()
	var kit: UiKitConfig = UiKit.config()
	var ground: TextureRect = TextureRect.new()
	ground.texture = kit.camp_ground
	ground.stretch_mode = TextureRect.STRETCH_TILE
	ground.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(ground)
	var bg: ColorRect = ColorRect.new()
	bg.color = Color(kit.scrim, kit.camp_dim + 0.15)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var box: VBoxContainer = VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	var inset: Vector4 = SafeArea.insets(self)
	box.offset_left = MARGIN + inset.x
	box.offset_right = -(MARGIN + inset.z)
	box.offset_top = MARGIN * 2 + inset.y
	box.offset_bottom = -(MARGIN + inset.w)
	box.add_theme_constant_override(&"separation", SPACING)
	add_child(box)
	var title: Label = _label(tr("UI_RESULTS_TITLE").to_upper(), TITLE_SIZE)
	UiKit.make_title(title)
	box.add_child(title)
	var wave: Label = _label(tr("UI_WAVE_REACHED") % model.summary.wave_reached, FONT_SIZE)
	wave.add_theme_color_override(&"font_color", INK)
	wave.add_theme_stylebox_override(&"normal", UiKit.frame(kit.label_parchment, kit.label_margins))
	wave.custom_minimum_size.y = kit.label_parchment.get_height()
	wave.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UiKit.make_title(wave)
	box.add_child(wave)
	var panel: PanelContainer = PanelContainer.new()
	box.add_child(panel)
	var inner: VBoxContainer = VBoxContainer.new()
	inner.add_theme_constant_override(&"separation", SPACING)
	panel.add_child(inner)
	var score: Label = _label(tr("UI_SCORE") % model.total(), FONT_SIZE + 8)
	UiKit.make_title(score)
	inner.add_child(_with_badge(score, model.is_new_best_score()))
	for row: Array in model.score_rows():
		var line: HBoxContainer = HBoxContainer.new()
		var name_label: Label = _label(tr(str(row[0])), FONT_SIZE, HORIZONTAL_ALIGNMENT_LEFT)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.add_theme_color_override(&"font_color", kit.text_secondary)
		line.add_child(name_label)
		line.add_child(_label(str(row[1]), FONT_SIZE, HORIZONTAL_ALIGNMENT_RIGHT))
		var pts: Label = _label("+%d" % int(row[2]), SMALL_FONT_SIZE, HORIZONTAL_ALIGNMENT_RIGHT)
		pts.custom_minimum_size.x = 160
		pts.add_theme_color_override(&"font_color", kit.text_secondary)
		line.add_child(pts)
		inner.add_child(line)
	for best: Array in [
		[model.is_new_best_wave(), "UI_NEW_BEST_WAVE"],
		[model.is_new_best_time(), "UI_NEW_BEST_TIME"]
	]:
		if best[0]:
			inner.add_child(_with_badge(_label(tr(str(best[1])), SMALL_FONT_SIZE), true))
	var d: TextureRect = TextureRect.new()
	d.texture = kit.divider
	d.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	d.stretch_mode = TextureRect.STRETCH_SCALE
	d.custom_minimum_size.y = DIVIDER_HEIGHT
	inner.add_child(d)
	var banked: Label = _label(tr("UI_BANKED").to_upper(), SMALL_FONT_SIZE)
	UiKit.make_title(banked)
	inner.add_child(banked)
	var chips: HBoxContainer = HBoxContainer.new()
	chips.alignment = BoxContainer.ALIGNMENT_CENTER
	chips.add_theme_constant_override(&"separation", SPACING)
	inner.add_child(chips)
	chips.add_child(_chip(kit.coin_icon, model.summary.coins))
	chips.add_child(_chip(kit.diamond_icon, model.summary.diamonds))
	var extra: Array[String] = []
	if model.summary.item_ids.size() > 0:
		extra.append(tr("UI_ITEMS_N") % model.summary.item_ids.size())
	if model.salvage_coins() > 0:
		extra.append(tr("UI_SALVAGED") % model.salvage_coins())
	for text: String in extra:
		inner.add_child(_label(text, SMALL_FONT_SIZE))
	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	var again: Button = _button("RunAgainButton", "UI_RUN_AGAIN", press_run_again)
	again.text = again.text.to_upper()
	UiKit.make_primary(again)
	box.add_child(again)
	box.add_child(_button("HomeButton", "UI_HOME", press_home))


## `label` centred with a NEW badge before it when `is_new`.
func _with_badge(label: Label, is_new: bool) -> Control:
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", SPACING / 2)
	if is_new:
		var badge: TextureRect = TextureRect.new()
		badge.name = "NewBadge"
		badge.texture = UiKit.config().badge
		badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		badge.custom_minimum_size = Vector2(BADGE_PX, BADGE_PX)
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var t: Label = _label(tr("UI_NEW"), SMALL_FONT_SIZE - 12)
		t.add_theme_color_override(&"font_color", INK)
		t.set_anchors_preset(Control.PRESET_FULL_RECT)
		t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge.add_child(t)
		row.add_child(badge)
	row.add_child(label)
	return row


func _chip(icon_texture: Texture2D, value: int) -> PanelContainer:
	var kit: UiKitConfig = UiKit.config()
	var chip: PanelContainer = PanelContainer.new()
	chip.add_theme_stylebox_override(
		&"panel", UiKit.frame(kit.chip, kit.control_margins, 0, kit.tile_rails)
	)
	chip.custom_minimum_size = Vector2(0, CHIP_HEIGHT)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override(&"separation", SPACING)
	chip.add_child(row)
	var icon: TextureRect = TextureRect.new()
	icon.texture = icon_texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(kit.currency_icon_px, kit.currency_icon_px)
	row.add_child(icon)
	var label: Label = _label("+%d" % value, FONT_SIZE)
	label.custom_minimum_size.x = 120
	row.add_child(label)
	return chip


func _label(
	text: String, size: int, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER
) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.horizontal_alignment = align
	label.add_theme_font_size_override(&"font_size", UiText.px(size))
	return label


func _button(node_name: String, key: String, on_press: Callable) -> Button:
	var b: Button = Button.new()
	b.name = node_name
	b.text = tr(key)
	b.custom_minimum_size = Vector2(0.0, BUTTON_HEIGHT)
	b.add_theme_font_size_override(&"font_size", UiText.px(FONT_SIZE))
	b.pressed.connect(on_press)
	return b
