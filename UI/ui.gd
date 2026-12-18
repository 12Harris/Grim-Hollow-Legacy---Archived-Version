class_name UI
extends Node

# Autoload that stores and handles all ui elements

@onready var _panels := {
	Enums.UIPanel.HUD: $HUD,
	Enums.UIPanel.INVENTORY:$Inventory_UI,
	Enums.UIPanel.QUEST_LOG: $QuestLog,
	Enums.UIPanel.DEBUG_UI: $Debug_UI
}

@onready var _saveButton: = $SaveButton

func _ready() -> void:
	G_Events.ui_toggle.connect(_on_toggle)
	G_Events.inventory_updated.connect(show_inventory)
	_saveButton.pressed.connect(G_SaveSystem.save_game)

func _on_toggle(panel: Enums.UIPanel) -> void:
	var p: Control = _panels[panel]
	p.visible = !p.visible
	#Events.input_locked.emit(_any_menu_open())

func show_inventory(inventorySet:BitSet):
	if _panels[Enums.UIPanel.INVENTORY].visible:
		_panels[Enums.UIPanel.INVENTORY].show_inventory(inventorySet)
		
func _any_menu_open() -> bool:
	return $Inventory.visible or $QuestLog.visible
	
