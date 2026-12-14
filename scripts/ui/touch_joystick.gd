class_name TouchJoystick
extends Control
## Draws the floating joystick and feeds touches to JoystickLogic (roadmap 3.2, D-020).
## Gameplay never reads this node: the Run scene copies `logic.output` to the player.

const BASE_COLOR: Color = Color(1.0, 1.0, 1.0, 0.18)
const KNOB_COLOR: Color = Color(1.0, 1.0, 1.0, 0.55)
const KNOB_FRACTION: float = 0.45

var logic: JoystickLogic


func setup(config: ControlsConfig, settings: Dictionary) -> void:
	logic = JoystickLogic.new(
		config,
		float(settings.get("joystick_size", 1.0)),
		StringName(settings.get("joystick_side", "center"))
	)


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _input(event: InputEvent) -> void:
	var touch: InputEventScreenTouch = event as InputEventScreenTouch
	if touch != null:
		if touch.pressed:
			logic.press(touch.index, touch.position, safe_area())
		else:
			logic.release(touch.index)
		queue_redraw()
		return
	var drag: InputEventScreenDrag = event as InputEventScreenDrag
	if drag != null:
		logic.drag(drag.index, drag.position)
		queue_redraw()


## The display's safe area in viewport coordinates (whole viewport off mobile).
func safe_area() -> Rect2:
	var viewport: Rect2 = get_viewport_rect()
	var window: Vector2 = Vector2(DisplayServer.window_get_size())
	if not OS.has_feature("mobile") or window.x <= 0.0 or window.y <= 0.0:
		return viewport
	var ratio: Vector2 = viewport.size / window
	var safe: Rect2 = Rect2(DisplayServer.get_display_safe_area())
	return Rect2(safe.position * ratio, safe.size * ratio).intersection(viewport)


func _draw() -> void:
	if not logic.active:
		return
	var r: float = logic.radius()
	draw_circle(logic.center, r, BASE_COLOR)
	draw_circle(logic.center + logic.output * r, r * KNOB_FRACTION, KNOB_COLOR)
