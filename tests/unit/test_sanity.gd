# Proves the test pipeline runs. Replace with real tests as systems land.
extends GdUnitTestSuite


func test_project_targets_portrait_reference_resolution() -> void:
	var width: int = ProjectSettings.get_setting("display/window/size/viewport_width")
	var height: int = ProjectSettings.get_setting("display/window/size/viewport_height")
	assert_int(width).is_equal(1080)
	assert_int(height).is_equal(1920)


func test_project_uses_mobile_renderer() -> void:
	var method: String = ProjectSettings.get_setting("rendering/renderer/rendering_method")
	assert_str(method).is_equal("mobile")
