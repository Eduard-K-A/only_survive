class_name UpgradePicker
extends RefCounted
## Builds a level-up offer (GDD §6.3). Stateless: all randomness comes from the run RNG passed in,
## so a seed reproduces the exact same offers.
##
## 1. Eligible = not a fallback card and stacks < max_stacks.
## 2. Pick up to `count` distinct eligible cards uniformly (partial Fisher-Yates shuffle).
## 3. If fewer than `count` were eligible, add the fallback card once.
## Rarity weighting is off in MVP (D-025); add it here if that decision changes.

const DEFAULT_OFFER_SIZE: int = 3


static func pick(
	pool: Array[UpgradeData],
	stacks: Dictionary[StringName, int],
	rng: RandomNumberGenerator,
	count: int = DEFAULT_OFFER_SIZE
) -> Array[UpgradeData]:
	var eligible: Array[UpgradeData] = []
	var fallback: UpgradeData = null
	for upgrade: UpgradeData in pool:
		if upgrade.is_fallback:
			if fallback == null:
				fallback = upgrade
		elif stacks.get(upgrade.id, 0) < upgrade.max_stacks:
			eligible.append(upgrade)

	# Partial Fisher-Yates: swap a random remaining card into slot i for the first `count` slots.
	var offer: Array[UpgradeData] = []
	var take: int = mini(count, eligible.size())
	for i: int in take:
		var j: int = rng.randi_range(i, eligible.size() - 1)
		var chosen: UpgradeData = eligible[j]
		eligible[j] = eligible[i]
		eligible[i] = chosen
		offer.append(chosen)

	if offer.size() < count and fallback != null:
		offer.append(fallback)
	return offer
