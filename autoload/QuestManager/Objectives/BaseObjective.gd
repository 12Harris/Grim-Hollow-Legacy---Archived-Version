class_name BaseObjective extends Node

## Base class for quest objectives

@export var objectiveId: String
@export_range(0.0, 1.0, 0.05) var internalWeight: float = 1.0
@export_range(0.0, 1.0, 0.05) var externalWeight: float = 1.0
var isActive: bool
var progress: float = 0.0
## Direct Reference to the Objective-Resource 
var obj: objective
var _quest_path: String
var _obj_path: String


func _ready() -> void:
	QuestManager.onObjectiveAdded.connect(_onObjAdded)
	QuestManager.register_objective(self)
	isActive = false
	obj = QuestManager.quest_data.data[objectiveId]
	obj.internal_weight = internalWeight
	if obj is quest:
		(obj as quest).external_weight = externalWeight

	var separator := objectiveId.rfind("/")
	_quest_path = objectiveId.substr(0, separator)
	_obj_path = objectiveId.substr(separator + 1)


func _exit_tree() -> void:
	QuestManager.unregister_objective(self)


func _onObjAdded(id: String) -> void:
	if id == objectiveId:
		print("active")
		isActive = true


func completeObjective() -> void:
	isActive = false
	QuestManager.publish_onObjectiveOver(objectiveId)


func calculate_progress(_playerController: PlayerController) -> void:
	if _playerController == null:
		return
	if obj.completed and obj.completable:
		return

	if not obj.master_enable or not obj.enabled:
		return

	# The objective is immediately completed once it is enabled
	obj.player_progression = 100.0
	obj.completed = true
	_report_completed()


## Reports completion to the QuestManager
func _report_completed() -> void:
	if obj is quest:
		QuestManager._onObjectiveOver(objectiveId, "")
	else:
		QuestManager._onObjectiveOver(_quest_path, _obj_path)
