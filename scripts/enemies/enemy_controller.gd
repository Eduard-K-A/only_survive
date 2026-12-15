class_name EnemyController
extends Area2D
## One pooled enemy (roadmap 3.4). Steers straight at its target, flashes when hit and, as an
## elite, draws a pulsing aura. Damage rules live in EnemyStats / PlayerHealth; this node only
## moves and reports death to its spawner. Types with sprite frames play move/hit clips on their
## own AnimatedSprite2D; the rest are drawn by EnemySpawner in one batch (7.2).

signal died(enemy: EnemyController)
## Every hit that lands, before the death check (damage numbers, 7.3).
signal damaged(enemy: EnemyController, amount: float)

const COLLISION_LAYER_ENEMY: int = 3
const COLORS: Dictionary[StringName, Color] = {
	&"chaser": Color(0.85, 0.3, 0.3),
	&"runner": Color(0.35, 0.8, 0.45),
	&"tank": Color(0.55, 0.4, 0.85),
}
const SHAPES: Dictionary[StringName, ShapeBatch.Shape] = {
	&"chaser": ShapeBatch.Shape.CIRCLE,
	&"runner": ShapeBatch.Shape.DIAMOND,
	&"tank": ShapeBatch.Shape.SQUARE,
}
const DEFAULT_COLOR: Color = Color(0.7, 0.7, 0.7)
const FLASH_COLOR: Color = Color(1.0, 1.0, 1.0)
const AURA_COLOR: Color = Color(1.0, 0.8, 0.2)
const AURA_WIDTH_PX: float = 6.0
const AURA_PULSE_HZ: float = 2.0
const AURA_PULSE_PX: float = 8.0
const ANIM_MOVE: StringName = &"move"
const ANIM_HIT: StringName = &"hit"
const ANIM_DEATH: StringName = &"death"

var stats: EnemyStats
var hp: float = 0.0

var _shape: CircleShape2D = CircleShape2D.new()
var _flash_s: float = 0.0
var _flash_left_s: float = 0.0
var _aura_phase: float = 0.0
var _sprite: AnimatedSprite2D = AnimatedSprite2D.new()


func _init() -> void:
	collision_layer = 1 << (COLLISION_LAYER_ENEMY - 1)
	collision_mask = 0
	monitoring = false
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = _shape
	add_child(collider)
	_sprite.visible = false
	_sprite.animation_finished.connect(_on_sprite_finished)
	add_child(_sprite)


func spawn(enemy_stats: EnemyStats, at: Vector2, hit_flash_s: float) -> void:
	stats = enemy_stats
	hp = enemy_stats.hp
	_flash_s = hit_flash_s
	_flash_left_s = 0.0
	_aura_phase = 0.0
	_shape.radius = enemy_stats.radius_px
	global_position = at
	_sprite.visible = has_sprite()
	if has_sprite():
		_sprite.sprite_frames = enemy_stats.sprite_frames
		_sprite.offset = enemy_stats.sprite_offset_px
		_sprite.scale = Vector2.ONE * enemy_stats.sprite_scale
		_face(false)
		_sprite.play(ANIM_MOVE)


func step(delta: float, target: Vector2) -> void:
	if has_sprite() and absf(target.x - global_position.x) > 1.0:
		_face(target.x < global_position.x)  # the art faces right
	global_position = global_position.move_toward(target, stats.speed * delta)
	_flash_left_s = maxf(0.0, _flash_left_s - delta)
	if stats.is_elite:
		_aura_phase = fmod(_aura_phase + delta * AURA_PULSE_HZ, 1.0)


## Returns true if this hit killed the enemy.
func take_damage(amount: float) -> bool:
	if hp <= 0.0:
		return false
	hp -= amount
	_flash_left_s = _flash_s
	damaged.emit(self, amount)
	if hp <= 0.0:
		died.emit(self)
		return true
	if has_sprite():
		_sprite.play(ANIM_HIT)
	return false


## True when this enemy type has an animation set (drawn by its own sprite, not the batch).
func has_sprite() -> bool:
	return stats != null and stats.sprite_frames != null


## Whether the sprite faces left (the corpse keeps the facing).
func facing_left() -> bool:
	return _sprite.flip_h


## Godot's flip_h mirrors the texture but not the offset, so mirror the offset too.
static func mirrored(offset_px: Vector2, left: bool) -> Vector2:
	return Vector2(-offset_px.x if left else offset_px.x, offset_px.y)


func _face(left: bool) -> void:
	_sprite.flip_h = left
	_sprite.offset = mirrored(stats.sprite_offset_px, left)


func _on_sprite_finished() -> void:
	if _sprite.animation == ANIM_HIT:
		_sprite.play(ANIM_MOVE)


## Body colour this frame: towards white while the hit flash runs (roadmap 3.4); `flash` < 1
## softens it (Reduced motion, 7.4).
func draw_color(flash: float = 1.0) -> Color:
	var base: Color = COLORS.get(stats.id, DEFAULT_COLOR)
	if _flash_left_s > 0.0:
		return base.lerp(FLASH_COLOR, flash)
	return base


## Shape per enemy type, so types differ by more than colour (colour-blind safety, 7.4).
func draw_shape() -> ShapeBatch.Shape:
	return SHAPES.get(stats.id, ShapeBatch.Shape.CIRCLE)


## 1 right after a hit, easing to 0 as the flash ends (squash on hit, 7.3).
func hit_pulse() -> float:
	if _flash_s <= 0.0:
		return 0.0
	return _flash_left_s / _flash_s


## Outer radius of the pulsing elite aura, or 0 for normal enemies.
func aura_radius() -> float:
	if not stats.is_elite:
		return 0.0
	return stats.radius_px + AURA_WIDTH_PX + AURA_PULSE_PX * (0.5 + 0.5 * sin(_aura_phase * TAU))
