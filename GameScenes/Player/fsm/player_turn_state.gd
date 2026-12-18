extends PlayerState

## The player stands and rotates (controlled via mouse or screen edge). The rotation itself
## is still handled by the PlayerController, since rotation is also possible while moving.

func update(delta: float) -> void:
	if handle_ground_transitions(delta):
		return
	if player.move_vector != Vector2.ZERO:
		switch_to(PlayerController.STATE_WALK, delta)
		return
	if not player.player_rotating:
		switch_to(PlayerController.STATE_IDLE, delta)
		return

	decelerate()
