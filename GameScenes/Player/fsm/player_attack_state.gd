extends PlayerState

## Player attacks: remains stationary (gravity continues to apply).
## The state is exited via the PlayerAnimator once the attack animation has finished.
## Safety net: if no attack animation exists (yet), the state ends after MAX_DURATION,
## ensuring the player does not get stuck in the attack state.

const MAX_DURATION := 2.0
const MIN_DURATION := 0.1
@export var BASE_XP_MULTIPLIER := 0.25
@export var BASE_XP:=10
var _elapsed := 0.0

func _ready() -> void:
	pass
	
func enter(node: Node) -> void:
	super.enter(node)
	_elapsed = 0.0
	print("player attack")
	if G_UI._any_menu_open():
		G_UI.hide_menus()
	# TODO(Gamepad): Feedback, e.g. G_InputManager.rumble(...)

func update(delta: float) -> void:
	_elapsed += delta
	# The OneShot turns active one frame after it is fired, so give it a moment
	# before checking whether the swing has finished.
	var swing_done = _elapsed > MIN_DURATION and not player.animator.is_attack_playing()
	if swing_done or _elapsed >= MAX_DURATION:
		player.attacking = false
		switch_to(ground_state(), delta)
		return
	
	if _elapsed > MAX_DURATION/2.0 and !player.attacking:		
		if player.attempt_attack():
			player._weapon_controller.apply_damage()
			var current_level_max_xp = player._stat_controller.xp_required(player.level)
			var delta_level_xp=0
			var xp_ratio = 0.0
			if player.level > 1:
				delta_level_xp = current_level_max_xp-player._stat_controller.xp_required(player.level-1)
				xp_ratio = (player.total_xp-player._stat_controller.xp_required(player.level-1))/delta_level_xp
			else:
				delta_level_xp = current_level_max_xp 
				xp_ratio = player.total_xp/delta_level_xp
			var xp_gain = BASE_XP *BASE_XP_MULTIPLIER if player.total_xp == 0 else BASE_XP *BASE_XP_MULTIPLIER + delta_level_xp *BASE_XP_MULTIPLIER *xp_ratio
			print("xp gain: ", xp_gain)
			player.gain_experience(xp_gain)
			#print("player leveled up")
			
	apply_gravity(delta)
	decelerate()
