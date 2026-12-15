class_name WaveTable
extends Resource
## Wave pacing rules (balance_data.md "Waves"). All getters are pure functions of the wave number.

@export var spawn_interval_start_s: float = 1.0
@export var spawn_interval_decay: float = 0.92
@export var spawn_interval_min_s: float = 0.25
## batch_by_wave[i] is the batch size from wave batch_from_wave[i] on.
@export var batch_from_wave: PackedInt32Array = [1, 4, 7]
@export var batch_size: PackedInt32Array = [1, 2, 3]
@export var live_cap_start: int = 40
@export var live_cap_step: int = 10
@export var live_cap_max: int = 150
@export var min_spawn_distance_px: float = 600.0
## Extra distance beyond the screen corner so enemies never pop in on screen.
@export var offscreen_margin_px: float = 64.0
@export var hp_scale_per_wave: float = 0.12
@export var damage_scale_per_wave: float = 0.08
@export var elite_from_wave: int = 4
@export var elite_chance_start: float = 0.02
@export var elite_chance_step: float = 0.01
@export var elite_chance_max: float = 0.10
@export var mix_bands: Array[WaveMixBand] = []


func spawn_interval(wave: int) -> float:
	var value: float = spawn_interval_start_s * pow(spawn_interval_decay, wave - 1)
	return maxf(value, spawn_interval_min_s)


func batch(wave: int) -> int:
	var result: int = 1
	for i: int in batch_from_wave.size():
		if wave >= batch_from_wave[i]:
			result = batch_size[i]
	return result


func live_cap(wave: int) -> int:
	return mini(live_cap_start + live_cap_step * (wave - 1), live_cap_max)


func hp_multiplier(wave: int) -> float:
	return 1.0 + hp_scale_per_wave * (wave - 1)


func damage_multiplier(wave: int) -> float:
	return 1.0 + damage_scale_per_wave * (wave - 1)


func elite_chance(wave: int) -> float:
	if wave < elite_from_wave:
		return 0.0
	var value: float = elite_chance_start + elite_chance_step * (wave - elite_from_wave)
	return minf(value, elite_chance_max)


func mix(wave: int) -> Dictionary[StringName, float]:
	var chosen: WaveMixBand = null
	for band: WaveMixBand in mix_bands:
		if wave >= band.from_wave and (chosen == null or band.from_wave > chosen.from_wave):
			chosen = band
	if chosen == null:
		var empty: Dictionary[StringName, float] = {}
		return empty
	return chosen.weights


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if spawn_interval_min_s <= 0.0 or spawn_interval_start_s < spawn_interval_min_s:
		errors.append("spawn interval start must be >= min > 0")
	if spawn_interval_decay <= 0.0 or spawn_interval_decay > 1.0:
		errors.append("spawn_interval_decay must be in (0, 1]")
	if batch_from_wave.size() != batch_size.size() or batch_size.is_empty():
		errors.append("batch_from_wave and batch_size must be non-empty and the same length")
	if live_cap_start <= 0 or live_cap_max < live_cap_start:
		errors.append("live cap must be > 0 and max >= start")
	if elite_chance_max < 0.0 or elite_chance_max > 1.0:
		errors.append("elite_chance_max must be in [0, 1]")
	if mix_bands.is_empty():
		errors.append("mix_bands is empty")
	elif mix_bands.filter(func(b: WaveMixBand) -> bool: return b.from_wave == 1).is_empty():
		errors.append("a mix band must start at wave 1")
	for band: WaveMixBand in mix_bands:
		errors.append_array(band.validate())
	return errors
