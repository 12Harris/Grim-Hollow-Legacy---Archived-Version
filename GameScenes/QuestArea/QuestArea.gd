class_name QuestArea
extends Area3D

## Trigger zone for quests: notifies the event bus when the player enters or leaves it.
## A MoveObjective with the same target_area is completed as a result.

@export var area_id: StringName


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	if body is PlayerController and not area_id.is_empty():
		G_Events.area_entered.emit(area_id)


func _on_body_exited(body: Node3D) -> void:
	if body is PlayerController and not area_id.is_empty():
		G_Events.area_exited.emit(area_id)
