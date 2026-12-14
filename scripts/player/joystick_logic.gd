class_name JoystickLogic
extends RefCounted
## Floating virtual joystick (D-020), without nodes. A press inside the touch zone sets the
## centre; dragging gives an analog output of length 0..1, rescaled past the dead zone so
## movement starts smoothly. Only the finger that started it counts.

const SIDE_LEFT: StringName = &"left"
const SIDE_RIGHT: StringName = &"right"

var active: bool = false
var center: Vector2 = Vector2.ZERO
var output: Vector2 = Vector2.ZERO

var _config: ControlsConfig
var _size: float
var _side: StringName
var _touch_index: int = -1


## `size` and `side` come from profile settings joystick_size / joystick_side.
func _init(config: ControlsConfig, size: float = 1.0, side: StringName = &"center") -> void:
	_config = config
	_size = clampf(size, config.size_min, config.size_max)
	_side = side


func radius() -> float:
	return _config.joystick_radius_px * _size


## Area where a press may start the joystick: the bottom of the safe area, one half if a side
## is set.
func zone_for(safe_area: Rect2) -> Rect2:
	var height: float = safe_area.size.y * _config.zone_height_fraction
	var zone: Rect2 = Rect2(
		safe_area.position.x, safe_area.end.y - height, safe_area.size.x, height
	)
	var half: float = zone.size.x / 2.0
	if _side == SIDE_LEFT:
		zone.size.x = half
	elif _side == SIDE_RIGHT:
		zone.position.x += half
		zone.size.x = half
	return zone


## Returns true if this press started the joystick.
func press(index: int, position: Vector2, safe_area: Rect2) -> bool:
	if active or not zone_for(safe_area).has_point(position):
		return false
	active = true
	_touch_index = index
	center = position
	output = Vector2.ZERO
	return true


func drag(index: int, position: Vector2) -> void:
	if not active or index != _touch_index:
		return
	var offset: Vector2 = position - center
	var r: float = radius()
	var dead: float = r * _config.dead_zone
	var distance: float = offset.length()
	if distance <= dead:
		output = Vector2.ZERO
		return
	output = offset / distance * minf(1.0, (distance - dead) / (r - dead))


func release(index: int) -> void:
	if index != _touch_index:
		return
	active = false
	_touch_index = -1
	output = Vector2.ZERO
