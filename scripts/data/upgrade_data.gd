class_name UpgradeData
extends Resource
## One in-run upgrade card (balance_data.md "In-run upgrades").

enum Rarity { COMMON, RARE, EPIC }

@export var id: StringName = &""
@export var name_key: String = ""
@export var desc_key: String = ""
@export var stat: StringName = &""
@export var op: Stats.Op = Stats.Op.PCT
@export var value: float = 0.0
@export var max_stacks: int = 5
## Applied once when picked (Vitality, fallback card).
@export var heal_on_pick: float = 0.0
## Card icon (A-032), shown on level-up cards and in the camp.
@export var icon: Texture2D
@export var rarity: Rarity = Rarity.COMMON
## Fallback cards are offered only when fewer than 3 normal cards are eligible.
@export var is_fallback: bool = false


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if id == &"" or name_key == "":
		errors.append("id and name_key are required")
	if stat != &"" and not Stats.is_valid(stat):
		errors.append("unknown stat %s" % stat)
	if stat == &"" and heal_on_pick <= 0.0:
		errors.append("upgrade must change a stat or heal")
	if not is_fallback and max_stacks < 1:
		errors.append("max_stacks must be >= 1 (0 = unlimited only for fallback)")
	return errors
