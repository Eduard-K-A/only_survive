class_name LevelUpOverlay
extends Control
## Level-up cards (roadmap 3.8, UI kit v2 A-041, Figma "Level up"): scrim, title, hint, three
## wide cards stacked in the lower half (icon in the socket, rarity, name, description, a rim line
## in the rarity colour) and TAKE IT. A tap selects a card (glow); a second tap on it or TAKE IT
## picks. Draws LevelUpModel and forwards the pick; holds no rules.

const TITLE_FONT_SIZE: int = 72
const NAME_FONT_SIZE: int = 48
const DESC_FONT_SIZE: int = 36
const CAPTION_FONT_SIZE: int = 28
const CARD_HEIGHT_PX: float = 300.0
## Centre of the icon socket in the wide card art, from its left edge (game px).
const SOCKET_CENTER_X_PX: float = 172.0
## Rarity rim line: inset from the card edge and width; thicker with a glow when selected.
const RIM_INSET_PX: float = 22.0
const RIM_WIDTH_PX: int = 4
const RIM_SELECTED_WIDTH_PX: int = 7
const GLOW_SIZE_PX: int = 18
const TAKE_FONT_SIZE: int = 52
const TAKE_HEIGHT_PX: float = 150.0
const SIDE_MARGIN_PX: float = 60.0
const CARD_GAP_PX: int = 32
## Taps ignored this long after the cards appear (a finger may still be on the joystick).
const INPUT_DELAY_S: float = 0.3

var model: LevelUpModel
var cards: Array[Button] = []
var selected: int = -1

var _rims: Array[Panel] = []
var _rarities: Array[int] = []
var _take: Button
var _box: VBoxContainer
var _input_left_s: float = 0.0


func setup(level_up: LevelUpModel) -> void:
	model = level_up
	theme = UiKit.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	var dim: ColorRect = ColorRect.new()
	dim.color = UiKit.config().scrim
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	_box = VBoxContainer.new()
	_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	_box.alignment = BoxContainer.ALIGNMENT_END
	var inset: Vector4 = SafeArea.insets(self)
	_box.offset_left = SIDE_MARGIN_PX + inset.x
	_box.offset_right = -(SIDE_MARGIN_PX + inset.z)
	_box.offset_bottom = -(SIDE_MARGIN_PX * 3.0 + inset.w)
	_box.add_theme_constant_override(&"separation", CARD_GAP_PX)
	add_child(_box)
	model.opened.connect(func(_offer: Array[UpgradeData]) -> void: _show())
	model.closed.connect(_on_closed)
	visible = false


## First tap on a card selects it; a tap on the selected card picks it.
func press_card(index: int) -> void:
	if _input_left_s > 0.0:
		return
	if index == selected:
		model.pick(index)
		return
	selected = index
	_refresh_selection()


func press_take() -> void:
	if _input_left_s > 0.0 or selected < 0:
		return
	model.pick(selected)


func _refresh_selection() -> void:
	for i: int in _rims.size():
		_rims[i].add_theme_stylebox_override(&"panel", _rim_style(_rarities[i], i == selected))
	_take.disabled = selected < 0


func _rim_style(rarity: int, on: bool) -> StyleBoxFlat:
	var s: StyleBoxFlat = StyleBoxFlat.new()
	s.draw_center = false
	s.border_color = UiKit.rarity_color(rarity)
	s.set_border_width_all(RIM_SELECTED_WIDTH_PX if on else RIM_WIDTH_PX)
	if on:
		s.shadow_color = Color(s.border_color, 0.6)
		s.shadow_size = GLOW_SIZE_PX
	return s


