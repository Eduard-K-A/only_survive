class_name Hud
extends Control
## HUD (roadmap 3.9, UI kit v2 A-041, Figma "HUD — Forest/Desert/Ruined"): HP and XP bars with
## their numbers on the bar, a pause knob, a row of chips (coins, time left, wave), the Boss bar
## under the chips in a Boss fight, and a red edge glow at low HP. All inside the safe area over
## a fading shade. Draws HudModel; holds no rules.

signal pause_pressed

const SIDE_MARGIN_PX: float = 24.0
const TOP_MARGIN_PX: float = 24.0
const BAR_GAP_PX: float = 8.0
const BAR_FONT_SIZE: int = 40
const PAUSE_SIZE_PX: float = 136.0
const CHIP_ROW_GAP_PX: float = 16.0
const CHIP_HEIGHT_PX: float = 88.0
const COIN_CHIP_WIDTH_PX: float = 340.0
const TIME_CHIP_WIDTH_PX: float = 200.0
const WAVE_CHIP_WIDTH_PX: float = 230.0
const CHIP_FONT_SIZE: int = 40
const BOSS_GAP_PX: float = 16.0
const OUTLINE_PX: int = 8
const WARN_COLOR: Color = Color(1.0, 0.35, 0.3)
const WARN_PULSE_HZ: float = 2.0
## Low-HP edge glow: width of the red band at each screen edge and its strongest alpha.
const GLOW_WIDTH_PX: float = 90.0
const GLOW_ALPHA: float = 0.55

var model: HudModel

var _top: float = 0.0
var _hp_label: Label
var _xp_label: Label
var _coin_label: Label
var _time_label: Label
var _wave_label: Label
var _boss_label: Label
var _pause: Button
var _kit: UiKitConfig
var _bar_style: StyleBoxTexture
var _pulse: float = 0.0
## Left edge of the bars; moves right of the pause knob when the HUD is mirrored.
var _left_px: float = SIDE_MARGIN_PX
var _bar_width: float = 0.0
var _chip_top: float = 0.0


## `pause_left`: left-handed layout (joystick on the left, 7.4) puts the pause knob top-left.
func setup(hud_model: HudModel, pause_left: bool = false) -> void:
	model = hud_model
	_kit = UiKit.config()
	theme = UiKit.theme()
	_bar_style = UiKit.frame(_kit.bar, _kit.bar_margins)
	if pause_left:
		_left_px = SIDE_MARGIN_PX + PAUSE_SIZE_PX + SIDE_MARGIN_PX
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inset: Vector4 = SafeArea.insets(self)
	_top = inset.y + TOP_MARGIN_PX
	offset_left = inset.x
	offset_right = -inset.z
	var bar_h: float = _kit.hp_bar_size.y
	_hp_label = _bar_label(_top, bar_h)
	_xp_label = _bar_label(_top + bar_h + BAR_GAP_PX, _kit.xp_bar_height_px)
	_chip_top = _top + bar_h + BAR_GAP_PX + _kit.xp_bar_height_px + CHIP_ROW_GAP_PX
	_coin_label = _chip(SIDE_MARGIN_PX, COIN_CHIP_WIDTH_PX, _kit.coin_icon, Control.PRESET_TOP_LEFT)
	_time_label = _chip(
		-TIME_CHIP_WIDTH_PX / 2.0, TIME_CHIP_WIDTH_PX, null, Control.PRESET_CENTER_TOP
	)
	_wave_label = _chip(
		-(SIDE_MARGIN_PX + WAVE_CHIP_WIDTH_PX), WAVE_CHIP_WIDTH_PX, null, Control.PRESET_TOP_RIGHT
	)
	_boss_label = _bar_label(_chip_top + CHIP_HEIGHT_PX + BOSS_GAP_PX, _kit.boss_bar_size.y)
	_boss_label.offset_left = SIDE_MARGIN_PX
	_pause = Button.new()
	_pause.name = "PauseButton"
	_pause.text = tr("UI_HUD_PAUSE")
	_pause.add_theme_font_size_override(&"font_size", UiText.px(BAR_FONT_SIZE))
	var knob: StyleBoxTexture = StyleBoxTexture.new()
	knob.texture = _kit.knob
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"focus"]:
		_pause.add_theme_stylebox_override(state, knob)
	if pause_left:
		_pause.set_anchors_preset(Control.PRESET_TOP_LEFT)
		_pause.offset_left = SIDE_MARGIN_PX
		_pause.offset_right = SIDE_MARGIN_PX + PAUSE_SIZE_PX
	else:
		_pause.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		_pause.offset_left = -(SIDE_MARGIN_PX + PAUSE_SIZE_PX)
		_pause.offset_right = -SIDE_MARGIN_PX
	_pause.offset_top = _top
	_pause.offset_bottom = _top + PAUSE_SIZE_PX
	_pause.pressed.connect(pause_pressed.emit)
	add_child(_pause)


func press_pause() -> void:
	pause_pressed.emit()


## A centred number drawn on top of a bar: outlined so it reads over any fill.
func _bar_label(top: float, height: float) -> Label:
	var label: Label = Label.new()
	label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	label.offset_left = _left_px
	label.offset_top = top
	label.offset_bottom = top + height
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override(&"font_size", UiText.px(BAR_FONT_SIZE))
	label.add_theme_constant_override(&"outline_size", OUTLINE_PX)
	label.add_theme_color_override(&"font_outline_color", _kit.scrim)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label


