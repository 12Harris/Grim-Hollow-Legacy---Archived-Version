class_name PlayerState
extends ReusableFSMState


## Common base for all player states.
## Contains the movement components required by multiple states
## (gravity, jumping, running, slowing down), so that they do not have to be duplicated in every state.

var player: PlayerController
const COYOTE_TIME := 0.2
var coyote_timer:=0.0
var ground_velocity:=Vector3.ZERO
var animator :PlayerAnimator

func enter(node: Node) -> void:
	super.enter(node)
	player = node as PlayerController
	if not player.state_machine.state_changed.is_connected(on_state_changed):
		player.state_machine.state_changed.connect(on_state_changed)
		animator = player.animator

## Switches to [param state_name] and executes the new state within the same frame,
## ensuring that no physics frame is lost during the transition.
func switch_to(state_name: StringName, delta: float) -> void:
	player.state_machine.change_state(state_name, player)
	player.state_machine.tick(delta)

## Appropriate base state for the current input.
func ground_state() -> StringName:
	if player.move_vector != Vector2.ZERO:
		return PlayerController.STATE_WALK
	if player.player_rotating:
		return PlayerController.STATE_TURN
	return PlayerController.STATE_IDLE

## For all ground states: Ground lost -> Falling, jump button -> Jumping, attack button -> Attacking.
## Inputs are received via G_InputManager, ensuring consistent behavior for both keyboard and gamepad.
## Returns true if a transition to another state has occurred.
func handle_ground_transitions(delta: float) -> bool:
	if not player.is_on_floor():
		switch_to(PlayerController.STATE_FALL, delta)
		return true
	if G_InputManager.is_jump_just_pressed():
		switch_to(PlayerController.STATE_JUMP, delta)
		return true
	if G_InputManager.is_attack_just_pressed():
		switch_to(PlayerController.STATE_ATTACK, delta)
		return true
	return false


func apply_gravity(delta: float) -> void:
	if not player.is_on_floor():
		player.velocity += player.get_gravity() * delta

func current_speed() -> float:
	if G_InputManager.is_sprint_pressed() and player.is_on_floor():
		return player.SPRINT_SPEED
	return player.SPEED

## Moving in the direction of input, including rotation of the body/collision (also used for aerial control).
func move_horizontal(delta: float, restrict_direction:bool=false) -> void:
	var direction := player.deltaPosition.normalized() if restrict_direction else player.move_direction
	if direction == Vector3.ZERO:
		print("zero dir")
		decelerate()
		return
	
	var s := current_speed() * player.move_vector.length()
	
	if restrict_direction:
		print("S: ", s)
	var target_angle := (-player.global_transform.basis.z).signed_angle_to(direction, Vector3.UP)
	var max_turn := player.TURN_RATE * delta
	player.Body.rotation.y = rotate_toward(player.Body.rotation.y, target_angle, max_turn)
	player.Collision.rotation.y = rotate_toward(player.Collision.rotation.y, target_angle, max_turn)

	player.velocity.x = direction.x * s
	player.velocity.z = direction.z * s

## Decelerate horizontally and smoothly to 0.
func decelerate() -> void:
	var deceleration := current_speed() / 8
	player.velocity.x = move_toward(player.velocity.x, 0, deceleration)
	player.velocity.z = move_toward(player.velocity.z, 0, deceleration)

func on_state_changed(old_state_name:String, new_state_name: String) -> void:
	pass
