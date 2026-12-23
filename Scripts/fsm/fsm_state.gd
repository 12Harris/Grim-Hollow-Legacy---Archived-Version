## Base class for a single state in a finite state machine (FSM).
##
## Subclass this and override `enter`, `exit`, and `update` to implement
## state-specific behavior. Attach state script instances as children of a
## `ReusableFSMController` node, using the child node's name as the state's
## identifier.
extends Node
class_name ReusableFSMState

## The object that owns this state machine (e.g. a character or enemy).
## Set automatically when the state is entered.
var owner_node: Node = null

## Called once when this state becomes active.
## [param node] is the object that owns the FSM (passed in by the controller).
func enter(node: Node) -> void:
	owner_node = node

## Called once when this state stops being active.
func exit() -> void:
	pass

## Called every tick while this state is active.
## [param delta] is the elapsed time since the last tick.
func update(_delta: float) -> void:
	pass
