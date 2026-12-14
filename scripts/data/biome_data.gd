class_name BiomeData
extends Resource
## One biome theme. Each wave in a biome uses the next of `variant_count` layouts (A/B/C).

@export var id: StringName = &""
@export var name_key: String = ""
@export var variant_count: int = 3
@export var ground_tint: Color = Color.WHITE
## Graybox prop colour until biome art exists (P5).
@export var prop_color: Color = Color.GRAY


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if id == &"":
		errors.append("id is empty")
	if variant_count < 1:
		errors.append("variant_count must be >= 1")
	return errors
