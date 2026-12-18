extends PlayerState


## Player is falling (after a jump or from an edge). Lands -> appropriate ground state.

## How strong does the left stick affect movement while airborn
const AIR_CONTROL := .2

func update(delta: float) -> void:
	if G_InputManager.is_jump_just_pressed() and player.can_coyote_jump():
		switch_to(PlayerController.STATE_JUMP, delta)
		return
	apply_gravity(delta)
	var target := player.move_direction * current_speed()
	player.velocity.x = lerpf(player.velocity.x, target.x, AIR_CONTROL)
	player.velocity.z = lerpf(player.velocity.z, target.z, AIR_CONTROL)
	if player.is_on_floor():
		switch_to(ground_state(), delta)
