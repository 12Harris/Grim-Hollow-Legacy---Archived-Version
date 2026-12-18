class_name QuestData extends Resource

## Quest Data used by the quest Manager

## To Create Data structure
@export var data: Dictionary[String, objective] = {}
@export var rootIds: Array[String] = []

const savePath := "user://questdata.tres"
const saveLocalPath := "res://data/MainData.tres"

func saveLocal() -> void:
	ResourceSaver.save(self, saveLocalPath)

func loadLocal() -> QuestData:
	return ResourceLoader.load(saveLocalPath) as QuestData

## All Objectives/Subquests within id
func getObjectives(id: String) -> Array[objective]:
	var objs: Array[objective] = []
	_traversetree(id, objs)
	return objs

func _traversetree(parentid: String, objs: Array[objective]) -> void:
	for child_id in getQuest(parentid).childs_id:
		if child_id not in data:
			print(child_id, " not in data!")
		var child := data[child_id]
		if child is quest:
			_traversetree(child_id, objs)
		objs.append(child)


func isMainQuest(id: String) -> bool:
	return getQuest(id).parent_id == ""


func getQuest(id: String) -> quest:
	if id.is_empty():
		print("oops")
	var entry: objective = data.get(id)
	if entry is quest:
		return entry as quest
	push_error("There does not exists quest with this id:", id)
	return null


func remove_objective(quest_id: String, objective_id: String) -> void:
	var q := getQuest(quest_id)
	if q == null:
		push_error("remove_objective: could not find quest with id: " + quest_id)
		return
	q.childs_id.erase(objective_id)
	data.erase(objective_id)


func getObjective(quest_id: String, id: String) -> objective:
	var id_tres := id + ".tres"
	for obj in getObjectives(quest_id):
		if obj.Id.ends_with(id) or obj.Id.ends_with(id_tres):
			return obj
	push_error("There does not exist an objective with this id:" + id + " under quest:" + quest_id)
	return null

func saveData() -> void:
	ResourceSaver.save(self, savePath)

func loadData() -> QuestData:
	return ResourceLoader.load(savePath) as QuestData
