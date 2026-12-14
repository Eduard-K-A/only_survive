class_name ResultsModel
extends RefCounted
## What the Results screen shows (roadmap 4.5), node-free. The run is already settled when this
## is built (D-026: one settlement path), so the screen only reports and navigates.

var summary: RunSummary
var result: Settlement.Result

var _config: BalanceConfig


func _init(
	run_summary: RunSummary, settle_result: Settlement.Result, config: BalanceConfig
) -> void:
	summary = run_summary
	result = settle_result
	_config = config


## [label key, count text, points] per score part, in the GDD order.
func score_rows() -> Array[Array]:
	return [
		["UI_KILLS", str(summary.kills), summary.kills * _config.score_per_kill],
		[
			"UI_WAVES_CLEARED",
			str(summary.waves_completed),
			summary.waves_completed * _config.score_per_wave
		],
		[
			"UI_TIME",
			PauseModel.format_time(summary.survival_s),
			summary.survival_s * _config.score_per_second
		],
		["UI_COINS", str(summary.coins), summary.coins * _config.score_per_coin],
	]


func total() -> int:
	return summary.score


func is_new_best_score() -> bool:
	return result != null and result.new_bests != null and result.new_bests.score


func is_new_best_wave() -> bool:
	return result != null and result.new_bests != null and result.new_bests.wave


func is_new_best_time() -> bool:
	return result != null and result.new_bests != null and result.new_bests.time


## [label key, value] for what was banked.
func reward_rows() -> Array[Array]:
	return [
		["UI_COINS", summary.coins],
		["UI_DIAMONDS", summary.diamonds],
		["UI_ITEMS", summary.item_ids.size()],
	]


## Coins from items already owned at equal or higher rarity (spec: never silently discarded).
func salvage_coins() -> int:
	return result.salvage_coins if result != null else 0
