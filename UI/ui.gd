class_name UI
extends Node

# Autoload that stores and handles all ui elements

@onready var _panels := {
	Enums.UIPanel.HUD: $HUD,
	Enums.UIPanel.INVENTORY:$Inventory_UI,
	Enums.UIPanel.QUEST_LOG: $QuestLog_UI,
	Enums.UIPanel.DEBUG_UI: $Debug_UI,
	Enums.UIPanel.TITLE_SCREEN: $TitleScreen,
	Enums.UIPanel.SKILL_TREE: $SkillTree_UI,
	Enums.UIPanel.PLAYER_PROGRESS: $PlayerProgress_UI
}

@onready var _saveButton: = $SaveButton
var _skill_tree:SkillTree = null

func _ready() -> void:
	G_Events.ui_toggle.connect(_on_toggle)
	G_Events.inventory_updated.connect(show_inventory)
	_saveButton.pressed.connect(G_SaveSystem.save_game)
	G_Events.level_changed.connect(on_level_changed)
	$PlayerProgress_UI/HBoxContainer/PlayerXP/ProgressBar.min_value = 0

func _on_toggle(panel: Enums.UIPanel) -> void:
	var p: Control = _panels[panel]
	p.visible = !p.visible
	# the skill tree panel is only filled with buttons when it is built, so rebuild it on open
	if panel == Enums.UIPanel.SKILL_TREE and p.visible and _skill_tree != null:
		p.show_skill_tree(_skill_tree)
	#Events.input_locked.emit(_any_menu_open())

## Called by SkillTree at startup so the shortcut can show it at any level
func set_skilltree(skill_tree:SkillTree) -> void:
	_skill_tree = skill_tree

func show_inventory(inventorySet:BitSet):
	if _panels[Enums.UIPanel.INVENTORY].visible:
		_panels[Enums.UIPanel.INVENTORY].show_inventory(inventorySet)

func show_skilltree(skill_tree:SkillTree):
	_skill_tree = skill_tree
	_panels[Enums.UIPanel.SKILL_TREE].visible = true
	_panels[Enums.UIPanel.SKILL_TREE].show_skill_tree(skill_tree)

func update_player_progress(level:int, experience:float, min_experience, max_experience:float):
	$PlayerProgress_UI/HBoxContainer/PlayerLevel.text="Level: " + str(level)
	$PlayerProgress_UI/HBoxContainer/PlayerXP/ProgressBar.min_value = min_experience
	$PlayerProgress_UI/HBoxContainer/PlayerXP/ProgressBar.max_value = max_experience
	$PlayerProgress_UI/HBoxContainer/PlayerXP/ProgressBar.value = experience if experience < max_experience else 0

	
func _any_menu_open() -> bool:
	return $Inventory_UI.visible or $QuestLog_UI.visible or $SkillTree_UI.visible

func hide_menus():
	$Inventory_UI.visible = false
	$QuestLog_UI.visible = false
	$SkillTree_UI.visible = false
	$Debug_UI.visible = false
	
	
func fade_into_game() -> void:
	var t := create_tween()
	t.tween_property($TitleScreenTransition, "modulate:a", 1.0, 0.6)
	await t.finished
	await G_GameManager.start_game()   # load while the screen is covered
	t = create_tween()
	t.tween_property($TitleScreenTransition, "modulate:a", 0.0, 0.6)
	await t.finished

func on_level_changed(level:Enums.Level):
	if level > Enums.Level.TITLE:
		_saveButton.visible = true
