class_name BiomeSchedule
extends RefCounted
## Which biome and layout variant each wave uses (GDD §21.7, D-021).
##
##   waves 1-3 -> biome 0 variants A,B,C;  waves 4-6 -> biome 1 A,B,C;  waves 7-9 -> biome 2 ...
##   after the last biome, rotation starts again at biome 0 (wave 10 = Jungle A).
## Pure function of the wave number, so it is deterministic by construction. `variant_seed`
## gives each wave a reproducible seed for decorative prop placement.

var _biomes: Array[BiomeData]
var _waves_per_biome: int


func _init(biomes: Array[BiomeData], waves_per_biome: int) -> void:
	assert(not biomes.is_empty(), "BiomeSchedule needs at least one biome")
	_biomes = biomes
	_waves_per_biome = maxi(1, waves_per_biome)


func biome_for_wave(wave: int) -> BiomeData:
	var index: int = floori(float(wave - 1) / _waves_per_biome) % _biomes.size()
	return _biomes[index]


## 0-based layout variant (0 = A). Cycles every wave inside a biome.
func variant_for_wave(wave: int) -> int:
	var biome: BiomeData = biome_for_wave(wave)
	return ((wave - 1) % _waves_per_biome) % biome.variant_count


## True for the first wave of a new biome (not wave 1: the run starts in its first biome).
func is_biome_change(wave: int) -> bool:
	return wave > 1 and (wave - 1) % _waves_per_biome == 0


## Reproducible per-wave seed for decoration, derived from the run seed.
static func variant_seed(run_seed: int, wave: int) -> int:
	return hash([run_seed, wave])
