class_name GameManager
extends Node

## Game Manager autoload managing global game related tasks

const PLAYER_CAMERA_SCENE: PackedScene = preload("res://GameScenes/playerCamera/player_camera.tscn")

const CAMERA_FOLLOW_SPEED: float = 6.0
const CAMERA_ORBIT_DELAY: int = 3
const CAMERA_ARRIVE_DISTANCE: float = 0.001

var _playerInstance: PlayerController
var _playerCamera: PlayerCamera
var move_player_camera_z: bool = false
var move_player_camera_x: bool = false
var _initialized: bool = false
const CAMERA_DISTANCE: float = 4.0
var _smoothed_pivot: Vector3
var _pivot_initialized := false


func spawnPlayer() -> void:
	await get_tree().create_timer(0.1).timeout
	_playerInstance = SpawnManager.spawn_player()
	add_child(_playerInstance)
	_playerInstance.player_started_moving.connect(on_player_started_moving)
	_playerInstance.player_stopped_moving.connect(on_player_stopped_moving)
	_playerInstance.player_started_rotating.connect(on_player_started_rotating)
	_playerInstance.player_stopped_rotating.connect(on_player_stopped_rotating)

func register_playerCamera() -> void:
	_playerCamera = PLAYER_CAMERA_SCENE.instantiate()
	add_child(_playerCamera)

func initialize() -> void:
	await spawnPlayer()         
	register_playerCamera()
	_playerCamera.set_camera_target(_playerInstance.camera_target)

	var saved := G_GameState.savedScene
	if saved == "" or saved == get_tree().current_scene.scene_file_path:
		G_SceneManager.set_current_scene(get_tree().current_scene)
	else:
		await G_SceneManager.load_scene(saved, true)   
	_playerInstance.from_dict(G_GameState.playerData)   

func move_persistent_nodes_to_current_scene() -> void:
	place_persistent_node_in(_playerCamera, G_SceneManager.current_scene, null)
	place_persistent_node_in(_playerInstance, G_SceneManager.current_scene, null)

func on_game_scene_exit(_body: Node) -> void:
	pass

func _process(delta: float) -> void:
	if not _initialized:
		initialize()
		_initialized = true

	if _playerCamera == null:
		return
		
	var camera_target := _playerInstance.camera_target
	var camera_offset := camera_target.global_position-_playerInstance.global_position
	var cam_pos = _playerCamera.global_position.lerp(_playerInstance.global_position+camera_offset.rotated(Vector3.UP,camera_target.rotation.y) , delta * CAMERA_FOLLOW_SPEED)
	_playerCamera.rotation_degrees.x = camera_target.rotation_degrees.x
	_playerCamera.rotation_degrees.y = camera_target.rotation_degrees.y
	_playerCamera.global_position = cam_pos


func on_player_started_moving() -> void:
	pass

func on_player_stopped_moving() -> void:
	pass

func on_player_started_rotating() -> void:
	pass

func on_player_stopped_rotating() -> void:
	pass

func place_persistent_node_in(node: Node, level_root: Node, spawn_marker: Node3D) -> void:
	var parent := node.get_parent()
	if parent != null and parent != self:
		parent.remove_child(node)
	if parent != self:
		add_child(node)  ## ensure it's parked under GameManager between moves

	## now visually place it in the new level
	level_root.add_child.call_deferred(node)
	if spawn_marker != null:
		node.call_deferred(&"set_global_position", spawn_marker.global_position)

func set_player_spawn_position() -> void:
	_playerInstance.global_position = SpawnManager.get_player_spawn().global_position

func set_player_spawn(location: Vector3) -> void:
	SpawnManager.get_player_spawn().global_position = location

func get_all_children(node: Node, result: Array[Node] = []) -> Array[Node]:
	for child in node.get_children():
		result.append(child)
		get_all_children(child, result)
	return result
