class_name GameCatalog
extends RefCounted
## Loads the game's data resources once, so screens and the run read the same objects.
## Folders are listed with ResourceLoader.list_directory, which also works in exported builds
## (where .tres files are remapped and DirAccess would see the wrong names).

const HERO_PATH: String = "res://resources/heroes/hero_default.tres"
const WEAPON_PATH: String = "res://resources/weapons/weapon_default.tres"
const UPGRADES_DIR: String = "res://resources/upgrades/"
const EQUIPMENT_DIR: String = "res://resources/equipment/"
const ENEMIES_DIR: String = "res://resources/enemies/"
const PERMANENT_PREFIX: String = "perm_"
const RUN_UPGRADE_PREFIX: String = "upg_"

var hero: HeroData
var weapon: WeaponData
var permanent: Array[PermanentUpgradeData] = []
## Level-up cards, sorted by file name so offers are stable for a seed.
var upgrades: Array[UpgradeData] = []
var equipment: Dictionary[StringName, EquipmentData] = {}
var enemies: Dictionary[StringName, EnemyData] = {}


static func load_default() -> GameCatalog:
	var catalog: GameCatalog = GameCatalog.new()
	catalog.hero = load(HERO_PATH) as HeroData
	catalog.weapon = load(WEAPON_PATH) as WeaponData
	for file: String in _resource_files(UPGRADES_DIR):
		if file.begins_with(PERMANENT_PREFIX):
			catalog.permanent.append(load(UPGRADES_DIR + file) as PermanentUpgradeData)
		elif file.begins_with(RUN_UPGRADE_PREFIX):
			catalog.upgrades.append(load(UPGRADES_DIR + file) as UpgradeData)
	for file: String in _resource_files(EQUIPMENT_DIR):
		var item: EquipmentData = load(EQUIPMENT_DIR + file) as EquipmentData
		catalog.equipment[item.id] = item
	for file: String in _resource_files(ENEMIES_DIR):
		var enemy: EnemyData = load(ENEMIES_DIR + file) as EnemyData
		catalog.enemies[enemy.id] = enemy
	return catalog


## Sorted .tres names in `dir`, so load order (and UI order) is stable across platforms.
static func _resource_files(dir: String) -> PackedStringArray:
	var files: PackedStringArray = []
	for file: String in ResourceLoader.list_directory(dir):
		if file.ends_with(".tres"):
			files.append(file)
	files.sort()
	return files
