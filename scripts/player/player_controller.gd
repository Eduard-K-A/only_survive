class_name PlayerController
extends CharacterBody2D
## Graybox hero (roadmap 3.2). Moves by PlayerMotion; knows nothing about input or UI: the Run
## scene passes it the joystick output each physics frame.

const COLLISION_LAYER_PLAYER: int = 2
const COLLISION_LAYER_ENEMY: int = 3
const COLOR: Color = Color(0.95, 0.75, 0.25)
const HURT_COLOR: Color = Color(1.0, 0.35, 0.3)

var body_radius: float = 0.0
## True while the hero is in i-frames after a hit (drawn red).
var hurt: bool = false:
	set(value):
		if value != hurt:
			hurt = value
			queue_redraw()

## Squash/stretch of the drawn body (7.3); the collider never changes.
var squash: Vector2 = Vector2.ONE:
	set(value):
		if value != squash:
			squash = value
			queue_redraw()

var _hurtbox: Area2D


func setup(hero: HeroData) -> void:
	body_radius = hero.body_radius_px
	collision_layer = 1 << (COLLISION_LAYER_PLAYER - 1)
	collision_mask = 0
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = body_radius
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = shape
	add_child(collider)
	# Hurtbox: one Area2D that sees enemies, so contact is one query per frame, not 150.
	_hurtbox = Area2D.new()
	_hurtbox.collision_layer = 0
	_hurtbox.collision_mask = 1 << (COLLISION_LAYER_ENEMY - 1)
	_hurtbox.monitorable = false
	var hurt_shape: CollisionShape2D = CollisionShape2D.new()
	hurt_shape.shape = shape
	_hurtbox.add_child(hurt_shape)
	add_child(_hurtbox)
	queue_redraw()


func move(input: Vector2, speed: float, delta: float, arena: Rect2, frozen: bool) -> void:
	var bounds: Rect2 = PlayerMotion.walkable(arena, body_radius)
	global_position = PlayerMotion.step(global_position, input, speed, delta, bounds, frozen)


## Highest contact damage among enemies touching the hero, or 0.
func contact_damage() -> float:
	var best: float = 0.0
	for area: Area2D in _hurtbox.get_overlapping_areas():
		var enemy: EnemyController = area as EnemyController
		if enemy != null and enemy.hp > 0.0:
			best = maxf(best, enemy.stats.contact_damage)
	return best


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0.0, squash)
	draw_circle(Vector2.ZERO, body_radius, HURT_COLOR if hurt else COLOR)
