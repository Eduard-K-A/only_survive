class_name StatAggregator
extends RefCounted
## The only place final stats are computed (architecture.md "Stat aggregation").
##
## final = (base + every FLAT modifier)
##         x (1 + PCT sum of PERMANENT) x (1 + PCT sum of EQUIPMENT) x (1 + PCT sum of RUN)
## then clamped per stat. Percentages add within a layer and multiply between layers, so a
## +10% run upgrade is worth the same no matter how much equipment the player has.
##
## Modifiers carry a `source` id so they can be removed exactly (unequip, run end).

signal changed

enum Layer { PERMANENT, EQUIPMENT, RUN }

## Stats that start at 1.0 and act as multipliers elsewhere (attack speed divides cooldown,
## gains multiply rewards).
const MULTIPLIER_STATS: Array[StringName] = [Stats.ATTACK_SPEED, Stats.XP_GAIN, Stats.COIN_GAIN]


class Modifier:
	var layer: Layer
	var stat: StringName
	var op: Stats.Op
	var value: float
	var source: StringName


var _base: Dictionary[StringName, float] = {}
var _max: Dictionary[StringName, float] = {}
var _modifiers: Array[Modifier] = []
var _cache: Dictionary[StringName, float] = {}


func _init(hero: HeroData, weapon: WeaponData) -> void:
	_base[Stats.MAX_HP] = hero.max_hp
	_base[Stats.ATK] = hero.atk
	_base[Stats.DEF] = hero.def
	_base[Stats.MOVE_SPEED] = hero.move_speed
	_base[Stats.PICKUP_RADIUS] = hero.pickup_radius
	_base[Stats.HP_REGEN] = hero.hp_regen
	_base[Stats.PROJECTILE_COUNT] = weapon.projectile_count
	for stat: StringName in MULTIPLIER_STATS:
		_base[stat] = 1.0
	_max[Stats.MOVE_SPEED] = hero.move_speed_max
	_max[Stats.PICKUP_RADIUS] = hero.pickup_radius_max


func add_modifier(
	layer: Layer, stat: StringName, op: Stats.Op, value: float, source: StringName
) -> void:
	if not Stats.is_valid(stat):
		push_error("StatAggregator: unknown stat %s from %s" % [stat, source])
		return
	var mod: Modifier = Modifier.new()
	mod.layer = layer
	mod.stat = stat
	mod.op = op
	mod.value = value
	mod.source = source
	_modifiers.append(mod)
	_invalidate()


## Removes every modifier with this source. Returns true if anything was removed.
func remove_source(source: StringName) -> bool:
	var before: int = _modifiers.size()
	_modifiers = _modifiers.filter(func(m: Modifier) -> bool: return m.source != source)
	if _modifiers.size() == before:
		return false
	_invalidate()
	return true


func clear_layer(layer: Layer) -> void:
	var before: int = _modifiers.size()
	_modifiers = _modifiers.filter(func(m: Modifier) -> bool: return m.layer != layer)
	if _modifiers.size() != before:
		_invalidate()


func modifier_count() -> int:
	return _modifiers.size()


func get_stat(stat: StringName) -> float:
	if not _cache.has(stat):
		_cache[stat] = _compute(stat)
	return _cache[stat]


func _compute(stat: StringName) -> float:
	var flat: float = _base.get(stat, 0.0)
	var pct_by_layer: Dictionary[Layer, float] = {}
	for mod: Modifier in _modifiers:
		if mod.stat != stat:
			continue
		if mod.op == Stats.Op.FLAT:
			flat += mod.value
		else:
			pct_by_layer[mod.layer] = pct_by_layer.get(mod.layer, 0.0) + mod.value
	var result: float = flat
	for layer: Layer in pct_by_layer:
		result *= 1.0 + pct_by_layer[layer]
	return _clamp(stat, result)


func _clamp(stat: StringName, value: float) -> float:
	if _max.has(stat):
		value = minf(value, _max[stat])
	match stat:
		Stats.PROJECTILE_COUNT:
			return maxf(1.0, floorf(value))
		Stats.MAX_HP:
			return maxf(1.0, value)
	return maxf(0.0, value)


func _invalidate() -> void:
	_cache.clear()
	changed.emit()
