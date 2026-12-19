class_name PickupArt
extends Resource
## Pickup sprites (A-027/A-028) packed in one atlas, written by tools/art/export_pickups.py.
## Clip names are "<pickup>_<idle|land|magnet>"; pickups are xp_s, xp_m, xp_l, coin, diamond,
## heal, item_common, item_rare, item_epic, chest.

@export var atlas: Texture2D
## Clip name -> frame UV rects (x, y, w, h in 0..1 of the atlas), in play order.
@export var clips: Dictionary = {}
## Pickup -> side of its square quad in world px.
@export var quad_px: Dictionary = {}
@export var idle_fps: float = 8.0
@export var land_fps: float = 12.0
@export var magnet_fps: float = 12.0
## XP gem art by amount (balance_data.md "XP sprite size by amount").
@export var xp_medium_from: int = 2
@export var xp_large_from: int = 10


## UV rect of `pickup`'s `clip` at time `t` s; loops when `looped`, else holds the last frame.
func frame(pickup: StringName, clip: StringName, t: float, fps: float, looped: bool) -> Vector4:
	var frames: PackedVector4Array = clips.get(
		StringName(str(pickup) + "_" + str(clip)), PackedVector4Array()
	)
	if frames.is_empty():
		return Vector4.ZERO
	var i: int = int(t * fps)
	i = posmod(i, frames.size()) if looped else mini(i, frames.size() - 1)
	return frames[i]


func clip_seconds(pickup: StringName, clip: StringName, fps: float) -> float:
	var frames: PackedVector4Array = clips.get(
		StringName(str(pickup) + "_" + str(clip)), PackedVector4Array()
	)
	return frames.size() / fps


func xp_art(amount: int) -> StringName:
	if amount >= xp_large_from:
		return &"xp_l"
	if amount >= xp_medium_from:
		return &"xp_m"
	return &"xp_s"


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if atlas == null or clips.is_empty() or quad_px.is_empty():
		errors.append("pickup art needs an atlas, clips and quad sizes")
	if idle_fps <= 0.0 or land_fps <= 0.0 or magnet_fps <= 0.0:
		errors.append("pickup fps must be > 0")
	if xp_medium_from < 2 or xp_large_from <= xp_medium_from:
		errors.append("xp art thresholds must rise")
	return errors
