class_name EnemyController
extends Area2D
## One pooled enemy (roadmap 3.4). Steers straight at its target, flashes when hit and, as an
## elite, draws a pulsing aura. Damage rules live in EnemyStats / PlayerHealth; this node only
## moves and reports death to its spawner. Types with sprite frames play move/hit clips on their
## own AnimatedSprite2D; the rest are drawn by EnemySpawner in one batch (7.2). Types with a lunge
## (the Elite knight, D-078) stop, raise the spear, then dash in a straight line. The Boss
## (D-079) runs its BossBrain instead: telegraphed chain slam, horn charge and a phase-two roar.

signal died(enemy: EnemyController)
## Every hit that lands, before the death check (damage numbers, 7.3).
signal damaged(enemy: EnemyController, amount: float)
## The Boss's chain lands (D-079): everything within radius_px of `at` takes `damage`.
signal slammed(at: Vector2, radius_px: float, damage: float)

enum Lunge { CHASE, WINDUP, DASH }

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
const AURA_COLOR: Color = Color(0.6, 0.3, 1.0)  # elite purple (D-078, art bible accent)
const AURA_WIDTH_PX: float = 6.0
const AURA_PULSE_HZ: float = 2.0
const AURA_PULSE_PX: float = 8.0
const ANIM_MOVE: StringName = &"move"
const ANIM_HIT: StringName = &"hit"
const ANIM_DEATH: StringName = &"death"
const ANIM_TELEGRAPH: StringName = &"telegraph"
const ANIM_ATTACK: StringName = &"attack"
## Boss clip per BossBrain state (D-079); the Boss art faces right in every clip.
const BOSS_CLIPS: Dictionary[BossBrain.State, StringName] = {
	BossBrain.State.CHASE: &"move",
	BossBrain.State.SLAM_WINDUP: &"telegraph_slam",
	BossBrain.State.SLAM: &"slam",
	BossBrain.State.CHARGE_WINDUP: &"telegraph_charge",
	BossBrain.State.CHARGE: &"charge",
	BossBrain.State.ROAR: &"phase_change",
}
## Clips drawn facing left; every other clip faces right.
const LEFT_FACING_CLIPS: Array[StringName] = [ANIM_TELEGRAPH, ANIM_ATTACK]

var stats: EnemyStats
var hp: float = 0.0
## Set only while this enemy is the Boss.
var brain: BossBrain

var _shape: CircleShape2D = CircleShape2D.new()
var _flash_s: float = 0.0
var _flash_left_s: float = 0.0
var _aura_phase: float = 0.0
var _sprite: AnimatedSprite2D = AnimatedSprite2D.new()
var _left: bool = false
var _lunge: Lunge = Lunge.CHASE
var _lunge_left_s: float = 0.0
var _lunge_cooldown_left_s: float = 0.0
var _lunge_dir: Vector2 = Vector2.ZERO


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
	_lunge = Lunge.CHASE
	_lunge_left_s = 0.0
	_lunge_cooldown_left_s = 0.0
	_shape.radius = enemy_stats.radius_px
	brain = null
	if enemy_stats.boss != null:
		brain = BossBrain.new(enemy_stats.boss)
		brain.slammed.connect(
			func(at: Vector2, radius: float) -> void: slammed.emit(at, radius, stats.slam_damage)
		)
	global_position = at
	_sprite.visible = has_sprite()
	if has_sprite():
		_sprite.sprite_frames = enemy_stats.sprite_frames
		_sprite.offset = enemy_stats.sprite_offset_px
		_sprite.scale = Vector2.ONE * enemy_stats.sprite_scale
		_sprite.speed_scale = 1.0
		_play(ANIM_MOVE)
		_face(false)


func step(delta: float, target: Vector2) -> void:
	if brain != null:
		_step_boss(delta, target)
	elif not _step_lunge(delta, target):
		if has_sprite() and absf(target.x - global_position.x) > 1.0:
			_face(target.x < global_position.x)
		global_position = global_position.move_toward(target, stats.speed * delta)
	_flash_left_s = maxf(0.0, _flash_left_s - delta)
	if stats.is_elite:
		_aura_phase = fmod(_aura_phase + delta * AURA_PULSE_HZ, 1.0)


