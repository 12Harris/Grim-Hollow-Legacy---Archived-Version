extends Node

## The quest manager manages all quest related tasks

const _SAVE_FIELDS := ["enabled", "master_enable", "completed", "completable", "player_progression"]

signal onQuestOn(id: String)
signal onObjectiveOver(id: String)
signal onObjectiveAdded(id: String)
signal onQuestOver(quest_id: String, id: String)
signal objective_completed(quest_path, objective_path)

var quest_data: QuestData

## Objective-Nodes (BaseObjective and subclasses) of the currently loaded scene
## Registered in _ready(), unregistered in _exit_tree()
var active_objectives: Array[Node] = []

## Ids of the quest areas, in which the player currently stands
var _areas_with_player: Dictionary[StringName, bool] = {}

## Cache for find_quest()
var _quest_path_cache: Dictionary[String, String] = {}

func _ready() -> void:
	quest_data = QuestData.new().loadLocal()
	var objectives := quest_data.getObjectives(find_quest("NPCRequest"))
	for obj in objectives:
		print("_id: ", obj.Id)
	onQuestOn.connect(_onQuestOn)
	onObjectiveOver.connect(_onObjectiveOver)
	G_Events.area_entered.connect(_on_area)
	G_Events.area_exited.connect(_on_area_exited)
	G_Events.item_collected.connect(on_item_collected)
	G_Events.npc_talked.connect(_on_npc_talked)


func register_objective(objective_node: Node) -> void:
	if not active_objectives.has(objective_node):
		active_objectives.append(objective_node)


func unregister_objective(objective_node: Node) -> void:
	active_objectives.erase(objective_node)


func publish_onQuestOn(id: String) -> void:
	onQuestOn.emit(id)

func publish_onQuestOver(id: String) -> void:
	onQuestOver.emit(id)

func publish_onObjectiveOver(id: String) -> void:
	onObjectiveOver.emit(id)

func publish_onObjectiveAdded(id: String) -> void:
	onObjectiveAdded.emit(id)


func _onQuestOn(id: String) -> void:
	for obj in quest_data.getObjectives(id):
		publish_onObjectiveAdded(obj.Id)


func _onObjectiveOver(quest_id: String, id: String) -> void:
	print(quest_id, " : ", id, " now completed")
	var completed_obj: objective = null
	if id == "":
		completed_obj = quest_data.data[quest_id]
	else:
		completed_obj = quest_data.getObjective(quest_id, id)

	if completed_obj == null:
		push_error("on_objective_completed: could not find objective with id: " + id)
		return

	G_Events.objective_completed.emit(quest_id, id)

	var parent := quest_data.getQuest(completed_obj.parent_id)

	if parent != null and _isQuestOver(parent.Id):
		if parent.type != objective.Type.COLLECT:
			parent.enabled = true
			parent.master_enable = true
		publish_onQuestOver(completed_obj.parent_id)
		G_Events.quest_completed.emit(completed_obj.parent_id)
		print(parent.Id, " now enabled!")

	if completed_obj is quest:
		print("quest completed: ", completed_obj.Id)
		for child_id in (completed_obj as quest).childs_id:
			var child := quest_data.data[child_id]
			if not child.completable:
				print(child.Id, " now completable!")
				child.completable = true
	
func _isQuestOver(quest_id: String) -> bool:
	for t_obj in quest_data.getObjectives(quest_id):
		if not t_obj.completed:
			print(t_obj.Id, " not completed yet! ", quest_id)
			return false
	return true


func objective_enabled(objective_id: String) -> bool:
	return quest_data.data[objective_id].enabled


func objective_is_completed(objective_id: String) -> bool:
	return quest_data.data[objective_id].completed


func objective_master_enabled(objective_id: String) -> bool:
	return quest_data.data[objective_id].master_enable


func objective_is_completable(objective_id: String, _isRoot: bool = false) -> bool:
	return quest_data.data[objective_id].completable


func on_object_reset(quest_id: String, objective_id: String) -> void:
	var completed_obj := quest_data.getObjective(quest_id, objective_id)
	var parent := quest_data.getQuest(completed_obj.parent_id)
	if parent != null:
		parent.enabled = false
		parent.master_enable = false


func calculate_player_progression(quest_name: String) -> float:
	var quest_path := find_quest(quest_name)
	var result := _calculate_progression_recursive(quest_path)
	var total_progression: float = result.x
	var count := int(result.y)
	if count == 0:
		return 0.0

	if G_DebugSystem.verbose_logging:
		print("ext weight: ", result.y, ", ", quest_name)
	var avg := total_progression / count
	G_Events.player_progress_changed.emit(avg)
	return avg


