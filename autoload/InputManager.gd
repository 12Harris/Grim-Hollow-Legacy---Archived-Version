extends Node

# InputManager.gd — a centralized location that handles _input/_unhandled_input
#
# BASIC FRAMEWORK for gamepad support.
# Player-related code (Player_Controller, Player states) should only query inputs through this script. 
# The methods below serve as integration points; the signatures are in place, but the 
# gamepad-specific logic has been intentionally left out (see TODOs).
# As long as nothing is implemented, the game will continue to behave as it did previously 
# with keyboard/mouse controls.
# Mappings are defined under Input Actions (Project > Project Settings > Input Map).

signal object_clicked(object: Node)
## Should be sent when switching between keyboard/mouse and gamepad.
## Cursor2d already listens for this (hiding the mouse cursor when using a gamepad).
signal input_device_changed(device: Device)

enum Device { KEYBOARD_MOUSE, GAMEPAD }

const RAY_LENGTH := 1000.0

## --- Input-Actions (Names as in project.godot) ---
const ACTION_LEFT := &"l-side"
const ACTION_RIGHT := &"r-side"
const ACTION_FRONT := &"front"
const ACTION_BACK := &"back"
const ACTION_JUMP := &"jump"
const ACTION_SPRINT := &"sprint"
const ACTION_ATTACK := &"attack"
const ACTION_INTERACT := &"Interact"
const ACTION_LOOK_LEFT := &"look_left"
const ACTION_LOOK_RIGHT := &"look_right"
const ACTION_LOOK_UP := &"look_up"
const ACTION_LOOK_DOWN := &"look_down"

## Most recently used input device (set by _detect_device once that is implemented).
var current_device: Device = Device.KEYBOARD_MOUSE

## Created once and reused for every click (instead of being created anew for each click).
var _ray_query := PhysicsRayQueryParameters3D.new()

func _ready() -> void:
	_ray_query.collision_mask = 0xFFFFFFFF  ## check ALL layers temporarily, for debugging
	Input.joy_connection_changed.connect(_on_joy_connection_changed)

func _input(event: InputEvent) -> void:
	_detect_device(event)

func _unhandled_input(event: InputEvent) -> void:
	var mouse_event := event as InputEventMouseButton
	if mouse_event and mouse_event.button_index == MOUSE_BUTTON_LEFT and mouse_event.pressed:
		var result := raycast_from_mouse(mouse_event.position)
		if not result.is_empty():
			var collider: Node = result.collider
			print("clicked: " + collider.name)
			object_clicked.emit(collider)
		return

	## Interacting via key/gamepad: uses the same signal as a mouse click;
	## PlayerInteraction then searches for the interactable object associated with the provided node.
	if event.is_action_pressed(ACTION_INTERACT) and not event.is_echo():
		var target := find_nearest_interactable()
		if target != null:
			object_clicked.emit(target.get_parent())


# ---------------------------------------------------------------------------
## Queries for Player-Code
# ---------------------------------------------------------------------------

## Motion vector (x = right, y = back), length 0..1.
func get_move_vector() -> Vector2:
	return Input.get_vector(ACTION_LEFT, ACTION_RIGHT, ACTION_FRONT, ACTION_BACK, 0.01)

## Camera movement from the right stick (x = right, y = down).
## Queried by PlayerController._apply_gamepad_look().
func get_look_vector() -> Vector2:
	return Input.get_vector(ACTION_LOOK_LEFT, ACTION_LOOK_RIGHT, ACTION_LOOK_UP, ACTION_LOOK_DOWN, 0.15)


func is_jump_just_pressed() -> bool:
	return Input.is_action_just_pressed(ACTION_JUMP)


func is_sprint_pressed() -> bool:
	return Input.is_action_pressed(ACTION_SPRINT)


## This is checked in PlayerState.handle_ground_transitions() and triggers a transition to the attack state.
func is_attack_just_pressed() -> bool:
	# TODO(Gamepad): (Action "attack": F / RB / R2).
	return false


func is_using_gamepad() -> bool:
	return current_device == Device.GAMEPAD


## Vibration (e.g., when attacking or landing a hit).
func rumble(_weak: float, _strong: float, _duration: float = 0.2) -> void:
	# TODO(Gamepad): Input.start_joy_vibration() for connected gamepads
	pass


# ---------------------------------------------------------------------------
# Interaction
# ---------------------------------------------------------------------------

func raycast_from_mouse(mouse_pos: Vector2) -> Dictionary:
	var cam: Camera3D = G_GameManager._playerCamera
	var from := cam.project_ray_origin(mouse_pos)
	_ray_query.from = from
	_ray_query.to = from + cam.project_ray_normal(mouse_pos) * RAY_LENGTH
	var space_state := get_viewport().world_3d.direct_space_state  ## <- via viewport, not self
	return space_state.intersect_ray(_ray_query)


## Interactable that is to be interacted with via a key/gamepad (or null).
## All interactables are in the Interactable.GROUP group.

func find_nearest_interactable() -> Interactable:
	var player := G_GameManager._playerInstance
	if player == null:
		return null
	var nearest: Interactable = null
	var min_dist := INF
	for interactable: Interactable in get_tree().get_nodes_in_group(Interactable.GROUP):
		var dist := interactable.global_position.distance_to(player.global_position)
		if dist < interactable.interaction_distance and dist < min_dist:
			min_dist = dist
			nearest = interactable
	return nearest


# ---------------------------------------------------------------------------
## Device Recognition
# ---------------------------------------------------------------------------

## Called for every event.
func _detect_device(event: InputEvent) -> void:
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.3):
		_set_device(Device.GAMEPAD)
	elif event is InputEventKey or event is InputEventMouseButton or event is InputEventMouseMotion:
		_set_device(Device.KEYBOARD_MOUSE)

func _set_device(device: Device) -> void:
	if device == current_device:
		return
	current_device = device
	input_device_changed.emit(device)

func _on_joy_connection_changed(_device_id: int, connected: bool) -> void:
	if !connected and Input.get_connected_joypads().is_empty():
		_set_device(Device.KEYBOARD_MOUSE)
	
