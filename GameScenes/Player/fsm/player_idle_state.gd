extends PlayerState

## Player stands still: slows down and transitions as soon as there is user input, a turn,
## a jump, or a fall.

func update(delta: float) -> void:
	if handle_ground_transitions(delta):
		return
	if animator.is_landing():
		decelerate()   # otherwise player cotinues to slide
		return
	if player.move_vector != Vector2.ZERO:
		switch_to(PlayerController.STATE_WALK, delta)
		return
	if player.player_rotating:
		switch_to(PlayerController.STATE_TURN, delta)
		return

	decelerate()
