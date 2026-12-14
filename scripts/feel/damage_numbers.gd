class_name DamageNumbers
extends RefCounted
## Floating damage numbers (roadmap 7.3) as plain data in a fixed pool: no nodes. Hits on the
## same enemy within the merge window add to one number; when the pool is full the oldest
## number is reused. Off when the setting is off.


class Entry:
	var key: int = 0
	var at: Vector2 = Vector2.ZERO
	var amount: int = 0
	var age_s: float = 0.0
	var live: bool = false


var enabled: bool = true
var entries: Array[Entry] = []

var _rise_s: float
var _merge_s: float


func _init(config: FeelConfig, on: bool) -> void:
	_rise_s = config.damage_number_rise_s
	_merge_s = config.damage_number_merge_s
	enabled = on
	for i: int in config.damage_number_pool:
		entries.append(Entry.new())


## `key` identifies the enemy (instance id) for merging.
func add(key: int, at: Vector2, amount: float) -> void:
	if not enabled:
		return
	var value: int = maxi(1, roundi(amount))
	var slot: Entry = null
	for e: Entry in entries:
		if e.live and e.key == key and e.age_s <= _merge_s:
			e.amount += value
			e.at = at
			e.age_s = 0.0
			return
		if not e.live and slot == null:
			slot = e
	if slot == null:
		slot = entries[0]
		for e: Entry in entries:
			if e.age_s > slot.age_s:
				slot = e
	slot.key = key
	slot.at = at
	slot.amount = value
	slot.age_s = 0.0
	slot.live = true


func tick(delta: float) -> void:
	for e: Entry in entries:
		if e.live:
			e.age_s += delta
			e.live = e.age_s < _rise_s


func live_count() -> int:
	var n: int = 0
	for e: Entry in entries:
		if e.live:
			n += 1
	return n


## 0 when new, 1 when it disappears.
func progress(e: Entry) -> float:
	return clampf(e.age_s / _rise_s, 0.0, 1.0)
