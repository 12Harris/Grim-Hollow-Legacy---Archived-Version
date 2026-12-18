class_name SceneManager
extends Node

## Autoload for managing scenes

const EXIT_PREFIX := "Exit_"
## Which scene is loaded when the player enters an exit.
const SCENE_BY_EXIT: Dictionary[String, String] = {
	"Exit_Forge": "res://GameScenes/forge.tscn",
	"Exit_Main": "res://GameScenes/test_scene.tscn",
}

var game_scenes: Array[Node] = []
var current_scene: Node = null
var scene_transition_completed := true

signal on_current_scene_loaded();


## Exit -> Name of the exit in the target scene where the player reappears.
var scene_exits: Dictionary[String, String] = {
	"Exit_Forge": "Exit_Main",
	"Exit_Main": "Exit_Forge",
}

func register_scene(scene: Node) -> void:
	game_scenes.append(scene)


func set_current_scene(scene: Node) -> void:
	current_scene = scene
	if not game_scenes.has(scene):
		for child in current_scene.get_children():
			if child.name.begins_with(EXIT_PREFIX):
				var area := child.get_node(^"Area3D") as Area3D
				area.body_entered.connect(_on_exit_body_entered.bind(String(child.name)))
		register_scene(scene)

func _on_exit_body_entered(_body: Node3D, exit: String) -> void:
	if scene_transition_completed:
		on_scene_exited(exit)

func on_scene_exited(exit: String) -> void:
	#await get_tree().create_timer(.25).timeout
	scene_transition_completed = false
	if SCENE_BY_EXIT.has(exit):
		await load_scene(SCENE_BY_EXIT[exit])
	var target_exit := current_scene.get_node(scene_exits[exit]) as Node3D
	G_GameManager.set_player_spawn(target_exit.global_position)
	G_GameManager.set_player_spawn_position()
	await get_tree().create_timer(0.1).timeout
	scene_transition_completed = true
	on_current_scene_loaded.emit()


func load_scene(scenePath: String, isSavedScene:bool = false) -> void:
	scene_transition_completed = isSavedScene
	G_PlayerProgressionSystem.pause_progression = true
	get_tree().change_scene_to_file(scenePath)
	await get_tree().scene_changed
	await get_tree().physics_frame
	await get_tree().physics_frame
	set_current_scene(get_tree().current_scene)
	G_PlayerProgressionSystem.pause_progression = false
