class_name BiomeData
extends Resource
## One biome theme. Each wave in a biome uses the next of `variant_count` layouts (A/B/C).

@export var id: StringName = &""
@export var name_key: String = ""
@export var variant_count: int = 3
@export var ground_tint: Color = Color.WHITE
## Graybox prop colour until biome art exists (P5).
@export var prop_color: Color = Color.GRAY
@export var ground_texture: Texture2D
@export var ground_scatter: Texture2D
## Optional second flat decal (the Desert's sand ridges), drawn under the props.
@export var ground_decal: Texture2D
## Layout variants (0 = A) that draw `ground_decal`.
@export var decal_variants: PackedInt32Array = PackedInt32Array()
@export var variant_a_props: Array[Texture2D] = []
@export var variant_b_props: Array[Texture2D] = []
@export var variant_c_props: Array[Texture2D] = []
@export_range(0.0, 1.0) var occluded_prop_alpha: float = 0.3


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if id == &"":
		errors.append("id is empty")
	if variant_count < 1:
		errors.append("variant_count must be >= 1")
	return errors
