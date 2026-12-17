class_name Arena
extends Node2D
## Graybox arena floor: a filled rectangle with a grid so movement is visible.

const FLOOR_COLOR: Color = Color(0.22, 0.21, 0.24)
const GRID_COLOR: Color = Color(0.3, 0.29, 0.33)
const EDGE_COLOR: Color = Color(0.8, 0.3, 0.3)
const GRID_STEP_PX: float = 200.0
const EDGE_WIDTH_PX: float = 8.0

var rect: Rect2 = Rect2()
## Floor colour; BiomeManager sets it per biome.
var floor_color: Color = FLOOR_COLOR:
	set(value):
		floor_color = value
		queue_redraw()
var ground_texture: Texture2D:
	set(value):
		ground_texture = value
		queue_redraw()
var ground_texture_alpha: float = 0.0:
	set(value):
		ground_texture_alpha = value
		queue_redraw()


func setup(size: Vector2) -> void:
	rect = Rect2(Vector2.ZERO, size)
	queue_redraw()


func _draw() -> void:
	draw_rect(rect, floor_color)
	if ground_texture != null:
		draw_texture_rect(ground_texture, rect, true, Color(1.0, 1.0, 1.0, ground_texture_alpha))
		return
	var x: float = GRID_STEP_PX
	while x < rect.size.x:
		draw_line(Vector2(x, 0.0), Vector2(x, rect.size.y), GRID_COLOR)
		x += GRID_STEP_PX
	var y: float = GRID_STEP_PX
	while y < rect.size.y:
		draw_line(Vector2(0.0, y), Vector2(rect.size.x, y), GRID_COLOR)
		y += GRID_STEP_PX
	draw_rect(rect, EDGE_COLOR, false, EDGE_WIDTH_PX)
