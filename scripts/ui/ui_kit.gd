class_name UiKit
extends RefCounted
## Builds the shared look from UiKitConfig: one Theme for buttons, panels and labels, and the
## frame styles views draw by hand (HUD bars, rarity cards). Every screen root sets
## `theme = UiKit.theme()`, so no project-wide theme setting is needed.

const CONFIG_PATH: String = "res://resources/ui/ui_kit_v2.tres"

static var _config: UiKitConfig
static var _theme: Theme


static func config() -> UiKitConfig:
	if _config == null:
		_config = load(CONFIG_PATH) as UiKitConfig
	return _config


static func theme() -> Theme:
	if _theme == null:
		_theme = _build_theme(config())
	return _theme


## A 9-slice style from one frame texture. `margins` are left, top, right, bottom; `pad` is
## extra room for content inside the border; `tile` repeats the middle instead of stretching it.
static func frame(
	texture: Texture2D, margins: Vector4i, pad: int = 0, tile: bool = false
) -> StyleBoxTexture:
	var s: StyleBoxTexture = StyleBoxTexture.new()
	s.texture = texture
	s.texture_margin_left = margins.x
	s.texture_margin_top = margins.y
	s.texture_margin_right = margins.z
	s.texture_margin_bottom = margins.w
	s.content_margin_left = margins.x * 0.5 + pad
	s.content_margin_top = margins.y * 0.5 + pad
	s.content_margin_right = margins.z * 0.5 + pad
	s.content_margin_bottom = margins.w * 0.5 + pad
	if tile:
		s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	return s


static func rarity_color(rarity: int) -> Color:
	var colors: Array[Color] = config().rarity_colors
	return colors[clampi(rarity, 0, colors.size() - 1)]


## Primary action (Play, Resume): the lantern-rim art when the kit has it, else the button
## frames warmed with the accent tint. Built from the config, so it works before the button is
## in the tree.
static func make_primary(b: Button) -> void:
	var c: UiKitConfig = config()
	var pad: int = c.content_padding_px
	var own: bool = c.button_primary_default != null
	var states: Dictionary[StringName, Texture2D] = {
		&"normal": c.button_primary_default if own else c.button_default,
		&"hover": c.button_primary_default if own else c.button_default,
		&"pressed": c.button_primary_pressed if own else c.button_pressed,
		&"hover_pressed": c.button_primary_pressed if own else c.button_pressed,
	}
	if own:
		states[&"disabled"] = c.button_primary_disabled
	for state: StringName in states:
		var s: StyleBoxTexture = frame(states[state], c.button_margins, pad)
		if not own:
			s.modulate_color = c.primary_tint
		b.add_theme_stylebox_override(state, s)


## Title text: the title font when one is set.
static func make_title(l: Label) -> void:
	var c: UiKitConfig = config()
	if c.title_font != null:
		l.add_theme_font_override(&"font", c.title_font)


static func _build_theme(c: UiKitConfig) -> Theme:
	var t: Theme = Theme.new()
	if c.body_font != null:
		t.default_font = c.body_font
	var pad: int = c.content_padding_px
	var normal: StyleBoxTexture = frame(c.button_default, c.button_margins, pad)
	var pressed: StyleBoxTexture = frame(c.button_pressed, c.button_margins, pad)
	t.set_stylebox(&"normal", &"Button", normal)
	t.set_stylebox(&"hover", &"Button", normal)
	t.set_stylebox(&"focus", &"Button", StyleBoxEmpty.new())
	t.set_stylebox(&"pressed", &"Button", pressed)
	t.set_stylebox(&"hover_pressed", &"Button", pressed)
	t.set_stylebox(&"disabled", &"Button", frame(c.button_disabled, c.button_margins, pad))
	for key: StringName in [&"font_color", &"font_hover_color", &"font_focus_color"]:
		t.set_color(key, &"Button", c.text_primary)
	t.set_color(&"font_pressed_color", &"Button", c.text_primary)
	t.set_color(&"font_hover_pressed_color", &"Button", c.text_primary)
	t.set_color(&"font_disabled_color", &"Button", c.text_disabled)
	t.set_stylebox(&"panel", &"PanelContainer", frame(c.panel, c.panel_margins, pad * 2))
	t.set_color(&"font_color", &"Label", c.text_primary)
	return t