## One chip in the row under the bars: the chip frame, an optional icon, and a number label.
func _chip(x: float, width: float, icon_texture: Texture2D, preset: LayoutPreset) -> Label:
	var chip: PanelContainer = PanelContainer.new()
	chip.add_theme_stylebox_override(
		&"panel", UiKit.frame(_kit.chip, _kit.control_margins, 0, _kit.tile_rails)
	)
	chip.set_anchors_preset(preset)
	chip.offset_left = x
	chip.offset_right = x + width
	chip.offset_top = _chip_top
	chip.offset_bottom = _chip_top + CHIP_HEIGHT_PX
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(chip)
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_child(row)
	if icon_texture != null:
		var icon: TextureRect = TextureRect.new()
		icon.texture = icon_texture
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(_kit.currency_icon_px, _kit.currency_icon_px)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(icon)
	var label: Label = Label.new()
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override(&"font_size", UiText.px(CHIP_FONT_SIZE))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(label)
	return label


func _process(delta: float) -> void:
	if model == null:
		return
	_pulse = fmod(_pulse + delta * WARN_PULSE_HZ, 1.0)
	_bar_width = size.x - SIDE_MARGIN_PX - _left_px
	if _left_px == SIDE_MARGIN_PX:
		_bar_width -= PAUSE_SIZE_PX + SIDE_MARGIN_PX
	for label: Label in [_hp_label, _xp_label]:
		label.offset_right = _left_px + _bar_width
	_boss_label.offset_right = size.x - SIDE_MARGIN_PX
	_hp_label.text = model.hp_text()
	_xp_label.text = model.level_text()
	_coin_label.text = str(model.coins)
	_time_label.text = model.time_text()
	_wave_label.text = model.wave_text()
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
	var shade_h: float = _top + _kit.hud_shade_height_px
	var ink: Color = Color(_kit.scrim, _kit.hud_shade_alpha)
	var clear: Color = Color(_kit.scrim, 0.0)
	draw_polygon(
		PackedVector2Array(
			[Vector2.ZERO, Vector2(w, 0.0), Vector2(w, shade_h), Vector2(0.0, shade_h)]
		),
		PackedColorArray([ink, ink, clear, clear])
	)
	var hp_h: float = _kit.hp_bar_size.y
	_draw_bar(Rect2(_left_px, _top, _bar_width, hp_h), model.hp_ratio(), _kit.hp_color)
	_draw_bar(
		Rect2(_left_px, _top + hp_h + BAR_GAP_PX, _bar_width, _kit.xp_bar_height_px),
		model.xp_ratio(),
		_kit.xp_color
	)
	if model.has_boss():
		var boss_bar: Rect2 = Rect2(
			SIDE_MARGIN_PX,
			_chip_top + CHIP_HEIGHT_PX + BOSS_GAP_PX,
			w - SIDE_MARGIN_PX * 2.0,
			_kit.boss_bar_size.y
		)
		_draw_bar(boss_bar, model.boss_ratio, _kit.boss_color)
	if model.is_low_hp():
		_draw_edge_glow()


## Inked bar frame with the fill drawn inside its rim, `ratio` of the inner width.
func _draw_bar(rect: Rect2, ratio: float, color: Color) -> void:
	draw_style_box(_bar_style, rect)
	var inner: Rect2 = rect.grow(-_kit.bar_fill_inset_px)
	inner.size.x *= clampf(ratio, 0.0, 1.0)
	if inner.size.x > 0.0:
		draw_rect(inner, color)


## Red band fading inward from every screen edge, pulsing with the HP warning.
func _draw_edge_glow() -> void:
	var a: float = GLOW_ALPHA * (0.6 + 0.4 * sin(_pulse * TAU))
	var red: Color = Color(_kit.hp_color, a)
	var clear: Color = Color(_kit.hp_color, 0.0)
	var r: Rect2 = Rect2(-global_position, get_viewport_rect().size)
	var g: float = GLOW_WIDTH_PX
	var bands: Array[PackedVector2Array] = [
		PackedVector2Array(
			[
				r.position,
				Vector2(r.end.x, r.position.y),
				Vector2(r.end.x - g, r.position.y + g),
				Vector2(r.position.x + g, r.position.y + g)
			]
		),
		PackedVector2Array(
			[
				Vector2(r.position.x, r.end.y),
				r.end,
				Vector2(r.end.x - g, r.end.y - g),
				Vector2(r.position.x + g, r.end.y - g)
			]
		),
		PackedVector2Array(
			[
				r.position,
				Vector2(r.position.x, r.end.y),
				Vector2(r.position.x + g, r.end.y - g),
				Vector2(r.position.x + g, r.position.y + g)
			]
		),
		PackedVector2Array(
			[
				Vector2(r.end.x, r.position.y),
				r.end,
				Vector2(r.end.x - g, r.end.y - g),
				Vector2(r.end.x - g, r.position.y + g)
			]
		),
	]
	for band: PackedVector2Array in bands:
		draw_polygon(band, PackedColorArray([red, red, clear, clear]))
