class_name RunUpgrades
extends RefCounted
## Upgrades chosen during one run. Each pick adds one modifier to the StatAggregator RUN layer
## (never writes stats directly, GDD §6.6). Cleared when the run ends.

var _stats: StatAggregator
var _stacks: Dictionary[StringName, int] = {}
var _chosen: Array[StringName] = []


func _init(stats: StatAggregator) -> void:
	_stats = stats


## Applies one stack. Returns the HP to heal now (0 if none). Refuses capped upgrades.
func apply(upgrade: UpgradeData) -> float:
	var current: int = _stacks.get(upgrade.id, 0)
	if not upgrade.is_fallback and current >= upgrade.max_stacks:
		push_warning("RunUpgrades: %s is already at max stacks" % upgrade.id)
		return 0.0
	_stacks[upgrade.id] = current + 1
	_chosen.append(upgrade.id)
	if upgrade.stat != &"":
		var source: StringName = StringName("upg:%s:%d" % [upgrade.id, current + 1])
		_stats.add_modifier(
			StatAggregator.Layer.RUN, upgrade.stat, upgrade.op, upgrade.value, source
		)
	return upgrade.heal_on_pick


func stacks_of(id: StringName) -> int:
	return _stacks.get(id, 0)


## Read-only copy of current stacks, for UpgradePicker.
func stacks() -> Dictionary[StringName, int]:
	return _stacks.duplicate()


## Upgrade ids in the order chosen (for the pause summary and Results).
func chosen_ids() -> Array[StringName]:
	return _chosen.duplicate()


func reset() -> void:
	_stacks.clear()
	_chosen.clear()
	_stats.clear_layer(StatAggregator.Layer.RUN)
