class_name PlayerAnimator
extends Node

## Handles animation state transitions for the player

@export var player: PlayerController
@export var anim_tree: AnimationTree

## State → Target in the tree's state machine
const TRAVEL_BY_STATE := {
	PlayerController.STATE_IDLE: &"Locomotion",
	PlayerController.STATE_WALK: &"Locomotion",
	PlayerController.STATE_TURN: &"Locomotion",
	PlayerController.STATE_JUMP: &"Jump",
	PlayerController.STATE_FALL: &"Fall",
	PlayerController.STATE_ATTACK: &"Attack",
}

const BLEND_PATH := &"parameters/AnimationNodeStateMachine/Locomotion/blend_position"
const PLAYBACK_PATH := &"parameters/AnimationNodeStateMachine/playback"
const JUMP_PLAYBACK_PATH := &"parameters/AnimationNodeStateMachine/Jump/playback"
const ONESHOT_PATH := &"parameters/OneShot/request"

var _playback: AnimationNodeStateMachinePlayback
var _jump_playback  : AnimationNodeStateMachinePlayback
var _blend := 0.0

func _ready() -> void:
	_playback = anim_tree.get(PLAYBACK_PATH)
	_jump_playback = anim_tree.get(JUMP_PLAYBACK_PATH)
	player.state_machine.state_changed.connect(on_state_changed)
	
## To be called by the FSM upon every state transition.
func on_state_changed(old_state_name:String, new_state_name: String) -> void:
	
	var current := _playback.get_current_node()
	print(current + "--" + new_state_name)
	if new_state_name == PlayerController.STATE_ATTACK:
		anim_tree.set(ONESHOT_PATH, AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
		return
	if current == TRAVEL_BY_STATE[PlayerController.STATE_FALL]:
		if new_state_name != PlayerController.STATE_JUMP:
			_playback.travel(&"Land")
		else:
			print("jump up fast ")	
			_playback.travel(&"Jump")
			_jump_playback.travel(&"Jumping Up_Run_mixamo_com")
	else:
		var target: StringName = TRAVEL_BY_STATE.get(new_state_name, &"Locomotion")
		_playback.travel(target)
		if target == &"Jump":
			if old_state_name == PlayerController.STATE_IDLE:
				_jump_playback.travel(&"Jumping_Start")
			elif old_state_name == PlayerController.STATE_WALK:
				if player.velocity.length() <= player.SPEED+0.1:
					_jump_playback.travel(&"Jumping_Start")
				else:
					_jump_playback.travel(&"Jumping Up_Run_mixamo_com")
					
func getCurrentStateLength() -> float:
	return _playback.get_current_length()
	
func getCurrentStatePlayPos() -> float:
	return _playback.get_current_play_position()
	
func _process(delta: float) -> void:
	var speed := Vector2(player.velocity.x, player.velocity.z).length()
	_blend = lerpf(_blend, speed, clampf(delta * 10.0, 0.0, 1.0))
	anim_tree.set(BLEND_PATH, _blend)
	#print(anim_tree.get_path(), "<=>", anim_tree.get(&"parameters/Locomotion/blend_position"))
	#print("vel: ", player.velocity, " | blend: ", _blend, " | tree: ", anim_tree.get(BLEND_PATH))

func is_attack_playing() -> bool:
	return anim_tree.get(&"parameters/OneShot/active")

func is_landing() -> bool:
	var n := _playback.get_current_node()
	var len := anim_tree.get_animation(&"Jumping/Land").length    
	return (n == &"Land" and getCurrentStatePlayPos() < len) or n == &"Fall"  
