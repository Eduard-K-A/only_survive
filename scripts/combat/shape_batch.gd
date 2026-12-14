class_name ShapeBatch
extends MultiMeshInstance2D
## Draws many flat shapes in one draw call (roadmap 7.2, Godot "Optimization using MultiMeshes").
## Each frame: begin(), add() per shape, end(). Capacity is fixed at setup; extra shapes are
## skipped rather than growing the buffer mid-run.

enum Shape { CIRCLE, SQUARE, DIAMOND, STAR }

const SHADER: Shader = preload("res://scripts/combat/shape_batch.gdshader")

## Half-size of the batch's bounds; far larger than any arena.
const CULL_EXTENT_PX: float = 100000.0

var _count: int = 0


func setup(capacity: int) -> void:
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_2D
	mm.use_colors = true
	mm.use_custom_data = true
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2.ONE
	mm.mesh = quad
	mm.instance_count = maxi(capacity, 1)
	mm.visible_instance_count = 0
	# Never cull the batch: its shapes span the whole arena and change every frame.
	mm.custom_aabb = AABB(
		Vector3(-CULL_EXTENT_PX, -CULL_EXTENT_PX, -1.0),
		Vector3(CULL_EXTENT_PX * 2.0, CULL_EXTENT_PX * 2.0, 2.0)
	)
	multimesh = mm
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = SHADER
	material = mat


func begin() -> void:
	_count = 0


## Adds one shape centred at `at` (local px) with the given radius. `ring` > 0 draws only an
## outer band that wide, as a fraction of the radius.
func add(at: Vector2, radius: float, color: Color, shape: Shape, ring: float = 0.0) -> void:
	if _count >= multimesh.instance_count:
		return
	var d: float = radius * 2.0
	multimesh.set_instance_transform_2d(_count, Transform2D(0.0, Vector2(d, d), 0.0, at))
	multimesh.set_instance_color(_count, color)
	multimesh.set_instance_custom_data(_count, Color(float(shape), ring, 0.0, 0.0))
	_count += 1


func end() -> void:
	multimesh.visible_instance_count = _count


func count() -> int:
	return _count
