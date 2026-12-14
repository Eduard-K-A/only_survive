class_name ToastView
extends Label
## Thin view of ToastQueue (roadmap 4.3): below the HUD strip, centre. Rare drops use the
## highlight colour and always carry a rarity symbol and label (not colour alone, BP-70).

const FONT_SIZE: int = 44
const TOP_PX: float = 330.0
const RARE_COLOR: Color = Color(1.0, 0.8, 0.3)

var queue: ToastQueue


func setup(toast_queue: ToastQueue) -> void:
	queue = toast_queue
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_theme_font_size_override(&"font_size", FONT_SIZE)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_TOP_WIDE)
	var safe_top: float = 0.0
	if OS.has_feature("mobile"):
		safe_top = float(DisplayServer.get_display_safe_area().position.y)
	offset_top = safe_top + TOP_PX


func _process(_delta: float) -> void:
	var toast: ToastQueue.Toast = queue.current() if queue != null else null
	visible = toast != null
	if toast == null:
		return
	text = toast.text
	var tint: Color = RARE_COLOR if toast.rare else Color.WHITE
	tint.a = queue.alpha()
	modulate = tint
