class_name EnemyCorpse
extends AnimatedSprite2D
## A dead sprite enemy: plays its death clip where it fell, then fades out (pooled by
## EnemySpawner). Purely visual; the enemy itself is already recycled.

signal done

var _fade_s: float = 0.0
var _tween: Tween


func _init() -> void:
	animation_finished.connect(_on_finished)


func start(s: EnemyStats, at: Vector2, face_left: bool) -> void:
	sprite_frames = s.sprite_frames
	offset = EnemyController.mirrored(s.sprite_offset_px, face_left)
	scale = Vector2.ONE * s.sprite_scale
	flip_h = face_left
	global_position = at
	modulate = Color.WHITE
	_fade_s = s.death_fade_s
	play(EnemyController.ANIM_DEATH)


func on_release() -> void:
	if _tween != null:
		_tween.kill()
	stop()


func _on_finished() -> void:
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 0.0, _fade_s)
	_tween.finished.connect(func() -> void: done.emit())
