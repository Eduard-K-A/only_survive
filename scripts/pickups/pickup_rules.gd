class_name PickupRules
extends RefCounted
## Pickup movement and collection (roadmap 3.6, balance_data.md "Pickups"). Pure logic on
## positions, so PickupSystem only draws and owns the pool.

## Speed a pickup starts flying at once the hero is in range; it then accelerates.
var magnet_speed: float
var magnet_accel: float


func _init(speed: float, accel: float) -> void:
	magnet_speed = speed
	magnet_accel = accel


## True when the pickup starts flying to the hero.
static func in_magnet_range(pos: Vector2, hero: Vector2, pickup_radius: float) -> bool:
	return pos.distance_squared_to(hero) <= pickup_radius * pickup_radius


## True when the pickup touches the hero's body and is collected.
static func touches(pos: Vector2, hero: Vector2, body_radius: float, own_radius: float) -> bool:
	var r: float = body_radius + own_radius
	return pos.distance_squared_to(hero) <= r * r


## Speed after `flying_s` seconds of flight.
func speed_after(flying_s: float) -> float:
	return magnet_speed + magnet_accel * flying_s


## Amount after a gain multiplier (XP_GAIN, COIN_GAIN), rounded down but at least 1.
static func scaled(amount: int, multiplier: float) -> int:
	if amount <= 0:
		return 0
	return maxi(1, floori(amount * multiplier))
