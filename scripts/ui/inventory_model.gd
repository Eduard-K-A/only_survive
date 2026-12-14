class_name InventoryModel
extends RefCounted
## Owned equipment for the Hub (roadmap 4.8, equipment_spec.md): items of a slot sorted by
## rarity then name, each with its bonuses at the owned rarity and the change against what is
## equipped. Node-free; reads the live profile on every call.


class Entry:
	var item: EquipmentData
	var rarity: int = 0
	var equipped: bool = false
	## "+10% Attack" at the owned rarity.
	var primary_text: String = ""
	var secondary_text: String = ""
	## Primary bonus minus the equipped item's (same stat per slot); 0 when this is equipped.
	var delta: float = 0.0


static func entries(
	profile: Dictionary, catalog: Dictionary[StringName, EquipmentData], slot: EquipmentData.Slot
) -> Array[Entry]:
	var owned: Dictionary = profile["equipment"]["owned"]
	var equipped_id: String = str(profile["equipment"]["equipped"][EquipmentRules.SLOT_KEYS[slot]])
	var equipped_value: float = 0.0
	if equipped_id != "" and catalog.has(StringName(equipped_id)) and owned.has(equipped_id):
		var eq: EquipmentData = catalog[StringName(equipped_id)]
		equipped_value = eq.primary_values[int(owned[equipped_id])]
	var out: Array[Entry] = []
	for id: StringName in catalog:
		var item: EquipmentData = catalog[id]
		# Ids the profile owns but the catalogue no longer has are skipped (spec: no crash).
		if item.slot != slot or not owned.has(String(id)):
			continue
		var e: Entry = Entry.new()
		e.item = item
		e.rarity = clampi(int(owned[String(id)]), 0, EquipmentData.RARITY_COUNT - 1)
		e.equipped = String(id) == equipped_id
		var value: float = item.primary_values[e.rarity]
		e.primary_text = bonus_text(item.primary_stat, item.primary_op, value)
		e.secondary_text = bonus_text(item.secondary_stat, item.secondary_op, item.secondary_value)
		e.delta = 0.0 if e.equipped else value - equipped_value
		out.append(e)
	out.sort_custom(_by_rarity_then_name)
	return out


## "+5% Attack" for percentages, "+10 HP" for flat values.
static func bonus_text(stat: StringName, op: Stats.Op, value: float) -> String:
	if stat == &"":
		return ""
	return "%s %s" % [amount_text(op, value), TranslationServer.translate(HubModel.stat_key(stat))]


static func amount_text(op: Stats.Op, value: float) -> String:
	if op == Stats.Op.PCT:
		return "%+d%%" % roundi(value * 100.0)
	if is_equal_approx(value, roundf(value)):
		return "%+d" % roundi(value)
	return "%+.1f" % value


static func _by_rarity_then_name(a: Entry, b: Entry) -> bool:
	if a.rarity != b.rarity:
		return a.rarity > b.rarity
	return String(a.item.id) < String(b.item.id)
