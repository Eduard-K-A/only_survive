# Pool pre-allocates, reuses nodes, never frees them, and resets them on acquire/release.
extends GdUnitTestSuite


class Pooled:
	extends Node2D
	var acquired_count: int = 0
	var released_count: int = 0

	func on_acquire() -> void:
		acquired_count += 1

	func on_release() -> void:
		released_count += 1


var _created: int = 0


func _factory() -> Node:
	_created += 1
	return Pooled.new()


func _make_pool(size: int) -> Pool:
	_created = 0
	var pool: Pool = auto_free(Pool.new())
	add_child(pool)
	pool.setup(_factory, size)
	return pool


func test_preallocates_inactive_nodes() -> void:
	var pool: Pool = _make_pool(5)
	assert_int(_created).is_equal(5)
	assert_int(pool.available_count()).is_equal(5)
	assert_int(pool.active_count()).is_equal(0)
	for child: Node in pool.get_children():
		assert_bool(child.process_mode == Node.PROCESS_MODE_DISABLED).is_true()
		assert_bool((child as Node2D).visible).is_false()


func test_acquire_activates_and_calls_hook() -> void:
	var pool: Pool = _make_pool(2)
	var node: Pooled = pool.acquire() as Pooled
	assert_object(node).is_not_null()
	assert_bool(node.visible).is_true()
	assert_bool(node.process_mode == Node.PROCESS_MODE_INHERIT).is_true()
	assert_int(node.acquired_count).is_equal(1)
	assert_int(pool.active_count()).is_equal(1)
	assert_int(pool.available_count()).is_equal(1)


func test_release_returns_node_for_reuse() -> void:
	var pool: Pool = _make_pool(1)
	var first: Pooled = pool.acquire() as Pooled
	pool.release(first)
	assert_int(first.released_count).is_equal(1)
	assert_bool(first.visible).is_false()
	var second: Pooled = pool.acquire() as Pooled
	assert_object(second).is_same(first)
	assert_int(_created).is_equal(1)


func test_exhausted_pool_returns_null_without_growing() -> void:
	var pool: Pool = _make_pool(2)
	pool.acquire()
	pool.acquire()
	assert_object(pool.acquire()).is_null()
	assert_int(_created).is_equal(2)


func test_release_is_idempotent_and_ignores_foreign_nodes() -> void:
	var pool: Pool = _make_pool(1)
	var node: Pooled = pool.acquire() as Pooled
	pool.release(node)
	pool.release(node)
	assert_int(pool.available_count()).is_equal(1)
	var stranger: Pooled = auto_free(Pooled.new())
	pool.release(stranger)
	assert_int(pool.available_count()).is_equal(1)


func test_release_all() -> void:
	var pool: Pool = _make_pool(3)
	pool.acquire()
	pool.acquire()
	pool.release_all()
	assert_int(pool.active_count()).is_equal(0)
	assert_int(pool.available_count()).is_equal(3)
