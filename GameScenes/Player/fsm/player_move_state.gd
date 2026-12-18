extends PlayerState

## Player walks (or sprints while holding Shift). Returns to Idle or Turn state when no input is provided.

func update(delta: float) -> void:
	if handle_ground_transitions(delta):
		return
	if animator.is_landing():
		switch_to(PlayerController.STATE_IDLE, delta)
		return
	if player.move_vector == Vector2.ZERO:
		switch_to(ground_state(), delta)
		return
	if player.is_on_floor():
		move_horizontal(delta)
		ground_velocity = player.velocity
