class_name PlayerCamera
extends Camera3D

## The third person player camera

const CAMERA_FOLLOW_SPEED: float = 6.0

var camera_target: Node3D
var player_instance:PlayerController

func _ready() -> void:
	player_instance = G_GameManager._playerInstance
	camera_target = player_instance.camera_target
	G_Events.on_scene_swapping.connect(on_scene_swapping)
	G_Events.level_changed.connect(on_level_changed)
	
func _process(delta: float) -> void:
	var camera_offset := camera_target.global_position-player_instance.global_position
	var target_pos = global_position.lerp(player_instance.global_position+camera_offset.rotated(Vector3.UP,camera_target.rotation.y) , delta * CAMERA_FOLLOW_SPEED)
	rotation_degrees.x = camera_target.rotation_degrees.x
	rotation_degrees.y = camera_target.rotation_degrees.y
	global_position = target_pos

func on_scene_swapping(old_scene_path, new_scene_path):
	set_active(false)
	
func on_level_changed(new_level:Enums.Level):
	player_instance = G_GameManager._playerInstance
	camera_target = player_instance.camera_target
	set_active(true)
	
func set_active(active: bool) -> void:
	set_process(active)
	set_process_unhandled_input(active)
