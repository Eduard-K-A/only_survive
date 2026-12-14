class_name JoystickPreview
extends Control
## Circle the size of the joystick, shown under the size slider in Settings.

var radius: float = 0.0
var color: Color = Color.WHITE


func _process(_delta: float) -> void:
	custom_minimum_size.y = radius * 2.0


func _draw() -> void:
	draw_circle(Vector2(size.x / 2.0, radius), radius, color)
