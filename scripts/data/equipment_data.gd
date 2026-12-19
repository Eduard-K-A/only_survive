class_name EquipmentData
extends Resource
## One equipment item (equipment_spec.md). Values are indexed by rarity: [common, rare, epic].

enum Slot { WEAPON, HEAD, BODY, HANDS, BOOTS, ACCESSORY }

const EXPOSED_SLOTS: Array[Slot] = [Slot.WEAPON, Slot.HEAD, Slot.BODY, Slot.BOOTS]
const RARITY_COUNT: int = 3

@export var id: StringName = &""
@export var name_key: String = ""
@export var slot: Slot = Slot.WEAPON
@export var primary_stat: StringName = &""
@export var primary_op: Stats.Op = Stats.Op.PCT
@export var primary_values: PackedFloat32Array = [0.0, 0.0, 0.0]
@export var secondary_stat: StringName = &""
@export var secondary_op: Stats.Op = Stats.Op.PCT
@export var secondary_value: float = 0.0
@export var icon: Texture2D


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if id == &"" or name_key == "":
		errors.append("id and name_key are required")
	if not EXPOSED_SLOTS.has(slot):
		errors.append("slot is not exposed in MVP")
	if not Stats.is_valid(primary_stat):
		errors.append("unknown primary_stat %s" % primary_stat)
	if primary_values.size() != RARITY_COUNT:
		errors.append("primary_values needs one value per rarity")
	for i: int in range(1, primary_values.size()):
		if primary_values[i] < primary_values[i - 1]:
			errors.append("primary_values must not decrease with rarity")
	if secondary_stat != &"" and not Stats.is_valid(secondary_stat):
		errors.append("unknown secondary_stat %s" % secondary_stat)
	return errors
