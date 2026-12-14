# Player movement maths (roadmap 3.2): speed from stats, no faster diagonals, arena edges, freeze.
extends GdUnitTestSuite

const BOUNDS: Rect2 = Rect2(0, 0, 3000, 3000)
const START: Vector2 = Vector2(1500, 1500)


func test_full_input_moves_at_speed() -> void:
	var p: Vector2 = PlayerMotion.step(START, Vector2.RIGHT, 220.0, 0.5, BOUNDS, false)
	assert_vector(p).is_equal_approx(START + Vector2(110, 0), Vector2(0.001, 0.001))


func test_partial_input_moves_slower() -> void:
	var p: Vector2 = PlayerMotion.step(START, Vector2(0.5, 0), 200.0, 1.0, BOUNDS, false)
	assert_float(p.x - START.x).is_equal_approx(100.0, 0.001)


func test_diagonal_is_not_faster() -> void:
	var p: Vector2 = PlayerMotion.step(START, Vector2(1, 1), 200.0, 1.0, BOUNDS, false)
	assert_float(p.distance_to(START)).is_equal_approx(200.0, 0.001)


func test_edges_hold() -> void:
	var p: Vector2 = PlayerMotion.step(Vector2(2990, 10), Vector2(1, -1), 400.0, 1.0, BOUNDS, false)
	assert_vector(p).is_equal(Vector2(3000, 0))


func test_frozen_does_not_move() -> void:
	var p: Vector2 = PlayerMotion.step(START, Vector2.RIGHT, 220.0, 1.0, BOUNDS, true)
	assert_vector(p).is_equal(START)


func test_shrink_bounds_keeps_body_inside() -> void:
	var inner: Rect2 = PlayerMotion.walkable(BOUNDS, 30.0)
	assert_vector(inner.position).is_equal(Vector2(30, 30))
	assert_vector(inner.end).is_equal(Vector2(2970, 2970))
