class_name SafeArea
extends RefCounted
## Screen insets for notches, punch holes, rounded corners and the gesture bar (roadmap 6.4).
## The display reports the safe area in window pixels; the UI works in viewport pixels
## (1080 wide, canvas_items stretch), so the rect is scaled before it is used.


## Insets in viewport px: x = left, y = top, z = right, w = bottom.
static func insets_for(viewport: Rect2, window: Vector2, safe: Rect2i) -> Vector4:
	if window.x <= 0.0 or window.y <= 0.0 or safe.size.x <= 0 or safe.size.y <= 0:
		return Vector4.ZERO
	var ratio: Vector2 = viewport.size / window
	var rect: Rect2 = Rect2(Vector2(safe.position) * ratio, Vector2(safe.size) * ratio)
	rect = rect.intersection(Rect2(Vector2.ZERO, viewport.size))
	return Vector4(
		maxf(rect.position.x, 0.0),
		maxf(rect.position.y, 0.0),
		maxf(viewport.size.x - rect.end.x, 0.0),
		maxf(viewport.size.y - rect.end.y, 0.0)
	)


## Insets for the running device; zero off mobile (desktop and tests). Works before `_item`
## enters the tree (views lay out in setup()), so it reads the root viewport.
static func insets(_item: CanvasItem) -> Vector4:
	if not OS.has_feature("mobile"):
		return Vector4.ZERO
	return insets_for(
		_root_rect(),
		Vector2(DisplayServer.window_get_size()),
		DisplayServer.get_display_safe_area()
	)


## The safe rect in viewport px.
static func rect(item: CanvasItem) -> Rect2:
	var v: Rect2 = _root_rect() if OS.has_feature("mobile") else item.get_viewport_rect()
	var i: Vector4 = insets(item)
	return Rect2(v.position + Vector2(i.x, i.y), v.size - Vector2(i.x + i.z, i.y + i.w))


## Adds the insets on top of a MarginContainer's base margin on every side.
static func apply_margins(margin: MarginContainer, base: int) -> void:
	var i: Vector4 = insets(margin)
	margin.add_theme_constant_override("margin_left", base + ceili(i.x))
	margin.add_theme_constant_override("margin_top", base + ceili(i.y))
	margin.add_theme_constant_override("margin_right", base + ceili(i.z))
	margin.add_theme_constant_override("margin_bottom", base + ceili(i.w))


static func _root_rect() -> Rect2:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	return tree.root.get_visible_rect() if tree != null else Rect2()
