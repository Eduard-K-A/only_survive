class_name FrameStats
extends RefCounted
## Rolling frame times in ms with percentiles (roadmap 7.2 "Measure first"). Fixed-size ring,
## no allocation per sample.

var _samples: PackedFloat32Array
var _count: int = 0
var _next: int = 0


func _init(capacity: int) -> void:
	_samples.resize(maxi(capacity, 1))


func add(ms: float) -> void:
	_samples[_next] = ms
	_next = (_next + 1) % _samples.size()
	_count = mini(_count + 1, _samples.size())


func count() -> int:
	return _count


func clear() -> void:
	_count = 0
	_next = 0


## Nearest-rank percentile (0..100) of the samples held; 0 when empty.
func percentile(p: float) -> float:
	if _count == 0:
		return 0.0
	var sorted: PackedFloat32Array = _samples.slice(0, _count)
	sorted.sort()
	var rank: int = clampi(ceili(clampf(p, 0.0, 100.0) / 100.0 * _count) - 1, 0, _count - 1)
	return sorted[rank]
