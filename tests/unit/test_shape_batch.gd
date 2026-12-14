# ShapeBatch (roadmap 7.2): one MultiMesh for many shapes; fixed capacity, extras skipped.
extends GdUnitTestSuite


func test_adds_up_to_capacity_and_shows_only_used() -> void:
	var b: ShapeBatch = auto_free(ShapeBatch.new()) as ShapeBatch
	b.setup(2)
	b.begin()
	b.add(Vector2(10, 20), 5.0, Color.RED, ShapeBatch.Shape.CIRCLE)
	b.add(Vector2(0, 0), 3.0, Color.BLUE, ShapeBatch.Shape.DIAMOND, 0.3)
	b.add(Vector2(1, 1), 3.0, Color.BLUE, ShapeBatch.Shape.SQUARE)
	b.end()
	assert_int(b.count()).is_equal(2)
	assert_int(b.multimesh.visible_instance_count).is_equal(2)
	# Instance transforms and colours are not readable back from the headless renderer;
	# shapes and sizes are checked on the emulator screenshots instead.


func test_begin_resets() -> void:
	var b: ShapeBatch = auto_free(ShapeBatch.new()) as ShapeBatch
	b.setup(4)
	b.begin()
	b.add(Vector2.ZERO, 1.0, Color.WHITE, ShapeBatch.Shape.CIRCLE)
	b.end()
	b.begin()
	b.end()
	assert_int(b.multimesh.visible_instance_count).is_equal(0)
