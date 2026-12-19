class_name PermanentUpgradeData
extends Resource
## One permanent shop upgrade (balance_data.md "Permanent upgrades").
## cost(level) = round_to_5(cost_base * (1 + level) ^ cost_exponent), level = current level.

@export var id: StringName = &""
@export var name_key: String = ""
@export var stat: StringName = &""
@export var op: Stats.Op = Stats.Op.PCT
@export var value_per_level: float = 0.0
## Card icon (A-032), shown on level-up cards and in the camp.
@export var icon: Texture2D
@export var max_level: int = 20
@export var cost_base: int = 20
@export var cost_exponent: float = 1.6
@export var cost_rounding: int = 5


func cost(current_level: int) -> int:
	var raw: float = cost_base * pow(1.0 + current_level, cost_exponent)
	return int(round(raw / cost_rounding)) * cost_rounding


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if id == &"" or name_key == "":
		errors.append("id and name_key are required")
	if not Stats.is_valid(stat):
		errors.append("unknown stat %s" % stat)
	if value_per_level <= 0.0 or max_level < 1:
		errors.append("value_per_level must be > 0 and max_level >= 1")
	if cost_base <= 0 or cost_exponent <= 0.0 or cost_rounding < 1:
		errors.append("cost parameters must be positive")
	return errors
