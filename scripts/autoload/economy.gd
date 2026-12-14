extends Node
## Run wallet and banking (D-026, D-040, D-041). Thin wrapper: the rules live in RunWallet,
## Settlement and InventoryRules, which are unit-tested; this node wires them to Profile and
## EventBus.
##
## Flow: start_run() -> add_* during the run -> snapshot_pending() at each wave clear and when the
## app is backgrounded -> settle_run() on death / Return to Camp / Restart / Run Again.
## recover_on_launch() banks a snapshot left by an app kill.

const COINS: StringName = &"coins"
const DIAMONDS: StringName = &"diamonds"
const REWARD_TABLE: RewardTable = preload("res://resources/rewards/reward_table.tres")

var wallet: RunWallet = RunWallet.new()


func _ready() -> void:
	EventBus.app_backgrounded.connect(snapshot_pending)


func start_run(run_id: String) -> void:
	wallet = RunWallet.new(run_id)
	_emit_currency()


func add_coins(amount: int) -> void:
	wallet.add_coins(amount)
	_emit_currency()


func add_diamonds(amount: int) -> void:
	wallet.add_diamonds(amount)
	_emit_currency()


func add_item(item_id: StringName, rarity: int) -> void:
	wallet.add_item(item_id, rarity)
	EventBus.item_dropped.emit(item_id, rarity)


## Writes the unbanked wallet to disk so an app kill can't lose it.
func snapshot_pending() -> void:
	if wallet.run_id == "":
		return
	Profile.data["pending_run"] = wallet.to_snapshot()
	Profile.save()


## Banks the current run, and its records if a summary is given, exactly once; then saves.
func settle_run(summary: RunSummary = null) -> Settlement.Result:
	var result: Settlement.Result = Settlement.settle(
		Profile.data, wallet, REWARD_TABLE.salvage_coins, summary
	)
	if result.settled:
		Profile.save()
		EventBus.settlement_completed.emit(wallet.run_id)
		_emit_currency()
	return result


## Buys one level. Works on a copy of the profile and keeps it only if the save succeeds, so a
## failed write never leaves coins spent without the upgrade (all-or-nothing, GDD §7.4).
func purchase_permanent(upgrade: PermanentUpgradeData) -> PermanentShop.Outcome:
	var draft: Dictionary = Profile.data.duplicate(true)
	var outcome: PermanentShop.Outcome = PermanentShop.purchase(draft, upgrade)
	if outcome != PermanentShop.Outcome.OK:
		return outcome
	var previous: Dictionary = Profile.data
	Profile.data = draft
	if Profile.save() != OK:
		Profile.data = previous
		return PermanentShop.Outcome.SAVE_FAILED
	# Saved: copy the result into the same dictionary, because screens (HubModel) hold it.
	previous.clear()
	previous.merge(draft)
	Profile.data = previous
	EventBus.purchase_completed.emit(upgrade.id, PermanentShop.level_of(draft, upgrade))
	_emit_currency()
	return outcome


## Call once after Profile.load_from_disk() at boot.
func recover_on_launch() -> Settlement.Result:
	var had_pending: bool = Profile.data.get("pending_run") is Dictionary
	var result: Settlement.Result = Settlement.recover_pending(
		Profile.data, REWARD_TABLE.salvage_coins
	)
	if had_pending:
		Profile.save()
	return result


func _emit_currency() -> void:
	var banked: Dictionary = Profile.data["wallet"]
	EventBus.currency_changed.emit(COINS, wallet.coins, int(banked["coins"]))
	EventBus.currency_changed.emit(DIAMONDS, wallet.diamonds, int(banked["diamonds"]))
