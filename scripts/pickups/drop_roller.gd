class_name DropRoller
extends RefCounted
## Rolls everything an enemy kill or a cleared wave gives (GDD §5.6, §22.3, equipment_spec.md).
## Rolls happen in a fixed order on the run RNG so a seed reproduces every drop:
##   enemy:  coins -> diamond -> item
##   item:   slot (uniform over exposed slots with items) -> item (uniform) -> rarity (weighted)
##   wave:   coins (uniform min..max) -> item chance; diamonds are fixed per wave number.


class Drop:
	var xp: int = 0
	var coins: int = 0
	var diamonds: int = 0
	## Empty id means no item.
	var item_id: StringName = &""
	var item_rarity: int = 0


var _rewards: RewardTable
var _rng: RandomNumberGenerator
var _items_by_slot: Dictionary[EquipmentData.Slot, Array] = {}
var _slots_with_items: Array[EquipmentData.Slot] = []


func _init(rewards: RewardTable, catalog: Array[EquipmentData], rng: RandomNumberGenerator) -> void:
	_rewards = rewards
	_rng = rng
	for item: EquipmentData in catalog:
		if not EquipmentData.EXPOSED_SLOTS.has(item.slot):
			continue
		if not _items_by_slot.has(item.slot):
			_items_by_slot[item.slot] = []
			_slots_with_items.append(item.slot)
		_items_by_slot[item.slot].append(item)
	# Fixed slot order regardless of catalog order, for determinism.
	_slots_with_items.sort()


func roll_enemy(stats: EnemyStats) -> Drop:
	var drop: Drop = Drop.new()
	drop.xp = stats.xp
	if _rng.randf() < stats.coin_chance:
		if stats.coins_max > 0:
			drop.coins = _rng.randi_range(stats.coins_min, stats.coins_max)
		else:
			drop.coins = _rewards.coin_pickup_value
	if stats.diamonds > 0:
		drop.diamonds = stats.diamonds
	elif _rng.randf() < stats.diamond_chance:
		drop.diamonds = 1
	if _rng.randf() < stats.item_chance:
		_roll_item_into(drop)
	return drop


## Healing pickup roll (D-067): chance by enemy kind, only while the hero is hurt enough and
## fewer than the cap are on the ground. Seeded like every other drop.
func roll_heal(stats: EnemyStats, config: BalanceConfig, hp_ratio: float, on_ground: int) -> bool:
	if not config.healing_pickup_enabled or on_ground >= config.heal_max_on_ground:
		return false
	if hp_ratio >= config.heal_roll_below_hp_ratio:
		return false
	var chance: float = config.heal_chance_common
	if stats.boss != null:
		chance = config.heal_chance_boss
	elif stats.is_elite:
		chance = config.heal_chance_elite
	return _rng.randf() < chance


func roll_wave(wave: int) -> Drop:
	var drop: Drop = Drop.new()
	drop.coins = _rng.randi_range(_rewards.wave_coins_min, _rewards.wave_coins_max)
	drop.diamonds = _rewards.diamonds_for_wave(wave)
	if _rng.randf() < _rewards.wave_item_chance:
		_roll_item_into(drop)
	return drop


## Weighted rarity index (0 common, 1 rare, 2 epic).
func roll_rarity() -> int:
	var total: int = 0
	for w: int in _rewards.rarity_weights:
		total += w
	var roll: int = _rng.randi_range(0, total - 1)
	for i: int in _rewards.rarity_weights.size():
		roll -= _rewards.rarity_weights[i]
		if roll < 0:
			return i
	return 0


func _roll_item_into(drop: Drop) -> void:
	if _slots_with_items.is_empty():
		return
	var slot: EquipmentData.Slot = _slots_with_items[_rng.randi_range(
		0, _slots_with_items.size() - 1
	)]
	var items: Array = _items_by_slot[slot]
	var item: EquipmentData = items[_rng.randi_range(0, items.size() - 1)]
	drop.item_id = item.id
	drop.item_rarity = roll_rarity()
