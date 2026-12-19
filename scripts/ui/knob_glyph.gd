class_name KnobGlyph
extends RefCounted
## Inked symbol painted on a round knob button (UI kit v2): a gear for Settings, a cross for
## Close. Vector, so it stays sharp at any size. Connect `paint` to the button's `draw` signal.

enum Kind { GEAR, CROSS }

const TEETH: int = 8
const LINE_FRACTION: float = 0.12
## The cross is drawn smaller than the gear so both read the same size.
const CROSS_FRACTION: float = 0.7
const INK: Color = Color("#171719")
const BONE: Color = Color("#E5E1D7")


static func paint(item: Control, kind: Kind) -> void:
	var c: Vector2 = item.size / 2.0
	var r: float = minf(item.size.x, item.size.y) * 0.22
	var w: float = r * LINE_FRACTION * 4.0
	if kind == Kind.CROSS:
		r *= CROSS_FRACTION
		for sign: float in [1.0, -1.0]:
			var a: Vector2 = c + Vector2(-r, -r * sign)
			var b: Vector2 = c + Vector2(r, r * sign)
			item.draw_line(a, b, INK, w * 1.8, true)
			item.draw_line(a, b, BONE, w, true)
		return
	for i: int in TEETH:
		var dir: Vector2 = Vector2.RIGHT.rotated(TAU * i / TEETH)
		item.draw_line(c + dir * r * 0.8, c + dir * r * 1.35, BONE, w * 1.3, true)
	item.draw_arc(c, r, 0.0, TAU, 32, BONE, w * 1.2, true)
	item.draw_circle(c, r * 0.35, INK)
