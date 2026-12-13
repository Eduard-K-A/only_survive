class_name Pool
extends Node
## Fixed-size object pool (architecture.md "Pooling"). Nodes are created once in setup() and
## reused: acquire() activates one, release() deactivates it. Nodes are never freed by the pool
## user. A pooled node may define on_acquire() and on_release() to reset its own state.
## The pool does not grow: when empty, acquire() returns null and the caller skips the spawn,
## which also enforces the live caps from WaveTable.

var _available: Array[Node] = []
var _active: Dictionary[Node, bool] = {}


## `factory` returns a new Node; called `size` times. Nodes become children of this pool.
func setup(factory: Callable, size: int) -> void:
	for i: int in size:
		var node: Node = factory.call()
		add_child(node)
		_deactivate(node)
		_available.append(node)


func acquire() -> Node:
	if _available.is_empty():
		return null
	var node: Node = _available.pop_back()
	_active[node] = true
	_activate(node)
	if node.has_method(&"on_acquire"):
		node.call(&"on_acquire")
	return node


func release(node: Node) -> void:
	if not _active.has(node):
		return
	_active.erase(node)
	if node.has_method(&"on_release"):
		node.call(&"on_release")
	_deactivate(node)
	_available.append(node)


func release_all() -> void:
	for node: Node in _active.keys():
		release(node)


func active_count() -> int:
	return _active.size()


func available_count() -> int:
	return _available.size()


func _activate(node: Node) -> void:
	node.process_mode = Node.PROCESS_MODE_INHERIT
	var item: CanvasItem = node as CanvasItem
	if item != null:
		item.visible = true


func _deactivate(node: Node) -> void:
	node.process_mode = Node.PROCESS_MODE_DISABLED
	var item: CanvasItem = node as CanvasItem
	if item != null:
		item.visible = false
