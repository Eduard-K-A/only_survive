class_name RunSummary
extends RefCounted
## Final numbers of one run, sent with EventBus.run_ended and shown on Results.

var run_id: String = ""
var run_seed: int = 0
var waves_completed: int = 0
var survival_s: int = 0
var kills: int = 0
var coins: int = 0
var diamonds: int = 0
var item_ids: Array[StringName] = []
var upgrade_ids: Array[StringName] = []
var score: int = 0
