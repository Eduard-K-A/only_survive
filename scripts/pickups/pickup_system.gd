class_name PickupSystem
extends Node2D
## XP gems and coins on the ground (roadmap 3.6). One node draws every pickup from plain arrays
## (no node per pickup), so 300 pickups cost one draw call list and distance checks only.

signal collected(kind: StringName, amount: int)
## An equipment item was picked up (equipment_spec.md "Drops": glowing pickup until collected).
signal item_collected(item_id: StringName, rarity: int)

const XP: StringName = &"xp"
const COIN: StringName = &"coin"
const ITEM: StringName = &"item"
const RARITY_COLORS: Array[Color] = [
	Color(0.85, 0.85, 0.85), Color(0.3, 0.6, 1.0), Color(0.8, 0.4, 1.0)
]
const GLOW_HZ: float = 1.5
const GLOW_PX: float = 10.0
const XP_COLOR: Color = Color(0.35, 0.65, 1.0)
const COIN_COLOR: Color = Color(1.0, 0.82, 0.2)

var positions: PackedVector2Array = []
var kinds: Array[StringName] = []
var amounts: PackedInt32Array = []
## Seconds each pickup has been flying; < 0 while it lies still.
var flying: PackedFloat32Array = []
## Item id per pickup (&"" for XP and coins); for items `amounts` holds the rarity.
var item_ids: Array[StringName] = []

var _glow: float = 0.0

var _rules: PickupRules
var _config: BalanceConfig


func setup(config: BalanceConfig) -> void:
	_config = config
	_rules = PickupRules.new(config.magnet_speed, config.magnet_accel)


func capacity() -> int:
	return _config.max_live_pickups


func count() -> int:
	return positions.size()


## Drops a pickup. When the pool is full, XP merges into the oldest gem and coins into the
## oldest coin, so nothing is lost.
func drop(kind: StringName, amount: int, at: Vector2) -> void:
	if amount <= 0:
		return
	_add(kind, amount, at, &"")


## Drops an equipment item. Items never merge; if the ground is full it is collected at once.
func drop_item(item_id: StringName, rarity: int, at: Vector2) -> void:
	if count() >= _config.max_live_pickups:
		item_collected.emit(item_id, rarity)
		return
	_add(ITEM, rarity, at, item_id)


func _add(kind: StringName, amount: int, at: Vector2, item_id: StringName) -> void:
	if kind != ITEM and count() >= _config.max_live_pickups:
		var oldest: int = kinds.find(kind)
		if oldest >= 0:
			amounts[oldest] += amount
		return
	positions.append(at)
	kinds.append(kind)
	amounts.append(amount)
	flying.append(-1.0)
	item_ids.append(item_id)


func step(delta: float, hero: Vector2, pickup_radius: float, body_radius: float) -> void:
	_glow = fmod(_glow + delta * GLOW_HZ, 1.0)
	for i: int in range(count() - 1, -1, -1):
		var pos: Vector2 = positions[i]
		if flying[i] < 0.0 and PickupRules.in_magnet_range(pos, hero, pickup_radius):
			flying[i] = 0.0
		if flying[i] >= 0.0:
			flying[i] += delta
			pos = pos.move_toward(hero, _rules.speed_after(flying[i]) * delta)
			positions[i] = pos
		if PickupRules.touches(pos, hero, body_radius, _config.pickup_radius_px):
			if kinds[i] == ITEM:
				item_collected.emit(item_ids[i], amounts[i])
			else:
				collected.emit(kinds[i], amounts[i])
			positions.remove_at(i)
			kinds.remove_at(i)
			amounts.remove_at(i)
			flying.remove_at(i)
			item_ids.remove_at(i)
	queue_redraw()


func _draw() -> void:
	var r: float = _config.pickup_radius_px
	for i: int in count():
		var p: Vector2 = positions[i]
		if kinds[i] == ITEM:
			var c: Color = RARITY_COLORS[clampi(amounts[i], 0, RARITY_COLORS.size() - 1)]
			var halo: Color = c
			halo.a = 0.35
			draw_circle(p, r * 1.6 + GLOW_PX * (0.5 + 0.5 * sin(_glow * TAU)), halo)
			draw_rect(Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), c)
		elif kinds[i] == XP:
			draw_colored_polygon(
				PackedVector2Array(
					[p + Vector2(0, -r), p + Vector2(r, 0), p + Vector2(0, r), p + Vector2(-r, 0)]
				),
				XP_COLOR
			)
		else:
			draw_circle(p, r, COIN_COLOR)
