class_name PickupSystem
extends Node2D
## XP gems and coins on the ground (roadmap 3.6). One node draws every pickup from plain arrays
## (no node per pickup), so 300 pickups cost one draw call list and distance checks only.
## With PickupArt the pickups are the approved sprites (A-027/A-028) in one atlas batch;
## without it they fall back to flat shapes.

signal collected(kind: StringName, amount: int)
## An equipment item was picked up (equipment_spec.md "Drops": glowing pickup until collected).
signal item_collected(item_id: StringName, rarity: int)

const XP: StringName = &"xp"
const COIN: StringName = &"coin"
const ITEM: StringName = &"item"
## Healing heart (D-067): `amount` is the HP it restores.
const HEAL: StringName = &"heal"
const HEAL_COLOR: Color = Color(0.85, 0.26, 0.26)
## Fallback heart shape size, relative to the pickup radius.
const HEAL_SIZE: float = 1.2
const RARITY_COLORS: Array[Color] = [
	Color(0.85, 0.85, 0.85), Color(0.3, 0.6, 1.0), Color(0.8, 0.4, 1.0)
]
## Item shape per rarity, so rarity is not shown by colour alone (7.4): common square,
## rare diamond, epic star; rare and epic are drawn larger.
const RARITY_SHAPES: Array[ShapeBatch.Shape] = [
	ShapeBatch.Shape.SQUARE, ShapeBatch.Shape.DIAMOND, ShapeBatch.Shape.STAR
]
const RARITY_SIZES: Array[float] = [1.0, 1.3, 1.6]
## Item token art per rarity (A-027).
const RARITY_ART: Array[StringName] = [&"item_common", &"item_rare", &"item_epic"]
const GLOW_HZ: float = 1.5
const GLOW_PX: float = 10.0
const HALO_ALPHA: float = 0.35
const HALO_SCALE: float = 1.6
const COIN_COLOR: Color = Color(1.0, 0.82, 0.2)

var positions: PackedVector2Array = []
var kinds: Array[StringName] = []
var amounts: PackedInt32Array = []
## Seconds each pickup has been flying; < 0 while it lies still.
var flying: PackedFloat32Array = []
## Item id per pickup (&"" for XP and coins); for items `amounts` holds the rarity.
var item_ids: Array[StringName] = []
## Seconds since each pickup dropped (drives the landing and idle clips).
var ages: PackedFloat32Array = []

var _glow: float = 0.0
## Every pickup in one draw call (roadmap 7.2); items also add a halo.
var _batch: ShapeBatch
var _sprites: SpriteBatch
var _art: PickupArt

var _rules: PickupRules
var _config: BalanceConfig


func setup(config: BalanceConfig, art: PickupArt = null) -> void:
	_config = config
	_art = art
	_rules = PickupRules.new(config.magnet_speed, config.magnet_accel)
	_batch = ShapeBatch.new()
	_batch.setup(config.max_live_pickups * 2)
	add_child(_batch)
	if _art != null:
		_sprites = SpriteBatch.new()
		_sprites.name = "SpriteBatch"
		_sprites.setup(config.max_live_pickups, _art.atlas)
		add_child(_sprites)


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
	if kind == HEAL and count() >= _config.max_live_pickups:
		return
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
	ages.append(0.0)


## `hero_hurt` false leaves hearts on the ground: they are not pulled in or picked up at full HP.
func step(
	delta: float, hero: Vector2, pickup_radius: float, body_radius: float, hero_hurt: bool = true
) -> void:
	_glow = fmod(_glow + delta * GLOW_HZ, 1.0)
	for i: int in range(count() - 1, -1, -1):
		ages[i] += delta
		var pos: Vector2 = positions[i]
		if kinds[i] == HEAL and not hero_hurt:
			flying[i] = -1.0
			continue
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
			ages.remove_at(i)
	redraw()


## Refills the pickup batch: item halos, then items, gems and coins (roadmap 7.2).
func redraw() -> void:
	var r: float = _config.pickup_radius_px
	_batch.begin()
	if _art != null:
		_redraw_sprites(r)
		return
	for i: int in count():
		if kinds[i] == ITEM:
			var halo: Color = RARITY_COLORS[clampi(amounts[i], 0, RARITY_COLORS.size() - 1)]
			halo.a = HALO_ALPHA
			var glow: float = r * HALO_SCALE + GLOW_PX * (0.5 + 0.5 * sin(_glow * TAU))
			_batch.add(positions[i], glow, halo, ShapeBatch.Shape.CIRCLE)
	for i: int in count():
		if kinds[i] == ITEM:
			var rarity: int = clampi(amounts[i], 0, RARITY_COLORS.size() - 1)
			_batch.add(
				positions[i], r * RARITY_SIZES[rarity], RARITY_COLORS[rarity], RARITY_SHAPES[rarity]
			)
		elif kinds[i] == XP:
			_batch.add(positions[i], r, Palette.XP, ShapeBatch.Shape.DIAMOND)
		elif kinds[i] == HEAL:
			_batch.add(positions[i], r * HEAL_SIZE, HEAL_COLOR, ShapeBatch.Shape.CIRCLE)
		else:
			_batch.add(positions[i], r, COIN_COLOR, ShapeBatch.Shape.CIRCLE)
	_batch.end()


## Art id of pickup `i`: XP size by amount, coin, or the item token of its rarity.
func art_of(i: int) -> StringName:
	if kinds[i] == ITEM:
		return RARITY_ART[clampi(amounts[i], 0, RARITY_ART.size() - 1)]
	if kinds[i] == XP:
		return _art.xp_art(amounts[i])
	if kinds[i] == HEAL:
		return &"heal"
	return &"coin"


## Item halos stay flat shapes under the sprites; every pickup is one atlas sprite on top.
func _redraw_sprites(r: float) -> void:
	for i: int in count():
		if kinds[i] == ITEM:
			var halo: Color = RARITY_COLORS[clampi(amounts[i], 0, RARITY_COLORS.size() - 1)]
			halo.a = HALO_ALPHA
			var glow: float = r * HALO_SCALE + GLOW_PX * (0.5 + 0.5 * sin(_glow * TAU))
			_batch.add(positions[i], glow, halo, ShapeBatch.Shape.CIRCLE)
	_batch.end()
	_sprites.begin()
	for i: int in count():
		var id: StringName = art_of(i)
		var uv: Vector4
		var land_s: float = _art.clip_seconds(id, &"land", _art.land_fps)
		if flying[i] >= 0.0:
			uv = _art.frame(id, &"magnet", flying[i], _art.magnet_fps, false)
		elif ages[i] < land_s:
			uv = _art.frame(id, &"land", ages[i], _art.land_fps, false)
		else:
			# Offset each pickup's loop by its spot so a pile does not pulse in step.
			var phase: float = fposmod(positions[i].x * 0.013 + positions[i].y * 0.007, 1.0)
			uv = _art.frame(id, &"idle", ages[i] - land_s + phase, _art.idle_fps, true)
		var side: float = _art.quad_px.get(id, 0.0)
		_sprites.add(positions[i], Vector2(side, side), uv)
	_sprites.end()


## Hearts on the ground now (for the drop cap).
func heal_count() -> int:
	return kinds.count(HEAL)
