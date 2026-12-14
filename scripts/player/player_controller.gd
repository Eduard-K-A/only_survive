class_name PlayerController
extends CharacterBody2D
## Graybox hero (roadmap 3.2). Moves by PlayerMotion; knows nothing about input or UI: the Run
## scene passes it the joystick output each physics frame.

const COLLISION_LAYER_PLAYER: int = 2
const COLOR: Color = Color(0.95, 0.75, 0.25)

var body_radius: float = 0.0


func setup(hero: HeroData) -> void:
	body_radius = hero.body_radius_px
	collision_layer = 1 << (COLLISION_LAYER_PLAYER - 1)
	collision_mask = 0
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = body_radius
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = shape
	add_child(collider)
	queue_redraw()


func move(input: Vector2, speed: float, delta: float, arena: Rect2, frozen: bool) -> void:
	var bounds: Rect2 = PlayerMotion.walkable(arena, body_radius)
	global_position = PlayerMotion.step(global_position, input, speed, delta, bounds, frozen)


func _draw() -> void:
	draw_circle(Vector2.ZERO, body_radius, COLOR)
