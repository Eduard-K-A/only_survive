class_name ToastQueue
extends RefCounted
## Short messages that never block play (roadmap 4.3). One shows at a time; a key can only be
## pushed once (so pause/resume can't repeat a wave toast); rare-drop toasts are never dropped.
## Node-free; the view reads `current()` and `alpha()`.


class Toast:
	var text: String = ""
	var rare: bool = false
	var duration_s: float = 0.0


var max_queued: int
var left_s: float = 0.0

var _fade_s: float
var _queue: Array[Toast] = []
var _seen: Dictionary[String, bool] = {}


func _init(queued_limit: int, fade_s: float) -> void:
	max_queued = maxi(1, queued_limit)
	_fade_s = maxf(0.0, fade_s)


## Adds a toast unless `key` was already pushed. Returns false when ignored.
func push(key: String, text: String, duration_s: float, rare: bool = false) -> bool:
	if _seen.has(key):
		return false
	_seen[key] = true
	var t: Toast = Toast.new()
	t.text = text
	t.rare = rare
	t.duration_s = duration_s
	_queue.append(t)
	if _queue.size() == 1:
		left_s = duration_s
	_trim()
	return true


func tick(delta: float) -> void:
	if _queue.is_empty():
		return
	left_s -= delta
	if left_s <= 0.0:
		_queue.pop_front()
		left_s = _queue[0].duration_s if not _queue.is_empty() else 0.0


func current() -> Toast:
	return null if _queue.is_empty() else _queue[0]


## Texts of the showing and waiting toasts, in order.
func texts() -> Array[String]:
	var out: Array[String] = []
	for t: Toast in _queue:
		out.append(t.text)
	return out


func size() -> int:
	return _queue.size()


func alpha() -> float:
	if _queue.is_empty():
		return 0.0
	if _fade_s <= 0.0 or left_s >= _fade_s:
		return 1.0
	return maxf(0.0, left_s / _fade_s)


func clear() -> void:
	_queue.clear()
	_seen.clear()
	left_s = 0.0


## Over the limit: drop the oldest waiting (not showing) normal toast; rare ones stay.
func _trim() -> void:
	while _queue.size() > max_queued:
		var dropped: bool = false
		for i: int in range(1, _queue.size()):
			if not _queue[i].rare:
				_queue.remove_at(i)
				dropped = true
				break
		if not dropped:
			return
