# Frame-time percentiles for the perf overlay and stress capture (roadmap 7.2).
extends GdUnitTestSuite


func test_empty_is_zero() -> void:
	assert_float(FrameStats.new(10).percentile(95.0)).is_equal(0.0)


func test_percentiles_nearest_rank() -> void:
	var f: FrameStats = FrameStats.new(100)
	for i: int in range(1, 101):
		f.add(float(i))
	assert_float(f.percentile(50.0)).is_equal(50.0)
	assert_float(f.percentile(95.0)).is_equal(95.0)
	assert_float(f.percentile(100.0)).is_equal(100.0)


func test_ring_keeps_only_latest() -> void:
	var f: FrameStats = FrameStats.new(3)
	for v: float in [100.0, 1.0, 2.0, 3.0]:
		f.add(v)
	assert_int(f.count()).is_equal(3)
	assert_float(f.percentile(100.0)).is_equal(3.0)
