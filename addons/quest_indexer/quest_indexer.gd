@tool
extends EditorPlugin

## Quest Indexer Plugin to populate the quest data

const QUEST_FILE_PREFIX: String = "quest_"
const SUBQUEST_FILE_PREFIX: String = "subqus_"
const OBJECTIVE_FILE_PREFIX: String = "obj_"
const ROOT_QUEST_PATH = "res://data/"
const MENU_ITEM_NAME := "Build Quest Data"


##To Create Data structure
var quest_data: QuestData = QuestData.new()
var shouldBuild := true


func _build() -> bool:
	print("building")
	quest_data = QuestData.new()
	shouldBuild = true
	var questPaths: Array[String] = _get_all_quest_filepaths(ROOT_QUEST_PATH)

	for questPath in questPaths:
		if not isQuestStructureCorrect(questPath):
			push_error("Fix Quest data structure beofore playing")
			return false
	Init_NewGameData(questPaths)

	if shouldBuild:
		#print("save local")
		quest_data.saveLocal()

	return shouldBuild


#Function to check whether the filestructure of quest is correct or not
func isQuestStructureCorrect(directory: String, isRoot: bool = true) -> bool:
	# (Der frühere, ungenutzte Aufruf von _get_all_quest_filepaths() pro Ordner wurde entfernt –
	#  er hat bei jeder Rekursionsstufe den kompletten data-Ordner neu durchsucht.)
	var dir := DirAccess.open(directory)
	if not dir:
		printerr("Failed to open directory: ", directory)
		return false

	# Checks if file names on a director is correct or not
	var quest_prefix := QUEST_FILE_PREFIX if isRoot else SUBQUEST_FILE_PREFIX
	var quest_file_count := 0
	for fname in _get_filenames(dir):
		if fname.begins_with(quest_prefix):
			quest_file_count += 1
			if quest_file_count != 1:
				if isRoot:
					push_error("More than one Quest file was found on path :" + directory)
				else:
					push_error("More than SubQuest file was found on path:" + directory)
				return false
			continue

		if fname.begins_with(OBJECTIVE_FILE_PREFIX):
			continue

		push_error("File with prefix other than " + quest_prefix + " & " + OBJECTIVE_FILE_PREFIX + " file was found on path:" + directory)
		return false

	#Checks if folder names are correct or not & traverse recrusively to other objects
	for subdir in dir.get_directories():
		if subdir.begins_with(SUBQUEST_FILE_PREFIX):
			if not isQuestStructureCorrect(directory.path_join(subdir), false):
				return false
		else:
			push_error("folder without PREFIX:" + SUBQUEST_FILE_PREFIX + "  exists at path:" + directory)
			return false

	return true


#Initializes all quest data object from resource file into runtime object
func Init_NewGameData(quests: Array[String]) -> void:
	for questPath in quests:
		var qfname := _get_filepaths(questPath, QUEST_FILE_PREFIX)
		var rootquest: quest = load(qfname[0])
		var questId := questPath.replace(ROOT_QUEST_PATH, "").path_join(qfname[0].get_file())
		rootquest.childs_id.clear()
		#rootquest.type=rootquest.Type.INTERACT
		rootquest.Id = questId
		rootquest.parent_id = ""
		rootquest.isActive = false
		rootquest.isDiscarded = false
		rootquest.completed = false
		_init_quests_recursive(questPath, rootquest)


#################################################################
#	Private helper to InitQuestDataStructure()
#############################################################
func _init_quests_recursive(directory: String, root_quest: quest, isroot: bool = true) -> quest:
	print("RQ.type: ", root_quest.type)

	var dir := DirAccess.open(directory)
	if not dir:
		printerr("Failed to open directory: ", directory)
		shouldBuild = false
		return null

	for subdir in dir.get_directories():
		if subdir.begins_with(SUBQUEST_FILE_PREFIX):
			var subdir_path := directory.path_join(subdir)
			var subqus := _create_new_subquest(subdir, subdir_path, root_quest)
			_init_quests_recursive(subdir_path, subqus, false)
		else:
			push_error("folder without PREFIX:" + SUBQUEST_FILE_PREFIX + "exists at path:" + directory)
			shouldBuild = false

	# chhecks if selected quest has any objectives in folder
	var filenames := _get_filenames(dir, OBJECTIVE_FILE_PREFIX)
	_create_objectives(filenames, directory, root_quest)

	if root_quest.childs_id.is_empty():
		shouldBuild = false
		if isroot:
			push_error("Give quest has no objectives or subquests path:" + directory)
		else:
			push_error("Give quest has no objectives or quest path:" + directory)

	if isroot:
		_add_Data_Safe(root_quest, directory)
		quest_data.rootIds.append(root_quest.Id)

		var rootname := _get_filenames(dir, QUEST_FILE_PREFIX)
		#Assuming single array
		ResourceSaver.save(root_quest, directory.path_join(rootname[0]))
	else:
		var filename := (ROOT_QUEST_PATH + root_quest.Id).get_file()

		var filepath := directory.path_join(filename + ".tres")
		print("RQ: ", root_quest.Id, ", filepath: ", filepath)
		_add_Data_Safe(root_quest, filepath)
		ResourceSaver.save(root_quest, filepath)

	return root_quest


