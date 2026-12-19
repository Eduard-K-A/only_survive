class_name LevelUpModel
extends RefCounted
## Level-up flow (roadmap 3.8): one offer at a time from the queued level-ups. The offer is kept
## until a card is picked, so pausing and resuming shows the same three cards. Node-free.

signal opened(offer: Array[UpgradeData])
signal closed
## Emitted after a pick is applied; `heal` is the upgrade's heal-on-pick HP.
signal picked(upgrade: UpgradeData, heal: float)

var offer: Array[UpgradeData] = []
## Cards per offer; the Run sets it from BalanceConfig.level_up_offer_size.
var offer_size: int = UpgradePicker.DEFAULT_OFFER_SIZE

var _progress: LevelProgress
var _upgrades: RunUpgrades
var _pool: Array[UpgradeData]
var _rng: RandomNumberGenerator
var _machine: RunStateMachine


func _init(
	progress: LevelProgress,
	upgrades: RunUpgrades,
	pool: Array[UpgradeData],
	rng: RandomNumberGenerator,
	machine: RunStateMachine
) -> void:
	_progress = progress
	_upgrades = upgrades
	_pool = pool
	_rng = rng
	_machine = machine


func is_open() -> bool:
	return not offer.is_empty()


## Opens the next offer if a level-up is queued and none is showing.
func check() -> void:
	if is_open() or _machine.state == RunStateMachine.State.PLAYER_DEAD:
		return
	if not _progress.consume_level_up():
		return
	offer = UpgradePicker.pick(_pool, _upgrades.stacks(), _rng, offer_size)
	if offer.is_empty():
		return
	_machine.set_level_up_open(true)
	EventBus.level_up.emit(_progress.level, offer)
	opened.emit(offer)


func pick(index: int) -> void:
	if index < 0 or index >= offer.size():
		return
	var upgrade: UpgradeData = offer[index]
	offer = []
	var heal: float = _upgrades.apply(upgrade)
	EventBus.upgrade_chosen.emit(upgrade, _upgrades.stacks_of(upgrade.id))
	picked.emit(upgrade, heal)
	_machine.set_level_up_open(false)
	closed.emit()
	check()


## One row per card: name and description keys, rarity, icon and "stacks after picking / max".
func rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for u: UpgradeData in offer:
		var next: int = _upgrades.stacks_of(u.id) + 1
		(
			out
			. append(
				{
					"name_key": u.name_key,
					"desc_key": u.desc_key,
					"rarity": int(u.rarity),
					"icon": u.icon,
					"stack": "" if u.is_fallback else tr("UI_STACK") % [next, u.max_stacks],
				}
			)
		)
	return out
