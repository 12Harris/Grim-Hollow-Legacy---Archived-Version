class_name Interactable
extends Node3D

## Represents an interactable object

enum InteractionType { COLLECTABLE, SWITCHABLE, MOVABLE, NONE }

@export var interaction_type: InteractionType = InteractionType.NONE
@export var interaction_distance := 3.0
@onready var interaction_volume: Area3D = $InteractionVolume
static var current_interactable: Interactable

## Group of all interactables, allowing G_InputManager to find the next one via keyboard/gamepad
const GROUP := &"interactables"


func _ready() -> void:
	add_to_group(GROUP)


func interact(fromObject: Node) -> void:
	if current_interactable == null:
		return
	current_interactable = self
	print(self.name + " has been interacted with from " + fromObject.name)
	if interaction_type == InteractionType.COLLECTABLE:
		var parent := get_parent()
		print("PN: ", parent.name, " ", parent.get_class(), " ", parent.get_script())
		var item := parent as Item
		if item == null:
			push_warning("%s: Parent ist kein Item" % name)
			return
		item.collect()
