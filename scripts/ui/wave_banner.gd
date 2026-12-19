class_name WaveBanner
extends Label
## Thin view of WaveBannerModel (roadmap 3.7): a parchment label under the HUD chips, top centre
## (UI kit v2, Figma "HUD — Forest").

const FONT_SIZE: int = 52
const TOP_MARGIN_PX: float = 330.0
const SIDE_MARGIN_PX: float = 150.0
const INK: Color = Color("#171719")

var model: WaveBannerModel


func setup(banner: WaveBannerModel) -> void:
	model = banner
	var kit: UiKitConfig = UiKit.config()
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_theme_font_size_override(&"font_size", UiText.px(FONT_SIZE))
	add_theme_color_override(&"font_color", INK)
	if kit.title_font != null:
		add_theme_font_override(&"font", kit.title_font)
	add_theme_stylebox_override(&"normal", UiKit.frame(kit.label_parchment, kit.label_margins))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_TOP_WIDE)
	var safe_top: float = SafeArea.insets(self).y
	offset_top = safe_top + TOP_MARGIN_PX
	offset_left = SIDE_MARGIN_PX
	offset_right = -SIDE_MARGIN_PX
	custom_minimum_size.y = kit.label_parchment.get_height()


func _process(_delta: float) -> void:
	if model == null:
		return
	visible = model.is_visible()
	text = model.text.to_upper()
	modulate.a = model.alpha()
