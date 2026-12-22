class_name PlayerProgressionSystem
extends Node

## Autoload for managin player progression

const QUESTS_NODE_NAME := ^"Quests"
const ROOT_QUEST_SUFFIX := "Rootquest"

var pause_progression := false

class PlayerProgressionParams:
	pass


## --- Cache of the "Quests" node in the current scene and its objective children -
var _quests_scene_id: int = 0
var _quests_node: Node = null
## Intentionally using Array[Node] instead of Array[BaseObjective]: a typed array in an Autoload holds a
## reference to the script, which triggers a leak warning upon exit (due to a cyclic script dependency).
var _objective_nodes: Array[Node] = []
var _objective_nodes_dirty := true


func _process(_delta: float) -> void:
	var player = G_GameManager._playerInstance
	if not is_instance_valid(player):
		return
	if pause_progression:
		return
	if G_SceneManager.current_scene.scene_file_path != G_GameManager.TITLE_SCENE_PATH:
		update_quests(player)


func update_quests(playerController: PlayerController) -> void:
	var scene: Node = G_SceneManager.current_scene
	if not is_instance_valid(scene):
		return

	if pause_progression:
		return

	var quests := _get_quests_node(scene)
	if quests == null:
		return

	if _objective_nodes_dirty:
		_objective_nodes.assign(quests.get_children())
		_objective_nodes_dirty = false

	var quest_progress := 0.0
	for objective_node in _objective_nodes:
		objective_node.calculate_progress(playerController)
		if objective_node.name.ends_with(ROOT_QUEST_SUFFIX):
			quest_progress = QuestManager.calculate_player_progression(objective_node.objectiveId)
			if G_DebugSystem.verbose_logging:
				print("qp: ", quest_progress)

## Retrieve the "Quests" node only once per scene, rather than every frame using get_node().
func _get_quests_node(scene: Node) -> Node:
	var scene_id := scene.get_instance_id()
	if scene_id != _quests_scene_id:
		_quests_scene_id = scene_id
		_quests_node = scene.get_node(QUESTS_NODE_NAME)
		_objective_nodes_dirty = true
		if _quests_node:
			## If objectives are added/removed at runtime, rebuild the list.
			_quests_node.child_order_changed.connect(_on_objective_nodes_changed)
	return _quests_node

func _on_objective_nodes_changed() -> void:
	_objective_nodes_dirty = true
