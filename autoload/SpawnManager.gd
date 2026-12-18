extends Node

## Handles spawning the player for the current scene

const PLAYER_SCENE: PackedScene = preload("res://GameScenes/Player/Player.tscn")
const spawnLoc_name: String = "PlayerSpawnPosition"

var playerSpawnPos: Node3D
var _playerPrefab: PackedScene = PLAYER_SCENE
var _playerInstance: CharacterBody3D


func spawn_player() -> PlayerController:
	if _playerPrefab == null:
		push_error("Player Prefab is missing from the Inspector!")
		return null

	var player := _playerPrefab.instantiate() as PlayerController
	_playerInstance = player

	var spawnNode := get_player_spawn()
	if spawnNode == null:
		push_error("PlayerSpawnPosition node is not setup in root tree of scene")
		return null

	player.global_position = spawnNode.global_position
	return player


func get_player_spawn() -> Node3D:
	playerSpawnPos = get_tree().current_scene.get_node(spawnLoc_name) as Node3D
	return playerSpawnPos