## Returns true if this hit killed the enemy.
func take_damage(amount: float) -> bool:
	if hp <= 0.0 or (brain != null and brain.is_invulnerable()):
		return false
	hp -= amount
	_flash_left_s = _flash_s
	damaged.emit(self, amount)
	if hp <= 0.0:
		died.emit(self)
		return true
	var busy: bool = _lunge != Lunge.CHASE or (brain != null and brain.is_attacking())
	if has_sprite() and not busy:  # a hit never cancels an attack read
		_play(ANIM_HIT)
	return false


## Contact damage right now: higher while dashing (D-078).
func contact_damage() -> float:
	if _lunge == Lunge.DASH:
		return stats.contact_damage * stats.lunge_damage_multiplier
	if brain != null and brain.state == BossBrain.State.CHARGE:
		return stats.charge_damage
	return stats.contact_damage


func lunge_state() -> Lunge:
	return _lunge


func _step_boss(delta: float, target: Vector2) -> void:
	var before: BossBrain.State = brain.state
	var move: Vector2 = brain.step(
		delta, global_position, target, hp / maxf(1.0, stats.hp), stats.speed
	)
	global_position += move
	if not has_sprite():
		return
	if brain.state != before:
		_play(BOSS_CLIPS[brain.state])
	match brain.state:
		BossBrain.State.CHASE:
			if absf(move.x) > 0.01:
				_face(move.x < 0.0)
		BossBrain.State.SLAM_WINDUP:
			_face(brain.aim.x < global_position.x)
		BossBrain.State.CHARGE_WINDUP, BossBrain.State.CHARGE:
			_face(brain.aim.x < 0.0)
	var walking: bool = _sprite.animation == ANIM_MOVE
	_sprite.speed_scale = stats.boss.walk_anim_speed if walking else 1.0


## Runs the lunge; returns true while it owns the movement (wind-up and dash).
func _step_lunge(delta: float, target: Vector2) -> bool:
	if stats.lunge_range_px <= 0.0:
		return false
	match _lunge:
		Lunge.CHASE:
			_lunge_cooldown_left_s = maxf(0.0, _lunge_cooldown_left_s - delta)
			var to_target: Vector2 = target - global_position
			if _lunge_cooldown_left_s > 0.0 or to_target.length() > stats.lunge_range_px:
				return false
			_lunge = Lunge.WINDUP
			_lunge_left_s = stats.lunge_windup_s
			_lunge_dir = to_target.normalized()  # aimed at the start of the wind-up, then locked
			if has_sprite():
				_play(ANIM_TELEGRAPH)
				_face(_lunge_dir.x < 0.0)
		Lunge.WINDUP:
			_lunge_left_s -= delta
			if _lunge_left_s <= 0.0:
				_lunge = Lunge.DASH
				_lunge_left_s = stats.lunge_duration_s
				if has_sprite():
					_play(ANIM_ATTACK)
		Lunge.DASH:
			global_position += _lunge_dir * stats.lunge_speed * delta
			_lunge_left_s -= delta
			if _lunge_left_s <= 0.0:
				_lunge = Lunge.CHASE
				_lunge_cooldown_left_s = stats.lunge_cooldown_s
				if has_sprite():
					_play(ANIM_MOVE)
	return true


## True when this enemy type has an animation set (drawn by its own sprite, not the batch).
func has_sprite() -> bool:
	return stats != null and stats.sprite_frames != null


## Whether the sprite faces left (the corpse keeps the facing).
func facing_left() -> bool:
	return _left


## Godot's flip_h mirrors the texture but not the offset, so mirror the offset too.
static func mirrored(offset_px: Vector2, left: bool) -> Vector2:
	return Vector2(-offset_px.x if left else offset_px.x, offset_px.y)


func _face(left: bool) -> void:
	_left = left
	var art_left: bool = _sprite.animation in LEFT_FACING_CLIPS
	var flip: bool = left != art_left
	_sprite.flip_h = flip
	_sprite.offset = mirrored(stats.sprite_offset_px, flip)


## Plays a clip and keeps the facing (clips drawn facing left need the opposite flip).
func _play(clip: StringName) -> void:
	_sprite.play(clip)
	_face(_left)


func _on_sprite_finished() -> void:
	if _sprite.animation == ANIM_HIT:
		_play(ANIM_MOVE)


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


## Progress 0..1 through the lunge wind-up, or -1 when not winding up (for the warning ring).
func lunge_windup_ratio() -> float:
	if _lunge != Lunge.WINDUP or stats.lunge_windup_s <= 0.0:
		return -1.0
	return 1.0 - _lunge_left_s / stats.lunge_windup_s