func _create_new_subquest(folderName: String, folderpath: String, rootQuest: quest) -> quest:
	var subpath := folderpath.replace(ROOT_QUEST_PATH, "")
	print("new subquest ", subpath)
	var subquest: quest = load(folderpath.path_join(folderName) + ".tres")
	subquest.childs_id.clear()
	subquest.completed = false
	subquest.enabled = false
	subquest.Id = subpath
	_apply_type_from_id(subquest)
	subquest.parent_id = rootQuest.Id
	#subquest.Id=subpath.path_join(folderName)
	rootQuest.childs_id.append(subquest.Id)
	return subquest


func _create_objectives(filenames: Array[String], directory: String, rootQuest: quest) -> Array[objective]:
	var objs: Array[objective] = []
	for filename in filenames:
		var filepath := directory.path_join(filename)
		var tmp_Obj: objective = load(filepath)
		tmp_Obj.Id = directory.replace(ROOT_QUEST_PATH, "").path_join(filename)
		tmp_Obj.parent_id = rootQuest.Id
		tmp_Obj.completed = false
		print("TEMP: ", tmp_Obj.Id.substr(tmp_Obj.Id.rfind("_")))
		_apply_type_from_id(tmp_Obj)
		ResourceSaver.save(tmp_Obj, filepath)
		rootQuest.childs_id.append(tmp_Obj.Id)
		_add_Data_Safe(tmp_Obj, directory)
		objs.append(tmp_Obj)
	return objs


## Leitet Typ und "completable" aus dem letzten Teil der Id ab (nach dem letzten "_"):
## MoveTo/ReturnTo -> MOVE (nicht completable), Collect -> COLLECT, sonst BASE.
## (Vorher doppelt in _create_new_subquest() und _create_objectives().)
func _apply_type_from_id(obj: objective) -> void:
	var suffix := obj.Id.substr(obj.Id.rfind("_"))
	if suffix.contains("MoveTo") or suffix.contains("ReturnTo"):
		obj.completable = false
		obj.type = objective.Type.MOVE
	elif suffix.contains("Collect"):
		obj.completable = true
		obj.type = objective.Type.COLLECT
	else:
		obj.completable = true
		obj.type = objective.Type.BASE


func _add_Data_Safe(obj: objective, directory: String) -> void:
	if quest_data.data.has(obj.Id):
		push_error("This  id conflict with other object id path:" + directory + " id:" + obj.Id)
		shouldBuild = false
	else:
		quest_data.data[obj.Id] = obj
		print(obj.Id, ", type: ", obj.type)


## Recursively fetches all questfiles paths under a starting directory
func _get_all_quest_filepaths(path: String, accumulated_files: Array[String] = []) -> Array[String]:
	var dir := DirAccess.open(path)
	if not dir:
		printerr("Failed to open directory: ", path)
		return accumulated_files

	if not _get_filenames(dir, QUEST_FILE_PREFIX).is_empty():
		accumulated_files.append(path)
		return accumulated_files

	# 2. Only enter subdirectories if NO quest was found here
	for subdir in dir.get_directories():
		_get_all_quest_filepaths(path.path_join(subdir), accumulated_files)

	return accumulated_files


func _get_filenames(path: DirAccess, beginWith: String = "") -> Array[String]:
	var filenames: Array[String] = []
	for file in path.get_files():
		if file.begins_with(beginWith):
			filenames.append(file)
	return filenames


func _get_filepaths(p: String, beginWith: String = "") -> Array[String]:
	var path := DirAccess.open(p)
	var filepaths: Array[String] = []
	for file in path.get_files():
		if file.begins_with(beginWith):
			filepaths.append(p.path_join(file))
	return filepaths


#############################################################
func _enter_tree() -> void:
	add_tool_menu_item(MENU_ITEM_NAME, _build)


func _exit_tree() -> void:
	remove_tool_menu_item(MENU_ITEM_NAME)
