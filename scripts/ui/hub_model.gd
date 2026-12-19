class_name HubModel
extends RefCounted
## Everything the Hub screen shows or does, without any nodes (testable headless).
## The Hub scene (scripts/ui/hub.gd) only draws this model and forwards button presses.

## CAMP is the camp itself; the others open as their own screens over it (UI kit v2).
enum Tab { CAMP, EQUIPMENT, UPGRADES, STATS, SETTINGS }

## Stats shown in the strip, in display order, with their label keys.
const STAT_ROWS: Array[StringName] = [
	Stats.MAX_HP, Stats.ATK, Stats.DEF, Stats.MOVE_SPEED, Stats.ATTACK_SPEED, Stats.PICKUP_RADIUS
]
## Stats that are multipliers (1.0 = 100%) and read better as percentages.
const PERCENT_STATS: Array[StringName] = [Stats.ATTACK_SPEED, Stats.XP_GAIN, Stats.COIN_GAIN]

var tab: Tab = Tab.CAMP
## Slot whose equip list is open, or -1 when none is open.
var open_slot: int = -1

var _catalog: GameCatalog
var _profile: Dictionary


func _init(catalog: GameCatalog, profile: Dictionary) -> void:
	_catalog = catalog
	_profile = profile


func select_tab(new_tab: Tab) -> void:
	tab = new_tab
	open_slot = -1


func close_screen() -> void:
	select_tab(Tab.CAMP)


func is_screen_open() -> bool:
	return tab != Tab.CAMP


static func tab_key(t: Tab) -> String:
	return "UI_TAB_%s" % Tab.keys()[t]


static func stat_key(stat: StringName) -> String:
	return "STAT_%s" % String(stat).to_upper()


static func slot_key(slot: EquipmentData.Slot) -> String:
	return "SLOT_%s" % EquipmentData.Slot.keys()[slot]


func coins() -> int:
	return int(_profile["wallet"]["coins"])


func best_wave() -> int:
	return int(_profile["records"]["best_wave"])


## Stats exactly as the run will start with them (HubStats is shared with the run).
func stats() -> StatAggregator:
	return HubStats.build(
		_catalog.hero, _catalog.weapon, _profile, _catalog.permanent, _catalog.equipment
	)


static func format_stat(stat: StringName, value: float) -> String:
	if PERCENT_STATS.has(stat):
		return "%d%%" % roundi(value * 100.0)
	return str(roundi(value))


## Item id equipped in `slot`, or &"" when empty.
func equipped_in(slot: EquipmentData.Slot) -> StringName:
	return StringName(str(_profile["equipment"]["equipped"][EquipmentRules.SLOT_KEYS[slot]]))


func open_equip_list(slot: EquipmentData.Slot) -> void:
	open_slot = slot


func close_equip_list() -> void:
	open_slot = -1


## Owned items that fit `slot`, sorted by id so the list never reorders between visits.
func owned_for_slot(slot: EquipmentData.Slot) -> Array[EquipmentData]:
	var items: Array[EquipmentData] = []
	for id: StringName in _catalog.equipment:
		var item: EquipmentData = _catalog.equipment[id]
		if item.slot == slot and EquipmentRules.is_owned(_profile, id):
			items.append(item)
	items.sort_custom(_by_id)
	return items


## Equips and closes the list. The caller saves the profile when this returns true.
func choose_item(item: EquipmentData) -> bool:
	var ok: bool = EquipmentRules.equip(_profile, item)
	if ok:
		open_slot = -1
	return ok


func clear_slot(slot: EquipmentData.Slot) -> void:
	EquipmentRules.unequip(_profile, slot)
	open_slot = -1


static func _by_id(a: EquipmentData, b: EquipmentData) -> bool:
	return String(a.id) < String(b.id)
