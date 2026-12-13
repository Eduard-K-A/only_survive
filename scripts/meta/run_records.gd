class_name RunRecords
extends RefCounted
## Updates best and lifetime records from a finished run (GDD §21.8, acceptance §A).
## Called by Settlement inside the exactly-once guard, so a run is never counted twice.


class NewBests:
	var wave: bool = false
	var time: bool = false
	var score: bool = false


static func apply(profile: Dictionary, summary: RunSummary) -> NewBests:
	var records: Dictionary = profile["records"]
	var bests: NewBests = NewBests.new()
	if summary.wave_reached > int(records["best_wave"]):
		records["best_wave"] = summary.wave_reached
		bests.wave = true
	if summary.survival_s > int(records["best_time_s"]):
		records["best_time_s"] = summary.survival_s
		bests.time = true
	if summary.score > int(records["best_score"]):
		records["best_score"] = summary.score
		bests.score = true
	records["total_runs"] = int(records["total_runs"]) + 1
	records["total_kills"] = int(records["total_kills"]) + summary.kills
	return bests
