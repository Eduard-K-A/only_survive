class_name LevelUpOverlay
extends Control
## Graybox level-up cards (roadmap 3.8): dim background, title, three tall cards stacked in the
## lower half. Draws LevelUpModel and forwards taps; holds no rules.

const DIM_COLOR: Color = Color(0.0, 0.0, 0.0, 0.6)
const TITLE_FONT_SIZE: int = 72
const NAME_FONT_SIZE: int = 48
const DESC_FONT_SIZE: int = 36
const CARD_HEIGHT_PX: float = 230.0
const SIDE_MARGIN_PX: float = 60.0
const CARD_GAP_PX: int = 32
## Taps ignored this long after the cards appear (a finger may still be on the joystick).
const INPUT_DELAY_S: float = 0.3

var model: LevelUpModel
var cards: Array[Button] = []

var _box: VBoxContainer
var _input_left_s: float = 0.0


func setup(level_up: LevelUpModel) -> void:
	model = level_up
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	var dim: ColorRect = ColorRect.new()
	dim.color = DIM_COLOR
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


func press_card(index: int) -> void:
	if _input_left_s > 0.0:
		return
	model.pick(index)


func _show() -> void:
	for child: Node in _box.get_children():
		child.queue_free()
	cards.clear()
	var title: Label = Label.new()
	title.text = tr("UI_LEVEL_UP")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override(&"font_size", UiText.px(TITLE_FONT_SIZE))
	_box.add_child(title)
	var rows: Array[Dictionary] = model.rows()
	for i: int in rows.size():
		var card: Button = _make_card(rows[i])
		card.pressed.connect(press_card.bind(i))
		_box.add_child(card)
		cards.append(card)
	_input_left_s = INPUT_DELAY_S
	visible = true


func _on_closed() -> void:
	# A queued level-up reopens in the same frame; only hide when nothing is offered.
	if not model.is_open():
		visible = false


func _make_card(row: Dictionary) -> Button:
	var card: Button = Button.new()
	card.custom_minimum_size = Vector2(0.0, CARD_HEIGHT_PX)
	var text: VBoxContainer = VBoxContainer.new()
	text.set_anchors_preset(Control.PRESET_FULL_RECT)
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for part: Array in [
		[tr(str(row["name_key"])), NAME_FONT_SIZE],
		[tr(str(row["desc_key"])), DESC_FONT_SIZE],
		[str(row["stack"]), DESC_FONT_SIZE],
	]:
		var label: Label = Label.new()
		label.text = part[0]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override(&"font_size", UiText.px(part[1]))
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		text.add_child(label)
	card.add_child(text)
	return card


func _process(delta: float) -> void:
	_input_left_s = maxf(0.0, _input_left_s - delta)
