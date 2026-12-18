class_name PlayerCamera
extends Camera3D

## The third person player camera

var camera_target: Node3D

func set_camera_target(target: Node3D) -> void:
	camera_target = target
