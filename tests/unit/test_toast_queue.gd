# Toast queue (roadmap 4.3): one at a time, no duplicate keys, limit keeps rare drops.
extends GdUnitTestSuite


func test_shows_one_after_another() -> void:
	var q: ToastQueue = ToastQueue.new(3, 0.3)
	q.push("a", "A", 2.0)
	q.push("b", "B", 2.0)
	assert_str(q.current().text).is_equal("A")
	q.tick(2.0)
	assert_str(q.current().text).is_equal("B")
	q.tick(2.0)
	assert_object(q.current()).is_null()


func test_same_key_only_once() -> void:
	var q: ToastQueue = ToastQueue.new(3, 0.3)
	assert_bool(q.push("wave:1", "x", 2.0)).is_true()
	q.tick(5.0)
	assert_bool(q.push("wave:1", "x", 2.0)).is_false()
	assert_int(q.size()).is_equal(0)


func test_limit_drops_normal_but_keeps_rare() -> void:
	var q: ToastQueue = ToastQueue.new(3, 0.3)
	q.push("1", "one", 2.0)
	q.push("r", "rare", 3.0, true)
	q.push("2", "two", 2.0)
	q.push("3", "three", 2.0)
	assert_int(q.size()).is_equal(3)
	var texts: Array[String] = []
	while q.current() != null:
		texts.append(q.current().text)
		q.tick(5.0)
	assert_array(texts).is_equal(["one", "rare", "three"])


func test_fades_at_the_end() -> void:
	var q: ToastQueue = ToastQueue.new(3, 0.4)
	q.push("a", "A", 2.0)
	assert_float(q.alpha()).is_equal(1.0)
	q.tick(1.8)
	assert_float(q.alpha()).is_equal_approx(0.5, 0.001)


func test_clear_forgets_keys() -> void:
	var q: ToastQueue = ToastQueue.new(3, 0.3)
	q.push("a", "A", 2.0)
	q.clear()
	assert_bool(q.push("a", "A", 2.0)).is_true()
