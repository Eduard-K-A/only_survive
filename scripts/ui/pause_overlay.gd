class_name PauseOverlay
extends Control
## Pause overlay (roadmap 4.10, UI kit v2 Figma "Pause"): scrim, an iron panel with the run so
## far and the upgrades taken (icons in sockets), and the buttons under it: Resume (primary),
## Restart, and Return to camp in red. Draws PauseModel and forwards presses; holds no rules.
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
const SMALL_FONT_SIZE: int = 32
const DIVIDER_HEIGHT: int = 40
const SOCKET_PX: int = 112
const ICON_INSET_PX: int = 18
const COLUMNS: int = 5

var model: PauseModel

var _content: VBoxContainer
var _buttons: VBoxContainer
var _icons: Dictionary[StringName, Texture2D] = {}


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
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", SPACING * 2)
	center.add_child(column)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size.x = PANEL_WIDTH
	column.add_child(panel)
	_content = VBoxContainer.new()
	_content.alignment = BoxContainer.ALIGNMENT_CENTER
	_content.add_theme_constant_override("separation", SPACING)
	panel.add_child(_content)
	_buttons = VBoxContainer.new()
	_buttons.add_theme_constant_override("separation", SPACING)
	column.add_child(_buttons)
	for u: UpgradeData in GameCatalog.load_default().upgrades:
		_icons[u.id] = u.icon
	visible = false


func show_pause(summary: RunSummary) -> void:
	model.open(summary)
	refresh()


func refresh() -> void:
	visible = model.view != PauseModel.View.CLOSED
	Hub._clear(_content)
	Hub._clear(_buttons)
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
	var kit: UiKitConfig = UiKit.config()
	_content.add_child(_title("UI_PAUSED"))
	_content.add_child(_divider())
	for row: Array in model.summary_rows():
		var line: HBoxContainer = HBoxContainer.new()
		var name_label: Label = _label(tr(String(row[0])))
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.add_theme_color_override("font_color", kit.text_secondary)
		line.add_child(name_label)
		line.add_child(_label(String(row[1])))
		_content.add_child(line)
	var counts: Dictionary[StringName, int] = model.upgrade_counts()
	if not counts.is_empty():
		var taken: Label = _label(tr("UI_UPGRADES_TAKEN"))
		taken.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		taken.add_theme_font_size_override("font_size", UiText.px(SMALL_FONT_SIZE))
		taken.add_theme_color_override("font_color", kit.text_secondary)
		_content.add_child(taken)
		var grid: GridContainer = GridContainer.new()
		grid.columns = COLUMNS
		grid.add_theme_constant_override("h_separation", SPACING / 2)
		grid.add_theme_constant_override("v_separation", SPACING / 2)
		var wrap: CenterContainer = CenterContainer.new()
		wrap.add_child(grid)
		_content.add_child(wrap)
		for id: StringName in counts:
			grid.add_child(_upgrade_socket(id, counts[id]))
	var resume: Button = _button("UI_RESUME", press_resume, "ResumeButton")
	resume.text = resume.text.to_upper()
	UiKit.make_primary(resume)
	_buttons.add_child(resume)
	_buttons.add_child(_button("UI_RESTART_RUN", press_restart, "RestartButton"))
	var leave: Button = _button("UI_RETURN_TO_CAMP", press_return, "ReturnButton")
	leave.add_theme_color_override("font_color", kit.hp_color)
	_buttons.add_child(leave)


## Upgrade icon in a socket, with "x2" in the corner when taken more than once.
func _upgrade_socket(id: StringName, count: int) -> Control:
	var kit: UiKitConfig = UiKit.config()
	var socket: Panel = Panel.new()
	socket.custom_minimum_size = Vector2(SOCKET_PX, SOCKET_PX)
	socket.add_theme_stylebox_override(&"panel", UiKit.frame(kit.socket, Vector4i(24, 24, 24, 24)))
	socket.tooltip_text = tr(PauseModel.upgrade_name_key(id))
	var icon: TextureRect = TextureRect.new()
	icon.texture = _icons.get(id)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	icon.offset_left = ICON_INSET_PX
	icon.offset_top = ICON_INSET_PX
	icon.offset_right = -ICON_INSET_PX
	icon.offset_bottom = -ICON_INSET_PX
	socket.add_child(icon)
	if count > 1:
		var n: Label = _label("x%d" % count)
		n.add_theme_font_size_override("font_size", UiText.px(SMALL_FONT_SIZE - 6))
		n.add_theme_constant_override("outline_size", 6)
		n.add_theme_color_override("font_outline_color", kit.scrim)
		n.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		n.offset_left = -SOCKET_PX * 0.5
		n.offset_top = -SOCKET_PX * 0.4
		n.offset_right = -4
		n.offset_bottom = 0
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		socket.add_child(n)
	return socket


func _divider() -> TextureRect:
	var d: TextureRect = TextureRect.new()
	d.texture = UiKit.config().divider
	d.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	d.stretch_mode = TextureRect.STRETCH_SCALE
	d.custom_minimum_size.y = DIVIDER_HEIGHT
	return d


func _fill_confirm(question_key: String) -> void:
	var question: Label = _title(question_key)
	question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_content.add_child(question)
	_content.add_child(_label(tr("UI_REWARDS_BANKED")))
	var confirm: Button = _button("UI_CONFIRM", press_confirm, "ConfirmButton")
	UiKit.make_primary(confirm)
	_buttons.add_child(confirm)
	_buttons.add_child(_button("UI_CANCEL", press_cancel, "CancelButton"))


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