## Weighted average of own progression + progression of all children (recursive).
## Returns: x = Progress, y = child count, z = external weight
func _calculate_progression_recursive(quest_id: String) -> Vector3:
	var q := quest_data.getQuest(quest_id)
	if q == null:
		return Vector3(0.0, 0.0, 0.0)

	var childs_id := q.childs_id
	var child_count := childs_id.size()

	var progressions := PackedFloat64Array()
	progressions.resize(child_count + 1)

	## The quest's own progress, weighted by its INTERNAL weight
	## (how much it counts against its own children)
	progressions[0] = q.player_progression
	var weights := PackedFloat64Array()
	weights.resize(child_count + 1)
	weights[0] = q.internal_weight
	var total_weights: float = 0.0 + q.internal_weight

	for i in child_count:
		var child_id := childs_id[i]
		var child := quest_data.data[child_id]
		var weight: float
		if child is quest:
			var sub_result := _calculate_progression_recursive(child_id)
			progressions[i + 1] = sub_result.x
			weight = (child as quest).external_weight  # EXTERNAL weight — how much this subquest counts toward ITS parent
		else:
			progressions[i + 1] = child.player_progression
			weight = child.internal_weight  # objectives only have one weight
		weights[i + 1] = weight
		total_weights += weight

	var total := 0.0
	if total_weights > 0:
		for i in progressions.size():
			var weighted := progressions[i] * (weights[i] / total_weights)
			total += weighted

		## report each child's own raw progress (index 0 is the quest's own contribution, skip it here)
		for i in child_count:
			G_Events.quest_progress_changed.emit(childs_id[i], progressions[i + 1])

	## G_Events.quest_progress_changed.emit(quest_id, total)
	G_Events.quest_progress_changed.emit(quest_id, progressions[0])
	if G_DebugSystem.verbose_logging:
		pass
		#print("total = ", total)
	return Vector3(total, child_count, q.external_weight)


func find_quest(id: String) -> String:
	var path: String
	if _quest_path_cache.has(id):
		path = _quest_path_cache[id]
	else:
		path = _find_quest_uncached(id)
		_quest_path_cache[id] = path

	if not path.is_empty() and G_DebugSystem.verbose_logging:
		print("found: ", path)
	return path


func _find_quest_uncached(id: String) -> String:
	var id_tres := id + ".tres"
	for path: String in quest_data.data:
		if quest_data.data[path] is quest and path.ends_with(id) \
			or path.ends_with(id_tres):
			return path
	return ""


func find_objective(id: String, objective_id: String) -> String:
	var candidates := quest_data.getObjectives(id)
	if not objective_id.is_empty():
		var objective_id_tres := objective_id + ".tres"
		for obj in candidates:
			if obj.Id.ends_with(objective_id) or obj.Id.ends_with(objective_id_tres):
				return obj.Id
	return ""


## Listens to G_Events.item_collected. Quest- and Objective-Id come from
## the exported Item-variables
func on_item_collected(_type: Enums.ItemType, item: Item) -> void:
	if item == null or item.quest_id.is_empty():
		return

	var quest_path := find_quest(item.quest_id)
	var obj_path := find_objective(quest_path, item.objective_id)
	var obj := quest_data.getObjective(quest_path, obj_path)
	if obj == null:
		return

	## if this objective is a quest, check whether every direct child of obj is completed —
	## if not then dont enable this objective yet and just return
	if obj is quest:
		for child_id in (obj as quest).childs_id:
			if not quest_data.data[child_id].completed:
				return

	obj.master_enable = true
	obj.enabled = true
	
	
func is_player_in_area(id: StringName) -> bool:
	return not id.is_empty() and _areas_with_player.has(id)


func _on_area(id: StringName) -> void:
	_areas_with_player[id] = true
	for obj in active_objectives.duplicate():
		if obj is MoveObjective and obj.target_area == id:
			obj.complete()


func _on_area_exited(id: StringName) -> void:
	_areas_with_player.erase(id)


func _on_npc_talked(npc_id: StringName) -> void:
	for obj in active_objectives.duplicate():
		if obj is MoveObjective and obj.target_npc == npc_id:
			obj.complete()

func to_dict() -> Dictionary:
	var result := {}
	for path: String in quest_data.data:
		var o = quest_data.data[path]
		var entry := {}
		for f in _SAVE_FIELDS:
			entry[f] = o.get(f)
		result[path] = entry
	return result

func from_dict(d: Dictionary) -> void:
	for path: String in d:
		if not quest_data.data.has(path):
			continue
		var o:objective = quest_data.data[path]
		var entry: Dictionary = d[path]
		for f in _SAVE_FIELDS:
			if entry.has(f):
				o.set(f, entry[f])
