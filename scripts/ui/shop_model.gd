class_name ShopModel
extends RefCounted
## Permanent upgrade shop rows (roadmap 4.7), node-free. Reads the profile each call, so it is
## always current after a purchase. Buying goes through Economy (atomic save).

enum State { BUYABLE, TOO_EXPENSIVE, MAXED }


class Row:
	var upgrade: PermanentUpgradeData
	var level: int = 0
	var cost: int = 0
	var state: State = State.BUYABLE
	## Total bonus now and after the next level, e.g. "+6%" and "+9%".
	var effect_now: String = ""
	var effect_next: String = ""


static func rows(profile: Dictionary, upgrades: Array[PermanentUpgradeData]) -> Array[Row]:
	var coins: int = int(profile["wallet"]["coins"])
	var out: Array[Row] = []
	for u: PermanentUpgradeData in upgrades:
		var r: Row = Row.new()
		r.upgrade = u
		r.level = PermanentShop.level_of(profile, u)
		r.effect_now = format_effect(u, r.level)
		if r.level >= u.max_level:
			r.state = State.MAXED
		else:
			r.cost = u.cost(r.level)
			r.effect_next = format_effect(u, r.level + 1)
			r.state = State.BUYABLE if coins >= r.cost else State.TOO_EXPENSIVE
		out.append(r)
	return out


## Total bonus at `level`: "+15" for flat stats, "+7.5%" for percentages.
static func format_effect(upgrade: PermanentUpgradeData, level: int) -> String:
	var total: float = upgrade.value_per_level * level
	if upgrade.op == Stats.Op.PCT:
		return "+%s%%" % _trim(total * 100.0)
	return "+%s" % _trim(total)


static func _trim(value: float) -> String:
	var rounded: float = snappedf(value, 0.1)
	if is_equal_approx(rounded, roundf(rounded)):
		return str(int(roundf(rounded)))
	return "%.1f" % rounded
