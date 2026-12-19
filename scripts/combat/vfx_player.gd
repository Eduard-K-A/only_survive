class_name VfxPlayer
extends Node2D
## Combat effects (A-030) from one atlas in one batch (roadmap 7.2). One-shots play once and are
## dropped; `hold()` draws a warning ring for this frame only at a given progress. Effects flagged
## `follow` move with the point passed to step() (the hero): their `at` is an offset from it.
## Gameplay never reads this node.

var _art: VfxArt
var _batch: SpriteBatch
var _clips: Array[StringName] = []
var _pos: PackedVector2Array = []
var _age: PackedFloat32Array = []
var _scale: PackedFloat32Array = []
var _angle: PackedFloat32Array = []
var _follow: Array[bool] = []
var _held: Array[Dictionary] = []
var _anchor: Vector2 = Vector2.ZERO


func setup(art: VfxArt) -> void:
	_art = art
	_batch = SpriteBatch.new()
	_batch.name = "SpriteBatch"
	_batch.setup(art.max_live, art.atlas)
	add_child(_batch)


func play(
	clip: StringName, at: Vector2, scale_by: float = 1.0, angle: float = 0.0, follow: bool = false
) -> void:
	if _clips.size() >= _art.max_live or not _art.clips.has(clip):
		return
	_clips.append(clip)
	_pos.append(at)
	_age.append(0.0)
	_scale.append(scale_by)
	_angle.append(angle)
	_follow.append(follow)


## Draws `clip` at progress `ratio` (0..1) this frame, `width_px` wide (ground warning rings).
func hold(clip: StringName, at: Vector2, ratio: float, width_px: float) -> void:
	_held.append({"clip": clip, "at": at, "ratio": ratio, "width": width_px})


func live_count() -> int:
	return _clips.size()


## Ages the one-shots, drops finished ones and redraws. `anchor` is where `follow` effects sit.
func step(delta: float, anchor: Vector2) -> void:
	_anchor = anchor
	for i: int in range(_clips.size() - 1, -1, -1):
		_age[i] += delta
		if _age[i] >= _art.duration(_clips[i]):
			_clips.remove_at(i)
			_pos.remove_at(i)
			_age.remove_at(i)
			_scale.remove_at(i)
			_angle.remove_at(i)
			_follow.remove_at(i)
	redraw()


## Draws the current state; held rings are cleared after each redraw.
func redraw() -> void:
	_batch.begin()
	for h: Dictionary in _held:
		var clip: StringName = h["clip"]
		var size: Vector2 = _art.size_of(clip) * float(h["width"])
		_batch.add(to_local(h["at"] as Vector2), size, _art.frame_at(clip, float(h["ratio"])))
	_held.clear()
	for i: int in _clips.size():
		var uv: Vector4 = _art.frame(_clips[i], _age[i])
		var at: Vector2 = _anchor + _pos[i] if _follow[i] else _pos[i]
		_batch.add(to_local(at), _art.size_of(_clips[i]) * _scale[i], uv, Color.WHITE, _angle[i])
	_batch.end()
