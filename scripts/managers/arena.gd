class_name Arena
extends Node2D
## Arena floor. Graybox: a filled rectangle with a grid and a red edge line. With biome art: the
## tiled ground texture, plus the biome's border band just outside the playable rect (art plan
## 8a), drawn under the ground's cross-fade alpha.

const FLOOR_COLOR: Color = Color(0.22, 0.21, 0.24)
const GRID_COLOR: Color = Color(0.3, 0.29, 0.33)
const EDGE_COLOR: Color = Color(0.8, 0.3, 0.3)
const GRID_STEP_PX: float = 200.0
const EDGE_WIDTH_PX: float = 8.0

## Playable area; the hero is clamped to it.
var rect: Rect2 = Rect2()
## How far the drawn world (ground and border) reaches past `rect` on every side.
var outside_px: float = 0.0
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
## Biome whose border is drawn; null or a biome without border art draws none.
var border_biome: BiomeData:
	set(value):
		border_biome = value
		queue_redraw()


func setup(size: Vector2, border_outside_px: float = 0.0) -> void:
	rect = Rect2(Vector2.ZERO, size)
	outside_px = border_outside_px
	queue_redraw()


## Everything drawn, border band included; the camera is limited to this.
func world_rect() -> Rect2:
	return rect.grow(outside_px)


func _draw() -> void:
	var world: Rect2 = world_rect()
	draw_rect(world, floor_color)
	if ground_texture != null:
		var tint: Color = Color(1.0, 1.0, 1.0, ground_texture_alpha)
		draw_texture_rect(ground_texture, world, true, tint)
		if border_biome != null and border_biome.has_border():
			_draw_border(border_biome, world, tint)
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


func _draw_border(b: BiomeData, world: Rect2, tint: Color) -> void:
	var tops: Array[Texture2D] = [b.border_top, b.border_top_b]
	var sides: Array[Texture2D] = [b.border_side, b.border_side_b]
	var step_x: float = b.border_top.get_width() - b.border_overlap_px
	var i: int = 0
	var x: float = world.position.x
	while x < world.end.x:
		var top: Texture2D = tops[i % 2]
		draw_texture_rect(top, Rect2(Vector2(x, world.position.y), top.get_size()), false, tint)
		var bottom: Vector2 = Vector2(x, world.end.y - b.border_bottom.get_height())
		draw_texture_rect(b.border_bottom, Rect2(bottom, b.border_bottom.get_size()), false, tint)
		x += step_x
		i += 1
	var step_y: float = b.border_side.get_height() - b.border_overlap_px
	i = 0
	var y: float = world.position.y
	while y < world.end.y:
		var left: Texture2D = sides[i % 2]
		draw_texture_rect(left, Rect2(Vector2(world.position.x, y), left.get_size()), false, tint)
		# The right side starts on the other version and is mirrored.
		_draw_mirrored(sides[(i + 1) % 2], Vector2(world.end.x, y), tint)
		y += step_y
		i += 1
	_draw_corner(b.border_corner_top, world.position, false, tint)
	_draw_corner(b.border_corner_top, Vector2(world.end.x, world.position.y), true, tint)
	if b.border_corner_bottom != null:
		var low: float = world.end.y - b.border_corner_bottom.get_height()
		_draw_corner(b.border_corner_bottom, Vector2(world.position.x, low), false, tint)
		_draw_corner(b.border_corner_bottom, Vector2(world.end.x, low), true, tint)


## `at` is the corner's outer top point: its left edge, or its right edge when mirrored.
func _draw_corner(texture: Texture2D, at: Vector2, mirrored: bool, tint: Color) -> void:
	if texture == null:
		return
	if mirrored:
		_draw_mirrored(texture, at, tint)
	else:
		draw_texture_rect(texture, Rect2(at, texture.get_size()), false, tint)


## Draws `texture` flipped horizontally with its right edge at `right_top`.
func _draw_mirrored(texture: Texture2D, right_top: Vector2, tint: Color) -> void:
	draw_set_transform(right_top, 0.0, Vector2(-1.0, 1.0))
	draw_texture_rect(texture, Rect2(Vector2.ZERO, texture.get_size()), false, tint)
	draw_set_transform(Vector2.ZERO)
