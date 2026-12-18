class_name NPC
extends CharacterBody3D


## ID sent with G_Events.npc_talked (used by MoveObjective.target_npc for comparison).
@export var npc_id: StringName = &"NPC"
@export var quest_id: String
@export var objective_id: String

## Call this when the player speaks to the NPC.
func talk() -> void:
	G_Events.npc_talked.emit(npc_id)
