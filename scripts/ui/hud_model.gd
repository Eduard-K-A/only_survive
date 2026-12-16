class_name HudModel
extends RefCounted
## What the graybox HUD shows (roadmap 3.9), as plain values. The Run fills it each frame from
## gameplay state; the HUD view only draws it. Gameplay never reads it (S7).

const SECONDS_PER_MINUTE: int = 60
## Below this share of max HP the HP number turns into a warning; the Run sets it from
## BalanceConfig.low_hp_warning_ratio.
var low_hp_ratio: float = 0.0

var hp: int = 0
var max_hp: int = 1
var wave: int = 0
var time_left_s: float = 0.0
var level: int = 1
var xp: int = 0
var xp_required: int = 1
var coins: int = 0
var diamonds: int = 0
## Boss HP share 0..1, or below 0 when no Boss is alive (D-079).
var boss_ratio: float = -1.0
var boss_name_key: String = ""


func has_boss() -> bool:
	return boss_ratio >= 0.0


func hp_ratio() -> float:
	return clampf(float(hp) / float(maxi(1, max_hp)), 0.0, 1.0)


func xp_ratio() -> float:
	return clampf(float(xp) / float(maxi(1, xp_required)), 0.0, 1.0)


func is_low_hp() -> bool:
	return hp > 0 and hp_ratio() < low_hp_ratio


func hp_text() -> String:
	return "%d/%d" % [hp, max_hp]


func wave_text() -> String:
	return tr("UI_HUD_WAVE") % wave


func level_text() -> String:
	return tr("UI_HUD_LEVEL") % level


## Time left as m:ss, rounded up so "0:00" only shows when the wave is over.
func time_text() -> String:
	var total: int = ceili(maxf(0.0, time_left_s) - 0.000001)
	@warning_ignore("integer_division")
	return "%d:%02d" % [total / SECONDS_PER_MINUTE, total % SECONDS_PER_MINUTE]
