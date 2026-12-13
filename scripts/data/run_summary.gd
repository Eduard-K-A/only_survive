class_name RunSummary
extends RefCounted
## Final numbers of one run, sent with EventBus.run_ended and shown on Results.

var run_id: String = ""
var run_seed: int = 0
## Wave the player was in when the run ended (shown as "wave reached").
var wave_reached: int = 0
var waves_completed: int = 0
var survival_s: int = 0
var kills: int = 0
var coins: int = 0
var diamonds: int = 0
var item_ids: Array[StringName] = []
var upgrade_ids: Array[StringName] = []
var score: int = 0


## Fills `score` from the formula in BalanceConfig (D-027).
func compute_score(config: BalanceConfig) -> void:
	score = config.score(kills, waves_completed, survival_s, coins)
