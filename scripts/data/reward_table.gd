class_name RewardTable
extends Resource
## Wave-clear rewards, item rarity and salvage (balance_data.md "Rewards").

@export var wave_coins_min: int = 8
@export var wave_coins_max: int = 15
@export var wave_diamond_every_n: int = 3
@export var wave_diamonds: int = 1
@export_range(0.0, 1.0) var wave_item_chance: float = 0.15
## Weights for [common, rare, epic].
@export var rarity_weights: PackedInt32Array = [75, 22, 3]
@export var salvage_coins: PackedInt32Array = [5, 15, 40]
@export var coin_pickup_value: int = 1


func diamonds_for_wave(wave: int) -> int:
	return wave_diamonds if wave % wave_diamond_every_n == 0 else 0


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if wave_coins_min < 0 or wave_coins_max < wave_coins_min:
		errors.append("wave coin range is invalid")
	if wave_diamond_every_n < 1:
		errors.append("wave_diamond_every_n must be >= 1")
	if rarity_weights.size() != EquipmentData.RARITY_COUNT:
		errors.append("rarity_weights needs one weight per rarity")
	if salvage_coins.size() != EquipmentData.RARITY_COUNT:
		errors.append("salvage_coins needs one value per rarity")
	if coin_pickup_value < 1:
		errors.append("coin_pickup_value must be >= 1")
	return errors
