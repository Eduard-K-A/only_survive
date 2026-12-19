class_name UiKitConfig
extends Resource
## The approved UI kit (v1 A-033, v2 A-041) at game size: inked 9-slice frames, rarity
## colours, bar sizes and fonts (balance_data.md "UI kit" and "UI kit v2"). Read through UiKit;
## views keep no colours or sizes of their own.

@export_group("Frames")
@export var panel: Texture2D
## 9-slice margins are left, top, right, bottom in game px.
@export var panel_margins: Vector4i = Vector4i(34, 34, 34, 34)
@export var panel_stone: Texture2D
@export var card: Texture2D
## Light rim of the card frame alone, tinted with the rarity colour over the card. Optional.
@export var card_rim: Texture2D
@export var card_margins: Vector4i = Vector4i(36, 36, 36, 36)
## Landscape card (level-up, shop rows, item detail): arrow tip and socket on the left.
@export var card_wide: Texture2D
@export var card_wide_margins: Vector4i = Vector4i(120, 40, 40, 40)
@export var button_default: Texture2D
@export var button_pressed: Texture2D
@export var button_disabled: Texture2D
@export var button_margins: Vector4i = Vector4i(35, 35, 35, 35)
## Primary action art (lantern rim). When set, primary buttons use it instead of the tint.
@export var button_primary_default: Texture2D
@export var button_primary_pressed: Texture2D
@export var button_primary_disabled: Texture2D
@export var bar: Texture2D
@export var bar_margins: Vector4i = Vector4i(11, 11, 11, 11)
## Inside the bar frame: the fill starts this far in from every edge.
@export var bar_fill_inset_px: float = 7.0
## Text and icons keep this much room inside a frame's border.
@export var content_padding_px: int = 14

@export_group("Controls")
@export var tab_selected: Texture2D
@export var tab_idle: Texture2D
@export var chip: Texture2D
@export var toggle_track: Texture2D
## Tabs, chip and toggle track share these margins.
@export var control_margins: Vector4i = Vector4i(48, 40, 48, 40)
## Rails with chips and bolts tile their middle instead of stretching it.
@export var tile_rails: bool = false
@export var knob: Texture2D
@export var joystick_base: Texture2D
@export var toast_frame: Texture2D
@export var toast_margins: Vector4i = Vector4i(140, 40, 40, 40)
@export var badge: Texture2D
@export var label_parchment: Texture2D
@export var label_margins: Vector4i = Vector4i(80, 40, 80, 40)
@export var socket: Texture2D
@export var socket_margins: Vector4i = Vector4i(48, 48, 48, 48)
@export var divider: Texture2D

@export_group("Colours")
@export var text_primary: Color = Color("#F5F0E5")
@export var text_secondary: Color = Color("#B6B5B1")
@export var text_disabled: Color = Color("#85868A")
## Rarity order matches UpgradeData.Rarity, then legendary (items).
@export var rarity_colors: Array[Color] = [
	Color("#B6B5B1"), Color("#53BCEB"), Color("#8B50D8"), Color("#F4C84A")
]
## Primary buttons (Play, Resume) warm their frame with this.
@export var primary_tint: Color = Color("#F2B27A")
@export var scrim: Color = Color(0.09, 0.09, 0.098, 0.7)
## HUD top gradient: Ink Black at this alpha at the top, fading to clear.
@export var hud_shade_alpha: float = 0.5
@export var hud_shade_height_px: float = 300.0

@export_group("Bars")
@export var hp_bar_size: Vector2 = Vector2(360.0, 36.0)
@export var xp_bar_height_px: float = 24.0
@export var boss_bar_size: Vector2 = Vector2(760.0, 32.0)
@export var hp_color: Color = Color("#D94343")
@export var xp_color: Color = Color("#53BCEB")
@export var boss_color: Color = Color("#872D35")

@export_group("Icons")
@export var coin_icon: Texture2D
@export var diamond_icon: Texture2D
@export var currency_icon_px: float = 56.0
@export var card_icon_px: float = 112.0
@export var shop_icon_px: float = 96.0

@export_group("Camp")
## Ground tiled behind the camp, darkened by `camp_dim` (Ink Black at this alpha).
@export var camp_ground: Texture2D
@export var camp_dim: float = 0.6
## Warm lantern light behind the hero: colour, strongest alpha, diameter.
@export var lantern_glow_color: Color = Color("#E67A2E")
@export var lantern_glow_alpha: float = 0.35
@export var lantern_glow_px: float = 560.0

@export_group("Fonts")
## Cinzel Bold (titles, headings). Null keeps the engine font.
@export var title_font: Font
## Noto Sans (body, captions). Null keeps the engine font.
@export var body_font: Font


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	for t: Texture2D in [panel, card, button_default, button_pressed, button_disabled, bar]:
		if t == null:
			errors.append("a frame texture is missing")
	if rarity_colors.size() < 4:
		errors.append("rarity_colors needs 4 colours")
	if coin_icon == null or diamond_icon == null:
		errors.append("currency icons are missing")
	if bar_fill_inset_px * 2.0 >= xp_bar_height_px:
		errors.append("bar_fill_inset_px leaves no room for the XP fill")
	return errors
