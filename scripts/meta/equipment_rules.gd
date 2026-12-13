class_name EquipmentRules
extends RefCounted
## Equipping owned items and turning them into stat modifiers (equipment_spec.md "Equip").
## profile.equipment.equipped maps a slot name ("weapon", "head", "body", "boots") to an item id
## ("" = empty). Items removed from the game in a later version are skipped, never crash.

const SLOT_KEYS: Dictionary[EquipmentData.Slot, String] = {
	EquipmentData.Slot.WEAPON: "weapon",
	EquipmentData.Slot.HEAD: "head",
	EquipmentData.Slot.BODY: "body",
	EquipmentData.Slot.BOOTS: "boots",
}


static func is_owned(profile: Dictionary, item_id: StringName) -> bool:
	return profile["equipment"]["owned"].has(String(item_id))


## Equips an owned item into its slot. Returns false (no change) if not owned or slot hidden.
static func equip(profile: Dictionary, item: EquipmentData) -> bool:
	if not is_owned(profile, item.id) or not SLOT_KEYS.has(item.slot):
		return false
	profile["equipment"]["equipped"][SLOT_KEYS[item.slot]] = String(item.id)
	return true


static func unequip(profile: Dictionary, slot: EquipmentData.Slot) -> void:
	if SLOT_KEYS.has(slot):
		profile["equipment"]["equipped"][SLOT_KEYS[slot]] = ""


## Rebuilds the EQUIPMENT layer of `stats` from what is equipped, at the owned rarity.
static func apply_to_stats(
	profile: Dictionary, catalog: Dictionary[StringName, EquipmentData], stats: StatAggregator
) -> void:
	stats.clear_layer(StatAggregator.Layer.EQUIPMENT)
	var equipped: Dictionary = profile["equipment"]["equipped"]
	for slot_key: String in equipped:
		var id: StringName = StringName(str(equipped[slot_key]))
		if id == &"":
			continue
		if not catalog.has(id) or not is_owned(profile, id):
			push_warning("EquipmentRules: skipping unknown or unowned item %s" % id)
			continue
		var item: EquipmentData = catalog[id]
		var rarity: int = clampi(
			int(profile["equipment"]["owned"][String(id)]), 0, item.primary_values.size() - 1
		)
		var source: StringName = StringName("eq:%s" % id)
		stats.add_modifier(
			StatAggregator.Layer.EQUIPMENT,
			item.primary_stat,
			item.primary_op,
			item.primary_values[rarity],
			source
		)
		if item.secondary_stat != &"":
			stats.add_modifier(
				StatAggregator.Layer.EQUIPMENT,
				item.secondary_stat,
				item.secondary_op,
				item.secondary_value,
				source
			)
