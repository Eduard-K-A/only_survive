class_name VfxArt
extends Resource
## Combat effects (A-030) packed in one atlas, written by tools/art/export_vfx.py.
## Ground warning rings (elite_warn, boss_warn) have unit sizes and are scaled by the caller.

@export var atlas: Texture2D
## Clip name -> frame UV rects (x, y, w, h in 0..1 of the atlas), in play order.
@export var clips: Dictionary = {}
## Clip name -> drawn size in world px at scale 1.
@export var sizes: Dictionary = {}
@export var fps: float = 15.0
## Clips that run slower than `fps` (balance_data.md "Combat effects").
@export var slow_clips: Dictionary = {&"level_up": 12.0, &"biome_wipe": 12.0, &"heal": 12.0}
@export var max_live: int = 160


func clip_fps(clip: StringName) -> float:
	return float(slow_clips.get(clip, fps))


func frame_count(clip: StringName) -> int:
	var frames: PackedVector4Array = clips.get(clip, PackedVector4Array())
	return frames.size()


## Seconds a one-shot clip lasts.
func duration(clip: StringName) -> float:
	return frame_count(clip) / clip_fps(clip)


## UV rect at `t` s; looped clips wrap, others return ZERO once over.
func frame(clip: StringName, t: float, looped: bool = false) -> Vector4:
	var frames: PackedVector4Array = clips.get(clip, PackedVector4Array())
	if frames.is_empty():
		return Vector4.ZERO
	var i: int = int(t * clip_fps(clip))
	if looped:
		i = posmod(i, frames.size())
	elif i >= frames.size():
		return Vector4.ZERO
	return frames[i]


## UV rect for progress `ratio` (0..1) through the clip, holding the last frame.
func frame_at(clip: StringName, ratio: float) -> Vector4:
	var frames: PackedVector4Array = clips.get(clip, PackedVector4Array())
	if frames.is_empty():
		return Vector4.ZERO
	return frames[clampi(int(ratio * frames.size()), 0, frames.size() - 1)]


func size_of(clip: StringName) -> Vector2:
	return sizes.get(clip, Vector2.ZERO)


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if atlas == null or clips.is_empty() or sizes.size() != clips.size():
		errors.append("vfx art needs an atlas and a size per clip")
	if fps <= 0.0 or max_live < 1:
		errors.append("vfx fps and max_live must be > 0")
	return errors
