class_name LevelProgress
extends RefCounted
## Run XP and level-ups. One pickup can cross several thresholds: each crossing adds to
## `pending_level_ups`, and the level-up screen consumes them one at a time (roadmap 3.8).

var level: int = 1
## XP inside the current level (resets on each level-up, overflow carried).
var xp: int = 0
var pending_level_ups: int = 0
var total_xp: int = 0

var _config: BalanceConfig


func _init(config: BalanceConfig) -> void:
	_config = config


func xp_required() -> int:
	return _config.xp_required(level)


## Adds XP scaled by the XP_GAIN stat (rounded down). Returns how many levels were gained.
func add_xp(amount: int, multiplier: float = 1.0) -> int:
	var scaled: int = floori(amount * multiplier)
	if scaled <= 0:
		return 0
	xp += scaled
	total_xp += scaled
	var gained: int = 0
	while xp >= xp_required():
		xp -= xp_required()
		level += 1
		gained += 1
	pending_level_ups += gained
	return gained


## Takes one queued level-up. Returns false when none are left.
func consume_level_up() -> bool:
	if pending_level_ups <= 0:
		return false
	pending_level_ups -= 1
	return true
