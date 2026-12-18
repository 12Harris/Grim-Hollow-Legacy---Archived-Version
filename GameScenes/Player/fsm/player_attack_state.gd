extends PlayerState

## Player attacks: remains stationary (gravity continues to apply).
## The state is exited via the PlayerAnimator once the attack animation has finished.
## Safety net: if no attack animation exists (yet), the state ends after MAX_DURATION,
## ensuring the player does not get stuck in the attack state.

const MAX_DURATION := 2.0

var _elapsed := 0.0


func enter(node: Node) -> void:
	super.enter(node)
	_elapsed = 0.0
	# TODO(Gamepad): Feedback, e.g. G_InputManager.rumble(...)


func update(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= MAX_DURATION:
		switch_to(ground_state(), delta)
		return
	apply_gravity(delta)
	decelerate()
