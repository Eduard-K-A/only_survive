class_name UiText
extends RefCounted
## Player text size (roadmap 7.4): every UI font size goes through px(), so the Settings text
## size step (100/115/130%) applies to all screens built after it changes.

static var scale: float = 1.0


static func px(base: int) -> int:
	return roundi(base * scale)
