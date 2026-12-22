class_name MoveObjective extends BaseObjective

## MoveObjective represents an objective that will be completet upon moving to it

## The path to the world exploration dimensions node for the current scene
const EXPLORATION_SHAPE_PATH := ^"WorldExplorationExtents/CollisionShape3D"

## The world exploration dimensions (unique for every scene)
var _exploration_shape: BoxShape3D = null

## Id of the quest-area (Kind-Node) that will complete this objective upon entering (G_Events.area_entered).
@export var target_area: StringName

## QuestManager completes this objective as soon as G_Events.npc_talked is sent with thid ID
@export var target_npc: StringName

### Implement interaction code here
func calculate_progress(playerController: PlayerController) -> void:
	
	if obj == null:
		return
		
	if obj.completed and obj.completable:
		return

	if not obj.master_enable or not obj.enabled:
		return

	var player_xz_pos := playerController.global_position
	player_xz_pos.y = 0

	var objective_distance := player_xz_pos.distance_to(self.global_position)  # Node ist im Szenenbaum ein Node3D

	if QuestManager.is_player_in_area(target_area):
		if not obj.completed:
			obj.player_progression = 100
			obj.completed = true
			_report_completed()
	else:
		obj.completed = false
		var world_exploration_extents := _get_exploration_shape().size
		obj.player_progression = 100 - (objective_distance / world_exploration_extents.x * world_exploration_extents.z)


## Completes this objective immediately (via the Event-Bus: area_entered / npc_talked).
func complete() -> void:
	if obj == null:
		return
		
	if obj.completed:
		return
	if not obj.master_enable or not obj.enabled:
		return
	obj.player_progression = 100
	obj.completed = true
	_report_completed()

## Returns the world exploration dimensions node (unique to every scene)
func _get_exploration_shape() -> BoxShape3D:
	if _exploration_shape == null:
		var collision_shape := G_SceneManager.current_scene.get_node(EXPLORATION_SHAPE_PATH) as CollisionShape3D
		_exploration_shape = collision_shape.shape as BoxShape3D
	return _exploration_shape
