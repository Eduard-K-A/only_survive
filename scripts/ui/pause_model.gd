class_name PauseModel
extends RefCounted
## Everything the pause overlay shows or does, without any nodes (roadmap 4.10).
##
## Opening freezes the run through RunStateMachine's pause flag, which is separate from the
## level-up flag (D-022), so pausing during a level-up and resuming returns to the same choices.
## Restart and Return to Camp ask first, then settle the run exactly like death (D-026) before
## the Run scene acts on run_exit_confirmed.

## Emitted once the run has been settled; `choice` is CONFIRM_RESTART or CONFIRM_RETURN.
signal run_exit_confirmed(choice: View)

enum View { CLOSED, MENU, CONFIRM_RESTART, CONFIRM_RETURN }

const SECONDS_PER_MINUTE: int = 60

var view: View = View.CLOSED
var summary: RunSummary

var _machine: RunStateMachine
## func(summary: RunSummary) -> Settlement.Result; Economy.settle_run in the game.
var _settle: Callable


func _init(machine: RunStateMachine, settle: Callable) -> void:
	_machine = machine
	_settle = settle


func open(run_summary: RunSummary) -> void:
	if view != View.CLOSED:
		return
	summary = run_summary
	view = View.MENU
	_machine.set_paused(true)
	EventBus.run_paused.emit(true)


func resume() -> void:
	if view == View.CLOSED:
		return
	view = View.CLOSED
	_machine.set_paused(false)
	EventBus.run_paused.emit(false)


func ask_restart() -> void:
	if view == View.MENU:
		view = View.CONFIRM_RESTART


func ask_return() -> void:
	if view == View.MENU:
		view = View.CONFIRM_RETURN


func cancel() -> void:
	if view == View.CONFIRM_RESTART or view == View.CONFIRM_RETURN:
		view = View.MENU


## Settles the run and ends it. Returns null if no confirmation was pending (e.g. a double tap).
## The run stays paused: it is over, and the Run scene leaves on run_exit_confirmed.
func confirm() -> Settlement.Result:
	if view != View.CONFIRM_RESTART and view != View.CONFIRM_RETURN:
		return null
	var choice: View = view
	view = View.CLOSED
	var result: Settlement.Result = _settle.call(summary) as Settlement.Result
	run_exit_confirmed.emit(choice)
	return result


## [label key, value text] pairs for the run summary, in display order.
func summary_rows() -> Array[Array]:
	return [
		["UI_WAVE", str(summary.wave_reached)],
		["UI_TIME", format_time(summary.survival_s)],
		["UI_KILLS", str(summary.kills)],
		["UI_COINS", str(summary.coins)],
		["UI_DIAMONDS", str(summary.diamonds)],
		["UI_ITEMS", str(summary.item_ids.size())],
	]


## Stacks per chosen upgrade, in the order each was first picked.
func upgrade_counts() -> Dictionary[StringName, int]:
	var counts: Dictionary[StringName, int] = {}
	for id: StringName in summary.upgrade_ids:
		counts[id] = counts.get(id, 0) + 1
	return counts


static func upgrade_name_key(id: StringName) -> String:
	return "UPG_%s_NAME" % String(id).to_upper()


@warning_ignore("integer_division")
static func format_time(seconds: int) -> String:
	return "%d:%02d" % [seconds / SECONDS_PER_MINUTE, seconds % SECONDS_PER_MINUTE]
