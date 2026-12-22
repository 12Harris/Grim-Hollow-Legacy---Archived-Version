class_name PlayerController
extends CharacterBody3D

## The player controller attached to the player

@export var SPEED: float = 3.0
@export var JUMP_VELOCITY: float = 6.0
@export var SPRINT_SPEED: float = 8.0
@export var TURN_RATE: int = 12

@export var mouse_sensitivity: float = 0.003
@export var camera_target: Node3D
@export var Body: Node3D
@export var Collision: Node3D
@onready var pivot: Node3D = $Pivot
@onready var animator:=$PlayerAnimator
const min_pitch: float = -89.0
const max_pitch: float = 89.0

const SCREEN_RIGHT_BORDER_X: float = 1151.0
const BORDER_TURN_STEP: float = 5.0
## The duration (in seconds) for which the rotation must remain unchanged before "stopped rotating" is reported.
const ROTATION_STOP_DELAY: float = 0.15

## Names of the state nodes under "FSM Controller" (also keys in PlayerAnimator.ANIM_BY_STATE).
const STATE_IDLE := &"PlayerIdleState"
const STATE_WALK := &"PlayerWalkState"
const STATE_TURN := &"PlayerTurnState"
const STATE_JUMP := &"PlayerJumpState"
const STATE_FALL := &"PlayerFallState"
const STATE_ATTACK := &"PlayerAttackState"
const COYOTE_TIME: float = .15

var coyote_timer: float = 0.0
var player_camera: PlayerCamera

## The player's FSM; the movement itself is contained within the states (GameScenes/Player/fsm).
@export var state_machine: ReusableFSMController

signal player_started_moving
signal player_stopped_moving
signal player_started_rotating
signal player_stopped_rotating

var player_rotating: bool = false
var _last_rotation := Vector3.ZERO
var _time_since_rotation_change := 0.0
var move_vector: Vector2 = Vector2.ZERO
var move_direction: Vector3 = Vector3.ZERO
var player_interaction: PlayerInteraction
var _yaw := 0.0
var _pitch := 0.0

var oldPosition:Vector3 = Vector3.ZERO
var deltaPosition:Vector3 = Vector3.ZERO

#character progression
var level:=1
var total_xp:=0.0
var min_xp:=0.0
@onready var _stat_controller:=$StatController
@onready var _weapon_controller:=$WeaponController
@onready var skill_tree:=$SkillTree

var attacking := false
func _ready() -> void:
	_last_rotation = rotation
	player_interaction = PlayerInteraction.new()
	from_dict(G_GameState.playerData)
	if state_machine == null:
		push_error("PlayerController: state_machine ist nicht gesetzt")
		return
	state_machine.change_state(STATE_IDLE, self)
	_yaw = camera_target.rotation.y
	_pitch = camera_target.rotation.x
	G_Events.on_scene_swapping.connect(on_scene_swapping)
	G_Events.level_changed.connect(on_level_changed)


func _unhandled_input(event: InputEvent) -> void:
	var motion := event as InputEventMouseMotion
	if motion == null:
		return

	_yaw -= motion.relative.x * mouse_sensitivity
	_pitch -= motion.relative.y * mouse_sensitivity
	_apply_camera_rotation()
	_notify_rotation_started()

func _apply_camera_rotation() -> void:
	_pitch = clampf(_pitch, deg_to_rad(min_pitch), deg_to_rad(max_pitch))
	camera_target.rotation = Vector3(_pitch, _yaw, 0.0)  # Z (Rollen) immer 0

func _process(delta: float) -> void:
	_apply_gamepad_look(delta)

	if G_InputManager.is_using_gamepad():
		return

	var mouse_x := get_viewport().get_mouse_position().x
	var mouse_reached_screen_border := false

	if mouse_x >= SCREEN_RIGHT_BORDER_X:
		mouse_reached_screen_border = true
		_yaw -= BORDER_TURN_STEP * mouse_sensitivity
	elif mouse_x <= 0:
		mouse_reached_screen_border = true
		_yaw += BORDER_TURN_STEP * mouse_sensitivity
		
	var c := get_viewport().gui_get_hovered_control()
	if c: print("hovered: ", c.get_path())

	if mouse_reached_screen_border:
		_apply_camera_rotation()
		_notify_rotation_started()
	
	

