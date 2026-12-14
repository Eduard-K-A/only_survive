class_name WaveBannerModel
extends RefCounted
## Text and timing of the wave banner (roadmap 3.7). Node-free so it is unit-tested; the view
## only reads `text` and `alpha()`.

var text: String = ""
var left_s: float = 0.0

var _show_s: float
var _fade_s: float


func _init(show_s: float, fade_s: float) -> void:
	_show_s = show_s
	_fade_s = clampf(fade_s, 0.0, show_s)


func on_wave_started(wave: int) -> void:
	_show(tr("UI_WAVE_START") % wave)


func on_wave_cleared(wave: int, coins: int) -> void:
	_show(tr("UI_WAVE_COMPLETE") % [wave, coins])


func tick(delta: float) -> void:
	left_s = maxf(0.0, left_s - delta)


func is_visible() -> bool:
	return left_s > 0.0


## 1 while showing, then linear to 0 over the last `fade_s`.
func alpha() -> float:
	if left_s <= 0.0:
		return 0.0
	if _fade_s <= 0.0 or left_s >= _fade_s:
		return 1.0
	return left_s / _fade_s


func _show(new_text: String) -> void:
	text = new_text
	left_s = _show_s
