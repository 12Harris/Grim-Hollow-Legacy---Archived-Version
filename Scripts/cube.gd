extends Node

## The Cube listens for G_Events.objective_completed and reacts when "its" objective is finished
## (previously, MoveObjective called the Cube directly via _associatedObject).
@export var quest_id: String
@export var objective_id: String

func _ready() -> void:
	G_Events.objective_completed.connect(_on_objective_completed)
	var label := get_node_or_null(^"Label3D")
	if label != null:
		if G_GameState.is_removed(label):
			label.queue_free()

func _on_objective_completed(completed_quest_id: String, completed_objective_id: String) -> void:
	if objective_id.is_empty():
		return
	var full_id := completed_quest_id
	if not completed_objective_id.is_empty():
		full_id += "/" + completed_objective_id
	if not (full_id.ends_with(objective_id) or full_id.ends_with(objective_id + ".tres")):
		return
	if not quest_id.is_empty() and not full_id.contains(quest_id):
		return
	report_visited()


func report_visited() -> void:
	var label := get_node_or_null(^"Label3D")
	if label != null:
		G_Util.deleteNode(label)
