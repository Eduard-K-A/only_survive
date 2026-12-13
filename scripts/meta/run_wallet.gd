class_name RunWallet
extends RefCounted
## Unbanked rewards of the current run (GDD §22.1). Banked by Settlement exactly once.
## to_snapshot()/from_snapshot() store it as profile.pending_run so an app kill can't lose it
## (D-041, banked on next launch).

var run_id: String = ""
var coins: int = 0
var diamonds: int = 0
## Collected equipment: [{"id": String, "rarity": int}, ...]
var items: Array[Dictionary] = []


func _init(id: String = "") -> void:
	run_id = id


func add_coins(amount: int) -> void:
	coins += maxi(0, amount)


func add_diamonds(amount: int) -> void:
	diamonds += maxi(0, amount)


func add_item(item_id: StringName, rarity: int) -> void:
	items.append({"id": String(item_id), "rarity": rarity})


func to_snapshot() -> Dictionary:
	return {"run_id": run_id, "coins": coins, "diamonds": diamonds, "items": items.duplicate(true)}


static func from_snapshot(snapshot: Dictionary) -> RunWallet:
	var wallet: RunWallet = RunWallet.new(str(snapshot.get("run_id", "")))
	wallet.coins = maxi(0, int(snapshot.get("coins", 0)))
	wallet.diamonds = maxi(0, int(snapshot.get("diamonds", 0)))
	for entry: Variant in snapshot.get("items", []):
		if entry is Dictionary:
			wallet.add_item(StringName(str(entry.get("id", ""))), int(entry.get("rarity", 0)))
	return wallet
