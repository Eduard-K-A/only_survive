class_name Hud
extends Control
## Graybox HUD (roadmap 3.9): HP, wave and timer, coins and diamonds in a top strip inside the
## safe area, a thin XP bar under it, and the pause button. Draws HudModel; holds no rules.

signal pause_pressed

const STRIP_HEIGHT_PX: float = 120.0
const XP_BAR_HEIGHT_PX: float = 16.0
const SIDE_MARGIN_PX: float = 24.0
const FONT_SIZE: int = 40
const PAUSE_SIZE_PX: float = 96.0
## Second-line offset as a multiple of the (scaled) font size.
const LINE_SPACING: float = 1.2
const BAR_WIDTH_PX: float = 260.0
const BAR_HEIGHT_PX: float = 28.0
const BG_COLOR: Color = Color(0.0, 0.0, 0.0, 0.35)
const BAR_BACK: Color = Color(0.15, 0.15, 0.18)
const HP_COLOR: Color = Color(0.85, 0.3, 0.3)
const WARN_COLOR: Color = Color(1.0, 0.35, 0.3)
const WARN_PULSE_HZ: float = 2.0
## Boss bar (D-079): centred under the level line, this share of the HUD width.
const BOSS_BAR_WIDTH: float = 0.7
const BOSS_BAR_HEIGHT_PX: float = 24.0
const BOSS_BAR_TOP_PX: float = 88.0
const BOSS_COLOR: Color = Color(0.85, 0.26, 0.26)

var model: HudModel

var _top: float = 0.0
var _hp_label: Label
var _wave_label: Label
var _time_label: Label
var _money_label: Label
var _level_label: Label
var _boss_label: Label
var _pause: Button
var _pulse: float = 0.0
## Left edge of the HP block; moves right of the pause button when the HUD is mirrored.
var _left_px: float = SIDE_MARGIN_PX


## `pause_left`: left-handed layout (joystick on the left, 7.4) puts the pause button top-left.
func setup(hud_model: HudModel, pause_left: bool = false) -> void:
	model = hud_model
	if pause_left:
		_left_px = SIDE_MARGIN_PX + PAUSE_SIZE_PX + SIDE_MARGIN_PX
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inset: Vector4 = SafeArea.insets(self)
	_top = inset.y
	offset_left = inset.x
	offset_right = -inset.z
	_hp_label = _label(Vector2(_left_px, _top + 64.0), HORIZONTAL_ALIGNMENT_LEFT)
	_wave_label = _label(Vector2(0.0, _top + 8.0), HORIZONTAL_ALIGNMENT_CENTER)
	_time_label = _label(
		Vector2(0.0, _top + 8.0 + UiText.px(FONT_SIZE) * LINE_SPACING), HORIZONTAL_ALIGNMENT_CENTER
	)
	_money_label = _label(Vector2(0.0, _top + 8.0), HORIZONTAL_ALIGNMENT_RIGHT)
	if not pause_left:
		_money_label.offset_right = -(SIDE_MARGIN_PX + PAUSE_SIZE_PX + SIDE_MARGIN_PX)
	_level_label = _label(
		Vector2(SIDE_MARGIN_PX, _top + STRIP_HEIGHT_PX + XP_BAR_HEIGHT_PX),
		HORIZONTAL_ALIGNMENT_LEFT
	)
	_boss_label = _label(
		Vector2(0.0, _top + STRIP_HEIGHT_PX + XP_BAR_HEIGHT_PX), HORIZONTAL_ALIGNMENT_CENTER
	)
	_pause = Button.new()
	_pause.name = "PauseButton"
	_pause.text = tr("UI_HUD_PAUSE")
	_pause.add_theme_font_size_override(&"font_size", UiText.px(FONT_SIZE))
	if pause_left:
		_pause.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_pause.offset_left = SIDE_MARGIN_PX
		_pause.offset_right = SIDE_MARGIN_PX + PAUSE_SIZE_PX
	else:
		_pause.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		_pause.offset_left = -(SIDE_MARGIN_PX + PAUSE_SIZE_PX)
		_pause.offset_right = -SIDE_MARGIN_PX
	_pause.offset_top = _top + (STRIP_HEIGHT_PX - PAUSE_SIZE_PX) / 2.0
	_pause.offset_bottom = _pause.offset_top + PAUSE_SIZE_PX
	_pause.pressed.connect(pause_pressed.emit)
	add_child(_pause)


func press_pause() -> void:
	pause_pressed.emit()


func _label(at: Vector2, align: HorizontalAlignment) -> Label:
	var label: Label = Label.new()
	label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	label.offset_left = at.x
	label.offset_right = -SIDE_MARGIN_PX
	label.offset_top = at.y
	label.horizontal_alignment = align
	label.add_theme_font_size_override(&"font_size", UiText.px(FONT_SIZE))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label


func _process(delta: float) -> void:
	if model == null:
		return
	_pulse = fmod(_pulse + delta * WARN_PULSE_HZ, 1.0)
	_hp_label.text = model.hp_text()
	_wave_label.text = model.wave_text()
	_time_label.text = model.time_text()
	_money_label.text = tr("UI_HUD_MONEY") % [model.coins, model.diamonds]
	_level_label.text = model.level_text()
	_boss_label.visible = model.has_boss()
	_boss_label.text = tr(model.boss_name_key) if model.has_boss() else ""
	if model.is_low_hp():
		_hp_label.modulate = WARN_COLOR.lerp(Color.WHITE, 0.5 + 0.5 * sin(_pulse * TAU))
	else:
		_hp_label.modulate = Color.WHITE
	queue_redraw()


func _draw() -> void:
	if model == null:
		return
	var w: float = size.x
	draw_rect(Rect2(0.0, 0.0, w, _top + STRIP_HEIGHT_PX), BG_COLOR)
	var bar: Rect2 = Rect2(_left_px, _top + 20.0, BAR_WIDTH_PX, BAR_HEIGHT_PX)
	draw_rect(bar, BAR_BACK)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * model.hp_ratio(), bar.size.y)), HP_COLOR)
	var xp_bar: Rect2 = Rect2(0.0, _top + STRIP_HEIGHT_PX, w, XP_BAR_HEIGHT_PX)
	draw_rect(xp_bar, BAR_BACK)
	draw_rect(
		Rect2(xp_bar.position, Vector2(xp_bar.size.x * model.xp_ratio(), xp_bar.size.y)), Palette.XP
	)
	if model.has_boss():
		var bw: float = w * BOSS_BAR_WIDTH
		var boss_bar: Rect2 = Rect2(
			(w - bw) / 2.0, xp_bar.end.y + BOSS_BAR_TOP_PX, bw, BOSS_BAR_HEIGHT_PX
		)
		draw_rect(boss_bar, BAR_BACK)
		draw_rect(
			Rect2(boss_bar.position, Vector2(bw * model.boss_ratio, boss_bar.size.y)), BOSS_COLOR
		)