func _physics_process(delta: float) -> void:
	
	if is_on_floor():
		coyote_timer = COYOTE_TIME
	else:
		coyote_timer = maxf(coyote_timer - delta, 0.0)
		
	_update_rotation_state(delta)

	## Remember previous input: Camera reacts only to changes in the direction of movement.
	var old_move_vector := move_vector

	## Read input once per frame and map it to the ground plane (X/Z).
	## Both keyboard and gamepad input are handled via G_InputManager.
	move_vector = G_InputManager.get_move_vector()
	## Use only the camera's yaw, so that looking up or down does not affect movement.
	var cam_yaw := camera_target.global_rotation.y
	move_direction = (Basis(Vector3.UP, cam_yaw) * Vector3(move_vector.x, 0, move_vector.y)).normalized()

	## The active state handles gravity, jumping, running, and slowing down.	if state_machine:
	state_machine.tick(delta)

	move_and_slide()

	
# TODO(Gamepad): The analog stick's direction changes almost every frame, causing
	# player_started_moving to fire very frequently. Consider reporting only when a
	# minimum threshold of change is reached.
	# Player starts/stops moving (currently used for the delayed camera in GameManager).
	if old_move_vector.normalized() != move_vector.normalized():
		if move_vector.length() > 0.01:
			player_started_moving.emit()
		else:
			player_stopped_moving.emit()
	
	self.deltaPosition = self.global_position-oldPosition
	oldPosition = self.global_position

## Rotate the camera using the right stick (the equivalent of using the mouse in _unhandled_input).
func _apply_gamepad_look(_delta: float) -> void:
	var look: Vector2 = G_InputManager.get_look_vector()
	if look == Vector2.ZERO:
		return
		
	_yaw -= look.x * _delta
	_pitch -= look.y * _delta
	_apply_camera_rotation()
	_notify_rotation_started()


## Reports "stopped rotating" if the rotation has not changed for a duration of ROTATION_STOP_DELAY.
func _update_rotation_state(delta: float) -> void:
	var rotation_diff := (rotation - _last_rotation).length()
	if rotation_diff > 0.001:
		_time_since_rotation_change = 0.0
		_last_rotation = rotation
	else:
		_time_since_rotation_change += delta
		if player_rotating and _time_since_rotation_change >= ROTATION_STOP_DELAY:
			player_stopped_rotating.emit()
			player_rotating = false


## Reports "player is turning" exactly once, until "stopped turning" has been reported.
func _notify_rotation_started() -> void:
	if not player_rotating:
		player_started_rotating.emit()
		player_rotating = true

func from_dict(d: Dictionary) -> void:
	var p: Array = d.get("Position", [])
	if p.size() == 3:
		global_position = Vector3(p[0], p[1], p[2])
	
func to_dict() -> Dictionary:
	var p := global_position
	return {"Position": [p.x, p.y, p.z]}

func can_coyote_jump() -> bool:
	return coyote_timer > 0.0

func set_active(active: bool) -> void:
	set_process(active)
	set_process_unhandled_input(active)
	
func on_scene_swapping(old_scene_path, new_scene_path):
	set_active(false)


## Re-enable mouse look / border turning once the new scene is loaded
## (mirrors PlayerCamera.on_level_changed).
func on_level_changed(_new_level: Enums.Level) -> void:
	set_active(true)
	
func gain_experience(xp:float):
	total_xp += xp
	while total_xp >= _stat_controller.xp_required(level):
		print("player leveled up")
		min_xp = _stat_controller.xp_required(level)
		level += 1
		G_Events.character_leveled_up.emit(level)
	G_UI.update_player_progress(level,total_xp, min_xp,_stat_controller.xp_required(level))

func attempt_attack():
	if _weapon_controller.weapon_entered_enemy:
		attacking = true
		return true
	return false
	
