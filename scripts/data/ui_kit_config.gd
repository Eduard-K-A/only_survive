class_name UiKitConfig
extends Resource
## The approved UI kit (A-033) at game size: inked 9-slice frames, rarity colours, bar sizes and
## fonts (balance_data.md "UI kit"). Read through UiKit; views keep no colours or sizes of
## their own.

@export_group("Frames")
@export var panel: Texture2D
@export var panel_margin_px: int = 34
@export var card: Texture2D
## Light rim of the card frame alone, tinted with the rarity colour over the card.
@export var card_rim: Texture2D
@export var card_margin_px: int = 36
@export var button_default: Texture2D
@export var button_pressed: Texture2D
@export var button_disabled: Texture2D
@export var button_margin_px: int = 35
@export var bar: Texture2D
@export var bar_margin_px: int = 11
## Inside the bar frame: the fill starts this far in from every edge.
@export var bar_fill_inset_px: float = 7.0
## Text and icons keep this much room inside a frame's border.
@export var content_padding_px: int = 14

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

@export_group("Fonts")
## Cinzel Bold (titles, headings). Null keeps the engine font.
@export var title_font: Font
## Noto Sans (body, captions). Null keeps the engine font.
@export var body_font: Font


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	for t: Texture2D in [
		panel, card, card_rim, button_default, button_pressed, button_disabled, bar
	]:
		if t == null:
			errors.append("a frame texture is missing")
	if rarity_colors.size() < 4:
		errors.append("rarity_colors needs 4 colours")
	if coin_icon == null or diamond_icon == null:
		errors.append("currency icons are missing")
	if bar_fill_inset_px * 2.0 >= xp_bar_height_px:
		errors.append("bar_fill_inset_px leaves no room for the XP fill")
	return errors
