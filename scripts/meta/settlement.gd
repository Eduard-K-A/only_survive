class_name Settlement
extends RefCounted
## Banks a run's wallet into the profile exactly once (D-026, D-040, GDD §21.9).
##
## Idempotence: the profile stores `last_settled_run_id`. Settling the same run_id again is a
## no-op, whether it comes from the Results screen, Run Again, Return to Camp, Restart, or crash
## recovery. The caller must save the profile right after a successful settle; because the marker
## and the money are in the same file, one atomic write makes both durable together.


class Result:
	var settled: bool = false
	var coins: int = 0
	var diamonds: int = 0
	var items_added: int = 0
	var items_upgraded: int = 0
	var items_salvaged: int = 0
	var salvage_coins: int = 0
	## Null when settled without a summary (crash recovery has no summary).
	var new_bests: RunRecords.NewBests = null


## Mutates `profile`. Returns a Result whose `settled` is false if this run was already banked.
## `summary` (optional) also updates records, inside the same exactly-once guard.
static func settle(
	profile: Dictionary,
	wallet: RunWallet,
	salvage_table: PackedInt32Array,
	summary: RunSummary = null
) -> Result:
	var result: Result = Result.new()
	if wallet.run_id == "":
		push_error("Settlement: wallet has no run_id; refusing to bank")
		return result
	if profile.get("last_settled_run_id", "") == wallet.run_id:
		return result
	profile["wallet"]["coins"] = int(profile["wallet"]["coins"]) + wallet.coins
	profile["wallet"]["diamonds"] = int(profile["wallet"]["diamonds"]) + wallet.diamonds
	result.coins = wallet.coins
	result.diamonds = wallet.diamonds
	for item: Dictionary in wallet.items:
		var rarity: int = int(item["rarity"])
		match InventoryRules.add_item(profile, StringName(item["id"]), rarity, salvage_table):
			InventoryRules.Outcome.ADDED:
				result.items_added += 1
			InventoryRules.Outcome.UPGRADED:
				result.items_upgraded += 1
			InventoryRules.Outcome.SALVAGED:
				result.items_salvaged += 1
				result.salvage_coins += InventoryRules.salvage_coins_for(rarity, salvage_table)
	if summary != null:
		result.new_bests = RunRecords.apply(profile, summary)
	profile["last_settled_run_id"] = wallet.run_id
	var pending: Variant = profile.get("pending_run")
	if pending is Dictionary and str(pending.get("run_id", "")) == wallet.run_id:
		profile["pending_run"] = null
	result.settled = true
	return result


## Crash recovery (D-041): banks a pending_run snapshot left by an app kill. Safe to call on
## every launch.
static func recover_pending(profile: Dictionary, salvage_table: PackedInt32Array) -> Result:
	var pending: Variant = profile.get("pending_run")
	if not pending is Dictionary:
		return Result.new()
	var result: Result = settle(profile, RunWallet.from_snapshot(pending), salvage_table)
	profile["pending_run"] = null  # already-settled snapshots are stale; clear them too
	return result
