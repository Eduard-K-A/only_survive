class_name TutorialModel
extends RefCounted
## First-run tutorial (roadmap 6.5): MOVE -> COLLECT -> PICK -> DONE, advanced by what the player
## actually does, never by reading. Steps done out of order still count, so a player who picks up
## a gem before moving a full second skips straight past COLLECT.

signal finished

enum Step { MOVE, COLLECT, PICK, DONE }

const HINT_KEYS: Dictionary[Step, String] = {
	Step.MOVE: "UI_TUT_MOVE",
	Step.COLLECT: "UI_TUT_COLLECT",
	Step.PICK: "UI_TUT_PICK",
}

var step: Step = Step.MOVE

var _move_needed_s: float
var _spawn_mult: float
var _moved_s: float = 0.0
var _moved: bool = false
var _collected: bool = false
var _picked: bool = false


func _init(config: BalanceConfig, already_done: bool) -> void:
	_move_needed_s = config.tutorial_move_s
	_spawn_mult = config.tutorial_spawn_interval_mult
	if already_done:
		step = Step.DONE


func is_active() -> bool:
	return step != Step.DONE


func tick_move(delta: float, moving: bool) -> void:
	if not is_active() or _moved or not moving:
		return
	_moved_s += delta
	if _moved_s >= _move_needed_s:
		_moved = true
		_advance()


func on_xp_collected() -> void:
	if is_active() and not _collected:
		_collected = true
		_advance()


func on_upgrade_picked() -> void:
	if is_active() and not _picked:
		_picked = true
		_advance()


func skip() -> void:
	if is_active():
		step = Step.DONE
		finished.emit()


## Multiplies the spawn timer's progress: below 1 while the first gem is still to be collected.
func spawn_time_scale() -> float:
	if is_active() and not _collected:
		return 1.0 / maxf(_spawn_mult, 0.0001)
	return 1.0


func hint_key() -> String:
	return HINT_KEYS.get(step, "")


func _advance() -> void:
	if not _moved:
		step = Step.MOVE
	elif not _collected:
		step = Step.COLLECT
	elif not _picked:
		step = Step.PICK
	else:
		step = Step.DONE
		finished.emit()
