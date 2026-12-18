extends Node

## Autoload for saving functionality

const SAVEPATH = "user://save.json"

func save_game() -> void:
	var saveFile = FileAccess.open(SAVEPATH, FileAccess.WRITE)
	saveFile.store_string(JSON.stringify(G_GameState.to_dict()))

func load_game() -> void:
	if not FileAccess.file_exists(SAVEPATH):
		return  # erster Start, noch kein Spielstand
	var save_file := FileAccess.open(SAVEPATH, FileAccess.READ)
	if save_file == null:
		push_error("Spielstand nicht lesbar: %s" % FileAccess.get_open_error())
		return
	var json = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if json is Dictionary:
		G_GameState.playerData = json.get("player", {})
		G_GameState.flags = json.get("flags", {})
		G_GameState.inventory = Inventory.from_dict(json.get("inventory", {}))
		G_GameState.removed_objects = json.get("removed", {})
		G_GameState.savedScene = json.get("savedScene", "")
		QuestManager.from_dict(json.get("quests", {}))
		
func _ready() -> void:
	get_tree().set_auto_accept_quit(false)  ## only necessary if you want to control the termination yourself
	load_game()
	
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		#save_game()          ## e.g. write to user://save.json
		get_tree().quit()
