class_name ProfileStore
extends RefCounted
## Reads and writes the player profile safely (D-040, architecture.md "Save schema v1").
##
## Save is atomic:  write <path>.tmp -> close -> current file becomes <path>.bak -> tmp becomes
## <path>. A crash at any step leaves either the old file, the .bak, or the new file intact.
##
## Load order: <path> -> <path>.bak -> defaults. A file is rejected (and the next source tried)
## if it is not valid JSON, has an unknown/newer schema_version, or fails validation
## (e.g. negative currency). Missing keys are filled from defaults, so older v1 files keep working.
##
## Migrations: `migrations[v]` converts a profile from schema v to v+1. Each one must ship with a
## fixture test in tests/fixtures/ (BP-39).

enum Source { FILE, BACKUP, DEFAULTS }

const SCHEMA_VERSION: int = 1
const TMP_SUFFIX: String = ".tmp"
const BAK_SUFFIX: String = ".bak"

## Where the last load_profile() got its data. Useful for a "save restored" notice and tests.
var last_source: Source = Source.DEFAULTS

var _path: String
var _schema_version: int
var _migrations: Dictionary[int, Callable]


func _init(
	path: String, schema_version: int = SCHEMA_VERSION, migrations: Dictionary[int, Callable] = {}
) -> void:
	_path = path
	_schema_version = schema_version
	_migrations = migrations


static func default_profile() -> Dictionary:
	return {
		"schema_version": SCHEMA_VERSION,
		"wallet": {"coins": 0, "diamonds": 0},
		"permanent_upgrades": {},
		"equipment":
		{
			"owned": {},
			"equipped": {"weapon": "", "head": "", "body": "", "boots": ""},
		},
		"records":
		{"best_wave": 0, "best_time_s": 0, "best_score": 0, "total_runs": 0, "total_kills": 0},
		"settings":
		{
			"master": 1.0,
			"music": 0.8,
			"sfx": 1.0,
			"vibration": true,
			"damage_numbers": true,
			"screen_shake": true,
			"joystick_side": "center",
			"joystick_size": 1.0,
			"reduced_motion": false,
			"text_scale": 1.0,
		},
		"tutorial_done": false,
		"last_settled_run_id": "",
		"pending_run": null,
	}


func load_profile() -> Dictionary:
	for candidate: Array in [[_path, Source.FILE], [_path + BAK_SUFFIX, Source.BACKUP]]:
		var data: Variant = _read(candidate[0])
		if data != null:
			last_source = candidate[1]
			if last_source == Source.BACKUP:
				push_warning("ProfileStore: main save unreadable, restored from backup")
			return data
	last_source = Source.DEFAULTS
	return default_profile()


func save_profile(data: Dictionary) -> Error:
	var tmp_path: String = _path + TMP_SUFFIX
	var file: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(data, "\t"))
	file.close()  # close() flushes to disk before we swap files
	if FileAccess.file_exists(_path):
		var bak_path: String = _path + BAK_SUFFIX
		if FileAccess.file_exists(bak_path):
			DirAccess.remove_absolute(bak_path)
		var err_bak: Error = DirAccess.rename_absolute(_path, bak_path)
		if err_bak != OK:
			return err_bak
	return DirAccess.rename_absolute(tmp_path, _path)


## Returns a valid, migrated, default-filled profile, or null if the file can't be trusted.
func _read(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	# JSON.new().parse() reports errors without printing them: a corrupt save is an expected case.
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		return null
	var data: Dictionary = json.data
	var version: int = int(data.get("schema_version", 0))
	if version < 1 or version > _schema_version:
		return null
	while version < _schema_version:
		if not _migrations.has(version):
			return null
		data = _migrations[version].call(data)
		version += 1
		data["schema_version"] = version
	return _sanitize(data)


## Fills missing keys from defaults and converts JSON numbers back to ints.
## Returns null for data that must not be trusted (negative or non-numeric currency).
func _sanitize(data: Dictionary) -> Variant:
	var result: Dictionary = default_profile()
	result["schema_version"] = _schema_version
	for key: String in result:
		if (
			data.has(key)
			and data[key] != null
			and result[key] is Dictionary
			and data[key] is Dictionary
		):
			var merged: Dictionary = result[key]
			merged.merge(data[key], true)
		elif data.has(key):
			result[key] = data[key]
	# Saves from before the tutorial (6.5): players who already ran don't need it.
	if not data.has("tutorial_done"):
		result["tutorial_done"] = int(result["records"].get("total_runs", 0)) > 0
	for currency: String in ["coins", "diamonds"]:
		var value: Variant = result["wallet"].get(currency)
		if not (value is float or value is int) or value < 0:
			return null
		result["wallet"][currency] = int(value)
	for group: String in ["records"]:
		for stat: String in result[group]:
			result[group][stat] = int(result[group][stat])
	for id: String in result["permanent_upgrades"]:
		result["permanent_upgrades"][id] = int(result["permanent_upgrades"][id])
	for id: String in result["equipment"]["owned"]:
		result["equipment"]["owned"][id] = int(result["equipment"]["owned"][id])
	return result
