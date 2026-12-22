class_name NPC
extends CharacterBody3D


## ID sent with G_Events.npc_talked (used by MoveObjective.target_npc for comparison).
@export var npc_id: StringName = &"NPC"
@export var quest_id: String
@export var objective_id: String
@export var max_health := 1000
var health := max_health
@onready var healthBar:Sprite3D=get_node_or_null("HealthBar")
var subviewport:SubViewport
var progressBar:ProgressBar

func _ready() -> void:
	health = max_health
	if healthBar != null:
		subviewport = healthBar.get_node("SubViewport")
		progressBar = subviewport.get_node("ProgressBar")
		healthBar.texture = subviewport.get_texture()
		set_health(health, max_health)

## Call this when the player speaks to the NPC.
func talk() -> void:
	G_Events.npc_talked.emit(npc_id)

func drain_health(amount:float):
	health = maxf(health - amount, 0.0)
	set_health(health, max_health)

func reset_health():
	health = max_health
	set_health(health, max_health)

func set_health(current: float, maximum: float) -> void:
	if progressBar == null:
		return
	progressBar.min_value = 0
	progressBar.max_value = maximum
	progressBar.value = current
	# only the bar is hidden at 0 HP, not the whole NPC
	healthBar.visible = current > 0
	
