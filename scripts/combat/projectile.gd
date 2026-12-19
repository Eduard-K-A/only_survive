class_name Projectile
extends Area2D
## One pooled player projectile (roadmap 3.3). Flies straight; damages enemies it overlaps until
## its pierce budget (ProjectileHits) or lifetime runs out.

const COLLISION_LAYER_PROJECTILE: int = 4
const COLLISION_LAYER_ENEMY: int = 3
const COLOR: Color = Color(1.0, 0.95, 0.6)

var damage: float = 0.0
## Seconds since launch (drives the flight loop).
var age_s: float = 0.0
## Hits this step, for hit effects.
var hits_this_step: int = 0

var _velocity: Vector2 = Vector2.ZERO
var _life_s: float = 0.0
var _hits: ProjectileHits = ProjectileHits.new()
var _shape: CircleShape2D = CircleShape2D.new()


func _init() -> void:
	collision_layer = 1 << (COLLISION_LAYER_PROJECTILE - 1)
	collision_mask = 1 << (COLLISION_LAYER_ENEMY - 1)
	monitorable = false
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = _shape
	add_child(collider)


func launch(
	at: Vector2, velocity: Vector2, lifetime_s: float, hit_damage: float, pierce: int, radius: float
) -> void:
	global_position = at
	_velocity = velocity
	age_s = 0.0
	_life_s = lifetime_s
	damage = hit_damage
	_hits.reset(pierce)
	_shape.radius = radius


## Moves and applies hits. Returns false when the projectile is done and should be released.
func step(delta: float) -> bool:
	hits_this_step = 0
	for area: Area2D in get_overlapping_areas():
		var enemy: EnemyController = area as EnemyController
		if enemy == null or enemy.hp <= 0.0:
			continue
		if _hits.try_hit(enemy.get_instance_id()):
			enemy.take_damage(damage)
			hits_this_step += 1
			if _hits.is_spent():
				return false
	global_position += _velocity * delta
	age_s += delta
	_life_s -= delta
	return _life_s > 0.0


func heading() -> float:
	return _velocity.angle()


func radius() -> float:
	return _shape.radius
