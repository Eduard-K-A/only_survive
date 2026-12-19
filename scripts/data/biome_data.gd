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
@export_group("Border")
## Arena border (art plan 8a). Strips tile along each edge, alternating with the "_b" version;
## the right side and right corners are the left ones mirrored. Empty = old edge line.
@export var border_top: Texture2D
@export var border_top_b: Texture2D
@export var border_side: Texture2D
@export var border_side_b: Texture2D
@export var border_bottom: Texture2D
@export var border_corner_top: Texture2D
@export var border_corner_bottom: Texture2D
## Neighbouring strips overlap by this much; each strip's leading end fades in.
@export var border_overlap_px: float = 48.0
@export_group("")
@export_range(0.0, 1.0) var occluded_prop_alpha: float = 0.3


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if id == &"":
		errors.append("id is empty")
	if variant_count < 1:
		errors.append("variant_count must be >= 1")
	if has_border():
		for t: Texture2D in [border_top_b, border_side, border_side_b, border_bottom]:
			if t == null:
				errors.append("border needs all strips once border_top is set")
				break
		if border_overlap_px < 0.0:
			errors.append("border_overlap_px must be >= 0")
	return errors


func has_border() -> bool:
	return border_top != null
