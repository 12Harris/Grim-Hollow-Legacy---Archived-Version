class_name GameState
extends Node

## Autoload for managin global game state

signal flag_changed(id: StringName, value: Variant)
signal inventory_changed(item_id: StringName, amount: int)

var flags: Dictionary = {}          # &"door_forge_open": true
var inventory: Inventory      # &"hammer": 1
var removed_objects: Dictionary = {} # "forge/Label_Hint": true
var playerData : Dictionary = {}
var savedScene: String = ""
var current_level:= Enums.Level.NONE

const LEVEL_BY_PATH := {
	"res://GameScenes/title_scene.tscn": Enums.Level.TITLE,
	"res://GameScenes/test_scene.tscn": Enums.Level.TEST_SCENE,
	"res://GameScenes/forge.tscn": Enums.Level.FORGE,
}

	
func _ready() -> void:
	G_Events.item_collected.connect(add_item)
	inventory = Inventory.new()

func set_level_from_path(path: String) -> void:
	print("level from ", path, " -> ", LEVEL_BY_PATH.get(path, Enums.Level.NONE), " (was ", current_level, ")")
	var new_level: Enums.Level = LEVEL_BY_PATH.get(path, Enums.Level.NONE)
	if new_level == current_level:
		return
	current_level = new_level
	G_Events.level_changed.emit(current_level)
	
## --- Flags ---
func set_flag(id: StringName, value: Variant = true) -> void:
	flags[id] = value
	flag_changed.emit(id, value)

func get_flag(id: StringName, default: Variant = false) -> Variant:
	return flags.get(id, default)

## --- Inventory ---
func add_item(slot: Enums.ItemType, item:Item, amount := 1) -> void:
	
	if inventory == null:
		push_error("Inventory does not exist!")

	inventory.insert(slot, item, amount)
	inventory_changed.emit(slot)
	G_Events.ui_toggle.emit(Enums.UIPanel.INVENTORY)
	G_Events.inventory_updated.emit(inventory.inventorySet)

func has_item(slot: Enums.ItemType, amount := 1) -> bool:
	return inventory.getItem(slot, amount) != null

## --- Removed Objects ---
func mark_removed(node: Node) -> void:
	removed_objects[_key(node)] = true

func is_removed(node: Node) -> bool:
	return removed_objects.has(_key(node))

func _key(node: Node) -> String:
	var scene := node.get_tree().current_scene
	return scene.scene_file_path.get_file() + "/" + str(scene.get_path_to(node))

## --- Saving ---
func to_dict() -> Dictionary:
	return {"player": G_GameManager._playerInstance.to_dict(), "flags": flags, "inventory": inventory.to_dict(),
		"removed": removed_objects, "quests": QuestManager.to_dict(), "savedScene":G_SceneManager.current_scene.scene_file_path}
