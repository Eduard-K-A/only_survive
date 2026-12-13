class_name HubStats
extends RefCounted
## Builds the stats shown on the Hub and used at run start: hero base + permanent upgrades +
## equipment (no run upgrades yet). One function so the Hub and the run can never disagree.


static func build(
	hero: HeroData,
	weapon: WeaponData,
	profile: Dictionary,
	permanent: Array[PermanentUpgradeData],
	catalog: Dictionary[StringName, EquipmentData]
) -> StatAggregator:
	var stats: StatAggregator = StatAggregator.new(hero, weapon)
	PermanentShop.apply_to_stats(profile, permanent, stats)
	EquipmentRules.apply_to_stats(profile, catalog, stats)
	return stats
