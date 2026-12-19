class_name PauseOverlay
extends Control
## Pause overlay (roadmap 4.10, UI kit A-033): scrim and one inked panel. Draws PauseModel
## and forwards presses; holds no rules.
## The Run scene calls setup() once, show_pause() from the HUD pause button (3.9), and listens to
## model.run_exit_confirmed to restart or return to camp. Built in code like the Hub until P6.

## Emitted after every rebuild, so tests can follow the view.
signal refreshed

const MARGIN: int = 96
const SPACING: int = 24
const BUTTON_HEIGHT: int = 120
const PANEL_WIDTH: int = 760
const FONT_SIZE: int = 40
const TITLE_FONT_SIZE: int = 64

var model: PauseModel

var _content: VBoxContainer


func setup(pause_model: PauseModel) -> void:
	model = pause_model
	model.run_exit_confirmed.connect(_on_run_exit_confirmed)


func _ready() -> void:
	theme = UiKit.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim: ColorRect = ColorRect.new()
	dim.color = UiKit.config().scrim
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(margin)
	SafeArea.apply_margins(margin, MARGIN)
	var center: CenterContainer = CenterContainer.new()
	margin.add_child(center)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size.x = PANEL_WIDTH
	center.add_child(panel)
	_content = VBoxContainer.new()
	_content.alignment = BoxContainer.ALIGNMENT_CENTER
	_content.add_theme_constant_override("separation", SPACING)
	panel.add_child(_content)
	visible = false


func show_pause(summary: RunSummary) -> void:
	model.open(summary)
	refresh()


func refresh() -> void:
	visible = model.view != PauseModel.View.CLOSED
	Hub._clear(_content)
	match model.view:
		PauseModel.View.MENU:
			_fill_menu()
		PauseModel.View.CONFIRM_RESTART:
			_fill_confirm("UI_CONFIRM_RESTART")
		PauseModel.View.CONFIRM_RETURN:
			_fill_confirm("UI_CONFIRM_RETURN")
	refreshed.emit()


func press_resume() -> void:
	model.resume()
	refresh()


func press_restart() -> void:
	model.ask_restart()
	refresh()


func press_return() -> void:
	model.ask_return()
	refresh()


func press_cancel() -> void:
	model.cancel()
	refresh()


func press_confirm() -> void:
	model.confirm()
	refresh()


func _fill_menu() -> void:
	_content.add_child(_title("UI_PAUSED"))
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	for row: Array in model.summary_rows():
		grid.add_child(_label(tr(String(row[0]))))
		grid.add_child(_label(String(row[1])))
	_content.add_child(grid)
	var counts: Dictionary[StringName, int] = model.upgrade_counts()
	if not counts.is_empty():
		_content.add_child(_label(tr("UI_UPGRADES_TAKEN")))
		for id: StringName in counts:
			_content.add_child(_label("%s x%d" % [tr(PauseModel.upgrade_name_key(id)), counts[id]]))
	var resume: Button = _button("UI_RESUME", press_resume, "ResumeButton")
	UiKit.make_primary(resume)
	_content.add_child(resume)
	_content.add_child(_button("UI_RESTART_RUN", press_restart, "RestartButton"))
	_content.add_child(_button("UI_RETURN_TO_CAMP", press_return, "ReturnButton"))


func _fill_confirm(question_key: String) -> void:
	var question: Label = _title(question_key)
	question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_content.add_child(question)
	_content.add_child(_label(tr("UI_REWARDS_BANKED")))
	var confirm: Button = _button("UI_CONFIRM", press_confirm, "ConfirmButton")
	UiKit.make_primary(confirm)
	_content.add_child(confirm)
	_content.add_child(_button("UI_CANCEL", press_cancel, "CancelButton"))


func _on_run_exit_confirmed(_choice: PauseModel.View) -> void:
	visible = false


func _title(key: String) -> Label:
	var l: Label = _label(tr(key))
	l.add_theme_font_size_override("font_size", UiText.px(TITLE_FONT_SIZE))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiKit.make_title(l)
	return l


func _label(text: String) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", UiText.px(FONT_SIZE))
	return l


func _button(key: String, on_press: Callable, node_name: String) -> Button:
	var b: Button = Button.new()
	b.name = node_name
	b.text = tr(key)
	b.custom_minimum_size.y = BUTTON_HEIGHT
	b.add_theme_font_size_override("font_size", UiText.px(FONT_SIZE))
	b.pressed.connect(on_press)
	return b
