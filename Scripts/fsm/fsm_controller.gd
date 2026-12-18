## Generic finite state machine (FSM) controller.
##
## Add `ReusableFSMState` instances as direct children of this node, naming
## each child after the state it represents. Drive the FSM by calling
## `tick(delta)` every frame (from `_process` or `_physics_process`), and
## switch states with `change_state("StateName")`.
extends Node
class_name ReusableFSMController

## Emitted right after the active state changes.
signal state_changed(previous_state_name: String, new_state_name: String)

var current_state: ReusableFSMState = null
var current_state_name: String = ""

## Advances the current state by [param delta] seconds. No-op if no state
## is active yet.
func tick(delta: float) -> void:
	if current_state:
		current_state.update(delta)

## Switches to the child state node named [param state_name].
## [param owner] is passed to the new state's `enter()`; defaults to this
## controller's parent, which is the common case (FSM attached to the
## entity it controls).
func change_state(state_name: String, owner: Node = null) -> void:
	if not has_node(state_name):
		push_error("ReusableFSMController: no state named '%s' found under %s" % [state_name, get_path()])
		return

	var previous_state_name := current_state_name

	if current_state:
		current_state.exit()

	current_state = get_node(state_name)
	current_state_name = state_name
	current_state.enter(owner if owner != null else get_parent())
	state_changed.emit(previous_state_name, state_name)

## Returns true if the named state is the currently active one.
func is_in_state(state_name: String) -> bool:
	return current_state_name == state_name
