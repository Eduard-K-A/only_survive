# Window focus polling (roadmap 7.5): the notification shade on Android only shows up here.
extends GdUnitTestSuite


func test_reports_each_change_once() -> void:
	var focused: Array[bool] = [true]
	var watch: WindowFocusWatch = WindowFocusWatch.new(func() -> bool: return focused[0])
	var events: Array[String] = []
	watch.focus_lost.connect(func() -> void: events.append("lost"))
	watch.focus_regained.connect(func() -> void: events.append("back"))
	watch.tick(WindowFocusWatch.POLL_S)
	focused[0] = false
	watch.tick(WindowFocusWatch.POLL_S)
	watch.tick(WindowFocusWatch.POLL_S)
	focused[0] = true
	watch.tick(WindowFocusWatch.POLL_S)
	assert_array(events).is_equal(["lost", "back"])


func test_polls_only_every_interval() -> void:
	var calls: Array[int] = [0]
	var watch: WindowFocusWatch = WindowFocusWatch.new(
		func() -> bool:
			calls[0] += 1
			return true
	)
	for i: int in 10:
		watch.tick(WindowFocusWatch.POLL_S / 10.0)
	assert_int(calls[0]).is_less_equal(2)


func test_without_probe_does_nothing() -> void:
	var watch: WindowFocusWatch = WindowFocusWatch.new(Callable())
	var lost: Array[bool] = [false]
	watch.focus_lost.connect(func() -> void: lost[0] = true)
	watch.tick(1.0)
	assert_bool(lost[0]).is_false()
	assert_bool(WindowFocusWatch.android_probe().is_valid()).is_false()
