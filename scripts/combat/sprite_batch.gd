class_name SpriteBatch
extends Node2D
## Draws many sprites from one atlas (roadmap 7.2). Every sprite is a region of the same texture,
## so the canvas renderer batches them into one draw call. Each frame: begin(), add() per sprite,
## end(). Capacity is fixed at setup; extra sprites are skipped.

var _atlas: Texture2D
var _capacity: int = 0
var _count: int = 0
var _drawn: int = 0
var _xform: Array[Transform2D] = []
var _dest: Array[Rect2] = []
var _src: Array[Rect2] = []
var _tint: Array[Color] = []


func setup(capacity: int, atlas: Texture2D) -> void:
	_capacity = maxi(capacity, 1)
	_atlas = atlas
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


func begin() -> void:
	_count = 0
	_xform.clear()
	_dest.clear()
	_src.clear()
	_tint.clear()


## Adds one sprite of `size_px` centred at `at`, turned by `angle`, showing atlas region `uv`
## (x, y, w, h in 0..1).
func add(
	at: Vector2, size_px: Vector2, uv: Vector4, tint: Color = Color.WHITE, angle: float = 0.0
) -> void:
	if _count >= _capacity or uv.z <= 0.0 or _atlas == null:
		return
	var tex: Vector2 = _atlas.get_size()
	_xform.append(Transform2D(angle, at))
	_dest.append(Rect2(-size_px * 0.5, size_px))
	_src.append(Rect2(uv.x * tex.x, uv.y * tex.y, uv.z * tex.x, uv.w * tex.y))
	_tint.append(tint)
	_count += 1


## Redraws only when there is something to show or something to clear, so an idle batch costs
## nothing on screen.
func end() -> void:
	if _count > 0 or _drawn > 0:
		queue_redraw()
	_drawn = _count


func count() -> int:
	return _count


func _draw() -> void:
	for i: int in _count:
		draw_set_transform_matrix(_xform[i])
		draw_texture_rect_region(_atlas, _dest[i], _src[i], _tint[i])
	draw_set_transform_matrix(Transform2D.IDENTITY)
