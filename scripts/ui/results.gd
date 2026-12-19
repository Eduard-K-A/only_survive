class_name Results
extends Control
## Results screen (roadmap 4.5, UI kit A-033): score breakdown, new bests, what was banked, and
## Run Again / Home. The run was settled before this screen opened; buttons only navigate.

const MARGIN: int = 60
const SPACING: int = 20
const TITLE_SIZE: int = 72
const FONT_SIZE: int = 40
const BUTTON_HEIGHT: int = 140
const BEST_COLOR: Color = Color(1.0, 0.8, 0.3)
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
	var bg: ColorRect = ColorRect.new()
	bg.color = Color(UiKit.config().scrim, 1.0)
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
	var title: Label = _label(tr("UI_RESULTS_TITLE"), TITLE_SIZE)
	UiKit.make_title(title)
	box.add_child(title)
	box.add_child(_label(tr("UI_WAVE_REACHED") % model.summary.wave_reached, FONT_SIZE))
	var grid: GridContainer = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override(&"h_separation", SPACING * 2)
	for row: Array in model.score_rows():
		grid.add_child(_label(tr(str(row[0])), FONT_SIZE, HORIZONTAL_ALIGNMENT_LEFT))
		grid.add_child(_label(str(row[1]), FONT_SIZE, HORIZONTAL_ALIGNMENT_RIGHT))
		grid.add_child(_label("+%d" % int(row[2]), FONT_SIZE, HORIZONTAL_ALIGNMENT_RIGHT))
	box.add_child(grid)
	var score: Label = _label(tr("UI_SCORE") % model.total(), TITLE_SIZE)
	box.add_child(score)
	for best: Array in [
		[model.is_new_best_score(), "UI_NEW_BEST_SCORE"],
		[model.is_new_best_wave(), "UI_NEW_BEST_WAVE"],
		[model.is_new_best_time(), "UI_NEW_BEST_TIME"],
	]:
		if best[0]:
			var l: Label = _label("★ " + tr(str(best[1])), FONT_SIZE)
			l.modulate = BEST_COLOR
			box.add_child(l)
	box.add_child(_label(tr("UI_BANKED"), FONT_SIZE))
	for row: Array in model.reward_rows():
		box.add_child(_label("%s  %d" % [tr(str(row[0])), int(row[1])], FONT_SIZE))
	if model.salvage_coins() > 0:
		box.add_child(_label(tr("UI_SALVAGED") % model.salvage_coins(), FONT_SIZE))
	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	var again: Button = _button("RunAgainButton", "UI_RUN_AGAIN", press_run_again)
	UiKit.make_primary(again)
	box.add_child(again)
	box.add_child(_button("HomeButton", "UI_HOME", press_home))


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
