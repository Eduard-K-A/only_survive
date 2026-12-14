extends Node
## Owns the in-memory player profile and persists it through ProfileStore (D-040).
## GameFlow calls load_from_disk() at boot (P4 task 4.9). Every change that must survive a crash
## (settlement, purchase, equip, settings) is followed by save().

const SCHEMA_VERSION: int = ProfileStore.SCHEMA_VERSION
const SAVE_PATH: String = "user://profile.json"

## The current profile (architecture.md "Save schema v1"). Defaults until load_from_disk().
var data: Dictionary = ProfileStore.default_profile()

var _store: ProfileStore = ProfileStore.new(SAVE_PATH)


func load_from_disk() -> ProfileStore.Source:
	data = _store.load_profile()
	return _store.last_source


func save() -> Error:
	var err: Error = _store.save_profile(data)
	if err != OK:
		push_error("Profile: save failed with error %d" % err)
	return err


## Replaces the profile with a fresh one and saves; the old file stays as the .bak once.
func reset() -> Error:
	data = ProfileStore.default_profile()
	return save()
