class_name WaveBanner
extends Label
## Thin view of WaveBannerModel (roadmap 3.7): top centre, below the safe area.

const FONT_SIZE: int = 64
const TOP_MARGIN_PX: float = 220.0

var model: WaveBannerModel


func setup(banner: WaveBannerModel) -> void:
	model = banner
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_theme_font_size_override(&"font_size", FONT_SIZE)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_TOP_WIDE)
	var safe_top: float = 0.0
	if OS.has_feature("mobile"):
		safe_top = float(DisplayServer.get_display_safe_area().position.y)
	offset_top = safe_top + TOP_MARGIN_PX


func _process(_delta: float) -> void:
	if model == null:
		return
	visible = model.is_visible()
	text = model.text
	modulate.a = model.alpha()
