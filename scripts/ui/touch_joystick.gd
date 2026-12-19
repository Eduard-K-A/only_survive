class_name TouchJoystick
extends Control
## Draws the floating joystick and feeds touches to JoystickLogic (roadmap 3.2, D-020).
## Gameplay never reads this node: the Run scene copies `logic.output` to the player.

## Drawn with the v2 joystick base and knob art (A-041), slightly see-through.
const ALPHA: float = 0.85
const KNOB_FRACTION: float = 0.45

var logic: JoystickLogic
var _base: Texture2D
var _knob: Texture2D


func setup(config: ControlsConfig, settings: Dictionary) -> void:
	logic = JoystickLogic.new(
		config,
		float(settings.get("joystick_size", 1.0)),
		StringName(settings.get("joystick_side", "center"))
	)


func _ready() -> void:
	var kit: UiKitConfig = UiKit.config()
	_base = kit.joystick_base
	_knob = kit.knob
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
	return SafeArea.rect(self)


func _draw() -> void:
	if not logic.active:
		return
	var r: float = logic.radius()
	var tint: Color = Color(1.0, 1.0, 1.0, ALPHA)
	draw_texture_rect(_base, Rect2(logic.center - Vector2(r, r), Vector2(r, r) * 2.0), false, tint)
	var k: float = r * KNOB_FRACTION
	var at: Vector2 = logic.center + logic.output * r
	draw_texture_rect(_knob, Rect2(at - Vector2(k, k), Vector2(k, k) * 2.0), false, tint)
