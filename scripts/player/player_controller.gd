class_name PlayerController
extends CharacterBody2D
## Hero (roadmap 3.2, art P1 step 3). Moves by PlayerMotion; knows nothing about input or UI: the
## Run scene passes it the joystick output each physics frame. Drawn by the approved animation
## set (HeroAnim picks the clip); without sprite frames it draws the graybox circle.

const COLLISION_LAYER_PLAYER: int = 2
const COLLISION_LAYER_ENEMY: int = 3
const COLOR: Color = Color(0.95, 0.75, 0.25)
const HURT_COLOR: Color = Color(1.0, 0.35, 0.3)
## Sprite tint while in i-frames after a hit.
const HURT_MODULATE: Color = Color(1.0, 0.75, 0.7)
## Stand-in lantern flare colour (bible Flame Orange).
const FLARE_COLOR: Color = Color(0.949, 0.545, 0.208, 0.55)
## Horizontal input below this keeps the current facing.
const FACING_DEADZONE: float = 0.1

var body_radius: float = 0.0
## True while the hero is in i-frames after a hit (drawn red).
var hurt: bool = false:
	set(value):
		if value != hurt:
			hurt = value
			if _sprite != null:
				_sprite.modulate = HURT_MODULATE if hurt else Color.WHITE
			queue_redraw()

## Squash/stretch of the drawn body (7.3); the collider never changes.
var squash: Vector2 = Vector2.ONE:
	set(value):
		if value != squash:
			squash = value
			if _sprite != null:
				_sprite.scale = Vector2.ONE * _hero.sprite_scale * squash
			queue_redraw()

var _hurtbox: Area2D
var _hero: HeroData
var _sprite: AnimatedSprite2D
var _anim_finished: bool = false
var _request: StringName = &""
var _flare_left_s: float = 0.0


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
	_hero = hero
	if hero.sprite_frames != null:
		_sprite = AnimatedSprite2D.new()
		_sprite.sprite_frames = hero.sprite_frames
		_sprite.offset = hero.sprite_offset_px
		_sprite.scale = Vector2.ONE * hero.sprite_scale
		_sprite.animation_finished.connect(func() -> void: _anim_finished = true)
		add_child(_sprite)
		_sprite.play(HeroAnim.IDLE)
	queue_redraw()


## Ask for a one-shot animation (HeroAnim.ATTACK, HIT or DEATH); applied on the next move().
func play(anim: StringName) -> void:
	if anim == HeroAnim.DEATH and _sprite != null:
		# Final: the Run stops calling move() once the hero dies, so start it now.
		_anim_finished = false
		_sprite.play(HeroAnim.DEATH)
	elif HeroAnim.priority(anim) >= HeroAnim.priority(_request):
		_request = anim


## Current animation name, or &"" without sprite frames.
func animation() -> StringName:
	return _sprite.animation if _sprite != null else &""


func move(input: Vector2, speed: float, delta: float, arena: Rect2, frozen: bool) -> void:
	var bounds: Rect2 = PlayerMotion.walkable(arena, body_radius)
	global_position = PlayerMotion.step(global_position, input, speed, delta, bounds, frozen)
	_animate(input, delta, frozen)


func _animate(input: Vector2, delta: float, frozen: bool) -> void:
	if _flare_left_s > 0.0:
		_flare_left_s = maxf(0.0, _flare_left_s - delta)
		queue_redraw()
	if _sprite == null:
		return
	var moving: bool = input != Vector2.ZERO and not frozen
	if absf(input.x) > FACING_DEADZONE and not frozen:
		_sprite.flip_h = input.x < 0.0
		_sprite.offset = EnemyController.mirrored(_hero.sprite_offset_px, _sprite.flip_h)
	var anim: StringName = HeroAnim.next(_sprite.animation, _anim_finished, _request, moving)
	_request = &""
	if anim != _sprite.animation:
		_anim_finished = false
		_sprite.play(anim)
		if anim == HeroAnim.ATTACK:  # flare only when the attack clip actually plays
			_flare_left_s = _hero.flare_s
			queue_redraw()


## Highest contact damage among enemies touching the hero, or 0.
func contact_damage() -> float:
	var best: float = 0.0
	for area: Area2D in _hurtbox.get_overlapping_areas():
		var enemy: EnemyController = area as EnemyController
		if enemy != null and enemy.hp > 0.0:
			best = maxf(best, enemy.stats.contact_damage)
	return best


func _draw() -> void:
	if _sprite == null:
		draw_set_transform(Vector2.ZERO, 0.0, squash)
		draw_circle(Vector2.ZERO, body_radius, HURT_COLOR if hurt else COLOR)
	if _flare_left_s > 0.0 and _hero.flare_s > 0.0:
		var side: float = -1.0 if _sprite != null and _sprite.flip_h else 1.0
		var at: Vector2 = Vector2(_hero.flare_offset_px.x * side, _hero.flare_offset_px.y)
		var color: Color = FLARE_COLOR
		color.a *= _flare_left_s / _hero.flare_s
		draw_circle(at, _hero.flare_radius_px, color)