func _show() -> void:
	for child: Node in _box.get_children():
		child.queue_free()
	cards.clear()
	_rims.clear()
	_rarities.clear()
	selected = -1
	var title: Label = Label.new()
	title.text = tr("UI_LEVEL_UP")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override(&"font_size", UiText.px(TITLE_FONT_SIZE))
	UiKit.make_title(title)
	_box.add_child(title)
	var hint: Label = _text(tr("UI_CHOOSE_ONE"), CAPTION_FONT_SIZE, UiKit.config().text_secondary)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(hint)
	var rows: Array[Dictionary] = model.rows()
	for i: int in rows.size():
		var card: Button = _make_card(rows[i])
		card.pressed.connect(press_card.bind(i))
		_box.add_child(card)
		cards.append(card)
	_take = Button.new()
	_take.name = "TakeIt"
	_take.text = tr("UI_TAKE_IT").to_upper()
	_take.custom_minimum_size = Vector2(0.0, TAKE_HEIGHT_PX)
	_take.add_theme_font_size_override(&"font_size", UiText.px(TAKE_FONT_SIZE))
	UiKit.make_primary(_take)
	_take.pressed.connect(press_take)
	_box.add_child(_take)
	_refresh_selection()
	_input_left_s = INPUT_DELAY_S
	visible = true


func _on_closed() -> void:
	# A queued level-up reopens in the same frame; only hide when nothing is offered.
	if not model.is_open():
		visible = false


func _make_card(row: Dictionary) -> Button:
	var c: UiKitConfig = UiKit.config()
	var rarity: int = int(row.get("rarity", 0))
	var card: Button = Button.new()
	card.custom_minimum_size = Vector2(0.0, CARD_HEIGHT_PX * UiText.scale)
	var style: StyleBoxTexture = UiKit.frame(c.card_wide, c.card_wide_margins, 0, c.tile_rails)
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus"]:
		card.add_theme_stylebox_override(state, style)
	var rim: Panel = Panel.new()
	rim.set_anchors_preset(Control.PRESET_FULL_RECT)
	rim.offset_left = RIM_INSET_PX * 2.0
	rim.offset_top = RIM_INSET_PX
	rim.offset_right = -RIM_INSET_PX
	rim.offset_bottom = -RIM_INSET_PX
	rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(rim)
	_rims.append(rim)
	_rarities.append(rarity)
	var icon: TextureRect = TextureRect.new()
	icon.name = "Icon"
	icon.texture = row.get("icon") as Texture2D
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	icon.offset_left = SOCKET_CENTER_X_PX - c.card_icon_px / 2.0
	icon.offset_right = SOCKET_CENTER_X_PX + c.card_icon_px / 2.0
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(icon)
	var row_box: HBoxContainer = HBoxContainer.new()
	row_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	row_box.offset_left = c.card_wide_margins.x + c.content_padding_px
	row_box.offset_right = -(c.card_wide_margins.z + c.content_padding_px)
	row_box.offset_top = c.card_wide_margins.y
	row_box.offset_bottom = -c.card_wide_margins.w
	row_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(row_box)
	var text: VBoxContainer = VBoxContainer.new()
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override(&"separation", 0)
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row_box.add_child(text)
	var rarity_label: Label = _text(
		tr("UI_RARITY_%d" % rarity).to_upper(), CAPTION_FONT_SIZE, UiKit.rarity_color(rarity)
	)
	rarity_label.name = "Rarity"
	text.add_child(rarity_label)
	var name_label: Label = _text(tr(str(row["name_key"])), NAME_FONT_SIZE, c.text_primary)
	UiKit.make_title(name_label)
	text.add_child(name_label)
	var desc: Label = _text(tr(str(row["desc_key"])), DESC_FONT_SIZE, c.text_secondary)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_child(desc)
	if str(row["stack"]) != "":
		text.add_child(_text(str(row["stack"]), CAPTION_FONT_SIZE, c.text_secondary))
	return card


func _text(value: String, font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = value
	label.add_theme_font_size_override(&"font_size", UiText.px(font_size))
	label.add_theme_color_override(&"font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _process(delta: float) -> void:
	_input_left_s = maxf(0.0, _input_left_s - delta)
