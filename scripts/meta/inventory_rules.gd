class_name InventoryRules
extends RefCounted
## Equipment ownership (equipment_spec.md "Ownership"): the profile keeps one entry per item id,
## the highest rarity owned. A drop at equal or lower rarity is salvaged into coins; a higher
## rarity replaces it. Nothing is discarded silently: every outcome is returned to the caller.

enum Outcome { ADDED, UPGRADED, SALVAGED }


## Applies one drop to `profile` (mutates it). Returns the outcome; salvage coins are added to the
## profile wallet and reported through `salvage_coins_for`.
static func add_item(
	profile: Dictionary, item_id: StringName, rarity: int, salvage_coins: PackedInt32Array
) -> Outcome:
	var owned: Dictionary = profile["equipment"]["owned"]
	var key: String = String(item_id)
	if not owned.has(key):
		owned[key] = rarity
		return Outcome.ADDED
	if rarity > int(owned[key]):
		owned[key] = rarity
		return Outcome.UPGRADED
	profile["wallet"]["coins"] = (
		int(profile["wallet"]["coins"]) + salvage_coins_for(rarity, salvage_coins)
	)
	return Outcome.SALVAGED


static func salvage_coins_for(rarity: int, salvage_coins: PackedInt32Array) -> int:
	if rarity < 0 or rarity >= salvage_coins.size():
		return 0
	return salvage_coins[rarity]
