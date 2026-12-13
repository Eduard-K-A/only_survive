class_name PermanentShop
extends RefCounted
## Permanent upgrade purchases (GDD §7.2-7.4, acceptance §D).
## A purchase either fully succeeds (coins deducted AND level raised) or changes nothing.
## The Economy autoload runs it on a copy of the profile and only keeps the copy if the save
## succeeds, so a failed write can't leave coins spent without the upgrade.

## SAVE_FAILED is only returned by Economy.purchase_permanent (profile left unchanged).
enum Outcome { OK, MAX_LEVEL, NOT_ENOUGH_COINS, SAVE_FAILED }


static func level_of(profile: Dictionary, upgrade: PermanentUpgradeData) -> int:
	return int(profile["permanent_upgrades"].get(String(upgrade.id), 0))


## Cost of the next level, or -1 when maxed.
static func next_cost(profile: Dictionary, upgrade: PermanentUpgradeData) -> int:
	var level: int = level_of(profile, upgrade)
	return -1 if level >= upgrade.max_level else upgrade.cost(level)


static func purchase(profile: Dictionary, upgrade: PermanentUpgradeData) -> Outcome:
	var level: int = level_of(profile, upgrade)
	if level >= upgrade.max_level:
		return Outcome.MAX_LEVEL
	var cost: int = upgrade.cost(level)
	var coins: int = int(profile["wallet"]["coins"])
	if coins < cost:
		return Outcome.NOT_ENOUGH_COINS
	profile["wallet"]["coins"] = coins - cost
	profile["permanent_upgrades"][String(upgrade.id)] = level + 1
	return Outcome.OK


## Rebuilds the PERMANENT layer of `stats` from the owned levels.
static func apply_to_stats(
	profile: Dictionary, upgrades: Array[PermanentUpgradeData], stats: StatAggregator
) -> void:
	stats.clear_layer(StatAggregator.Layer.PERMANENT)
	for upgrade: PermanentUpgradeData in upgrades:
		var level: int = level_of(profile, upgrade)
		if level > 0:
			stats.add_modifier(
				StatAggregator.Layer.PERMANENT,
				upgrade.stat,
				upgrade.op,
				upgrade.value_per_level * level,
				StringName("perm:%s" % upgrade.id)
			)
