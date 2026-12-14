class_name PlayerMotion
extends RefCounted
## Player movement maths (roadmap 3.2). Input is the joystick output (length 0..1); speed is
## the aggregated move_speed stat.


## New position after `delta` seconds, kept inside `bounds`. No movement while frozen
## (pause or level-up, D-022).
static func step(
	position: Vector2, input: Vector2, speed: float, delta: float, bounds: Rect2, frozen: bool
) -> Vector2:
	if frozen or delta <= 0.0:
		return position
	var moved: Vector2 = position + input.limit_length(1.0) * speed * delta
	return moved.clamp(bounds.position, bounds.end)


## The arena shrunk by the player's body radius, so the body never crosses an edge.
static func walkable(arena: Rect2, body_radius: float) -> Rect2:
	return arena.grow(-body_radius)
