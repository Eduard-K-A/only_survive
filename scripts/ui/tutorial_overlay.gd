class_name TutorialOverlay
extends Control
## Thin view of TutorialModel (roadmap 6.5, UI kit v2 Figma "Tutorial"): the hint on a parchment
## label with an inked arrow, step dots, and a Skip button. Never blocks touches outside the Skip
## button, so the joystick keeps working under it.

const FONT_SIZE: int = 44
const INK: Color = Color("#171719")
const ARROW_COLOR: Color = Color("#E5E1D7")
const ARROW_OUTLINE_PX: float = 6.0
const HINT_SIDE_PX: float = 110.0
const DOT_RADIUS_PX: float = 12.0
const DOT_GAP_PX: float = 44.0
## Step dots sit this far under the hint label.
const DOTS_BELOW_PX: float = 40.0
const DOT_IDLE: Color = Color("#55565B")
const ARROW_WIDTH_PX: float = 8.0
const ARROW_HEAD_PX: float = 34.0
## Hint height as a fraction of the screen, per step (MOVE, COLLECT, PICK).
const HINT_Y: Array[float] = [0.62, 0.62, 0.42]
## Arrow length when it has no target to point at (straight down from the hint).
const ARROW_DOWN_PX: float = 140.0
## Gap between the hint text and the start of the arrow, and before the gem it points at.
const ARROW_GAP_PX: float = 40.0
const SKIP_TOP_PX: float = 320.0
const SKIP_SIDE_PX: float = 32.0
const SKIP_SIZE: Vector2 = Vector2(340.0, 110.0)
const SKIP_FONT_SIZE: int = 36

var model: TutorialModel
var skip_button: Button
## func() -> Vector2: screen position of the gem to point at, or Vector2.INF for none.
var gem_locator: Callable
## func() -> bool: true while the level-up cards are on screen; the PICK hint waits for them.
var cards_open: Callable

var _hint: Label


func setup(tutorial: TutorialModel, locate_gem: Callable, cards_shown: Callable) -> void:
	model = tutorial
	gem_locator = locate_gem
	cards_open = cards_shown
	name = "TutorialOverlay"
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint = Label.new()
	_hint.name = "Hint"
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override(&"font_size", UiText.px(FONT_SIZE))
	_hint.add_theme_color_override(&"font_color", INK)
	var kit: UiKitConfig = UiKit.config()
	_hint.add_theme_stylebox_override(
		&"normal", UiKit.frame(kit.label_parchment, kit.label_margins)
	)
	UiKit.make_title(_hint)
	_hint.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_hint.offset_left = HINT_SIDE_PX
	_hint.offset_right = -HINT_SIDE_PX
	add_child(_hint)
	skip_button = Button.new()
	skip_button.name = "SkipTutorial"
	skip_button.theme = UiKit.theme()
	skip_button.text = tr("UI_TUT_SKIP")
	skip_button.add_theme_font_size_override(&"font_size", UiText.px(SKIP_FONT_SIZE))
	skip_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	var insets: Vector4 = SafeArea.insets(self)
	skip_button.offset_top = insets.y + SKIP_TOP_PX
	skip_button.offset_bottom = skip_button.offset_top + SKIP_SIZE.y
	skip_button.offset_right = -(insets.z + SKIP_SIDE_PX)
	skip_button.offset_left = skip_button.offset_right - SKIP_SIZE.x
	skip_button.pressed.connect(press_skip)
	add_child(skip_button)
	_refresh()


func press_skip() -> void:
	model.skip()
	_refresh()


func _process(_delta: float) -> void:
	_refresh()
	queue_redraw()


func _refresh() -> void:
	visible = model != null and model.is_active()
	if not visible:
		return
	# Between the first gem and the first level-up there is nothing to point at yet.
	var waiting: bool = (
		model.step == TutorialModel.Step.PICK and cards_open.is_valid() and not cards_open.call()
	)
	_hint.visible = not waiting
	_hint.text = tr(model.hint_key()).to_upper()
	var h: float = UiKit.config().label_parchment.get_height()
	_hint.offset_top = size.y * HINT_Y[model.step] - h / 2.0
	_hint.offset_bottom = _hint.offset_top + h


## Start and end of the hint arrow in local pixels.
func arrow() -> PackedVector2Array:
	var from: Vector2 = Vector2(
		size.x / 2.0, _hint.offset_bottom + DOTS_BELOW_PX + DOT_RADIUS_PX + ARROW_GAP_PX
	)
	var to: Vector2 = from + Vector2(0.0, ARROW_DOWN_PX)
	if model.step == TutorialModel.Step.COLLECT and gem_locator.is_valid():
		var gem: Vector2 = gem_locator.call()
		if gem.is_finite():
			var dir: Vector2 = from.direction_to(gem)
			from = Vector2(size.x / 2.0, size.y * HINT_Y[model.step]) + dir * FONT_SIZE * 1.5
			to = gem - dir * ARROW_GAP_PX
	return PackedVector2Array([from, to])


func _draw() -> void:
	if not visible or not _hint.visible:
		return
	_draw_dots()
	var a: PackedVector2Array = arrow()
	if a[0].distance_to(a[1]) < ARROW_HEAD_PX:
		return
	var dir: Vector2 = a[0].direction_to(a[1])
	var side: Vector2 = dir.orthogonal() * ARROW_HEAD_PX * 0.6
	var base: Vector2 = a[1] - dir * ARROW_HEAD_PX
	var head: PackedVector2Array = PackedVector2Array([a[1], base + side, base - side])
	draw_line(a[0], base, INK, ARROW_WIDTH_PX + ARROW_OUTLINE_PX, true)
	draw_polyline(head + PackedVector2Array([a[1]]), INK, ARROW_OUTLINE_PX, true)
	draw_line(a[0], base, ARROW_COLOR, ARROW_WIDTH_PX, true)
	draw_colored_polygon(head, ARROW_COLOR)


## One dot per tutorial step under the hint; the current step is lit.
func _draw_dots() -> void:
	var count: int = TutorialModel.Step.DONE
	var y: float = _hint.offset_bottom + DOTS_BELOW_PX
	var x0: float = size.x / 2.0 - DOT_GAP_PX * (count - 1) / 2.0
	for i: int in count:
		var c: Vector2 = Vector2(x0 + DOT_GAP_PX * i, y)
		draw_circle(c, DOT_RADIUS_PX + 3.0, INK)
		draw_circle(c, DOT_RADIUS_PX, ARROW_COLOR if i == int(model.step) else DOT_IDLE)
