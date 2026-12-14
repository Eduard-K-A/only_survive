class_name DamageNumberView
extends Node2D
## Draws DamageNumbers in world space (roadmap 7.3): one canvas item for all numbers.

const COLOR: Color = Color(1.0, 1.0, 1.0)
const OUTLINE_COLOR: Color = Color(0.0, 0.0, 0.0, 0.8)
const OUTLINE_PX: int = 6
## Width of the box each number is centred in.
const BOX_PX: float = 160.0

var model: DamageNumbers

var _rise_px: float
var _font_size: int
var _font: Font


func setup(numbers: DamageNumbers, config: FeelConfig) -> void:
	model = numbers
	_rise_px = config.damage_number_rise_px
	_font_size = config.damage_number_font_size
	_font = ThemeDB.fallback_font
	z_index = 10


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if model == null:
		return
	for e: DamageNumbers.Entry in model.entries:
		if not e.live:
			continue
		var t: float = model.progress(e)
		var at: Vector2 = e.at + Vector2(-BOX_PX / 2.0, -_rise_px * t)
		var text: String = str(e.amount)
		var a: float = 1.0 - t * t
		var outline: Color = Color(OUTLINE_COLOR, OUTLINE_COLOR.a * a)
		draw_string_outline(
			_font, at, text, HORIZONTAL_ALIGNMENT_CENTER, BOX_PX, _font_size, OUTLINE_PX, outline
		)
		draw_string(
			_font, at, text, HORIZONTAL_ALIGNMENT_CENTER, BOX_PX, _font_size, Color(COLOR, a)
		)
