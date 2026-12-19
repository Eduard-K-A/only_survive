class_name ToastView
extends Label
## Thin view of ToastQueue (roadmap 4.3): the chained toast frame above the joystick, centre
## (UI kit v2, Figma "HUD — Forest/Desert"). Rare drops use the Rare colour and always carry a
## rarity symbol and label (not colour alone, BP-70).

const FONT_SIZE: int = 40
## Distance from the bottom of the safe area to the toast's bottom edge.
const BOTTOM_PX: float = 560.0
const SIDE_MARGIN_PX: float = 180.0

var queue: ToastQueue
var _rare_color: Color = Color.WHITE


func setup(toast_queue: ToastQueue) -> void:
	queue = toast_queue
	var kit: UiKitConfig = UiKit.config()
	_rare_color = UiKit.rarity_color(UpgradeData.Rarity.RARE)
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	add_theme_font_size_override(&"font_size", UiText.px(FONT_SIZE))
	var frame: StyleBoxTexture = UiKit.frame(kit.toast_frame, kit.toast_margins)
	frame.content_margin_bottom = kit.toast_margins.w * 1.4
	add_theme_stylebox_override(&"normal", frame)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	var h: float = kit.toast_frame.get_height()
	var safe_bottom: float = SafeArea.insets(self).w
	offset_bottom = -(safe_bottom + BOTTOM_PX)
	offset_top = offset_bottom - h
	offset_left = SIDE_MARGIN_PX
	offset_right = -SIDE_MARGIN_PX


func _process(_delta: float) -> void:
	var toast: ToastQueue.Toast = queue.current() if queue != null else null
	visible = toast != null
	if toast == null:
		return
	text = toast.text
	add_theme_color_override(&"font_color", _rare_color if toast.rare else Color.WHITE)
	modulate.a = queue.alpha()
