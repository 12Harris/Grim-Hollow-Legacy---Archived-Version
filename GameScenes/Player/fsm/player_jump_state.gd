extends PlayerState

## Player jumps: sets jump velocity upon initiation,
## remains controllable while in the air, and transitions into a falling state during the downward phase of the jump.

const JUMP_DELAY_IDLE = 0.4
var jump_delay := JUMP_DELAY_IDLE

var jump_timer := 0.0
var launched := false

func enter(node: Node) -> void:
	super.enter(node)
	jump_timer = 0.0
	launched = false

func update(delta: float) -> void:

	if not launched:
		player.velocity.x = 0
		player.velocity.z = 0
		jump_timer += delta
		if jump_timer >= jump_delay:
			player.velocity.y = player.JUMP_VELOCITY
			launched = true
		return
	move_horizontal(delta)
	apply_gravity(delta)
	if player.velocity.y <= 0.0:
		if player.is_on_floor():
			switch_to(ground_state(), delta)
		else:
			switch_to(PlayerController.STATE_FALL, delta)

func on_state_changed(old_state_name:String, new_state_name: String) -> void:
	if old_state_name ==PlayerController.STATE_WALK and new_state_name == PlayerController.STATE_JUMP:
		if player.velocity.length() < player.SPEED+0.1:
			jump_delay=0.4
		else:
			jump_delay=0.1
	elif old_state_name ==PlayerController.STATE_IDLE and new_state_name == PlayerController.STATE_JUMP:
		jump_delay=0.4
	elif old_state_name ==PlayerController.STATE_FALL and new_state_name == PlayerController.STATE_JUMP:
		jump_delay=0.01
