# Every name/description key used by data resources has an English translation.
extends GdUnitTestSuite

const DATA_ROOT: String = "res://resources"
const KEY_PROPERTIES: PackedStringArray = ["name_key", "desc_key"]


func _collect(dir_path: String, out: Array[Resource]) -> void:
	var dir: DirAccess = DirAccess.open(dir_path)
	for sub: String in dir.get_directories():
		_collect(dir_path.path_join(sub), out)
	for file: String in dir.get_files():
		if file.ends_with(".tres"):
			out.append(load(dir_path.path_join(file)))


func test_title_is_translated() -> void:
	TranslationServer.set_locale("en")
	assert_str(TranslationServer.translate(&"UI_TITLE")).is_equal("ONLY SURVIVE")


func test_every_data_key_has_english_text() -> void:
	TranslationServer.set_locale("en")
	var resources: Array[Resource] = []
	_collect(DATA_ROOT, resources)
	for res: Resource in resources:
		for prop: String in KEY_PROPERTIES:
			if not prop in res:
				continue
			var key: String = res.get(prop)
			if key == "":
				continue
			var text: String = TranslationServer.translate(StringName(key))
			(
				assert_str(text)
				. override_failure_message("missing translation for %s" % key)
				. is_not_equal(key)
			)
