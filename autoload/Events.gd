class_name Events
extends Node

## Global Event-Bus only containing signals

## UI ##
signal ui_toggle(panel: Enums.UIPanel)

## Items ##
signal item_collected(type:Enums.ItemType, item:Item)

## Areas ##
signal area_entered(area_id: StringName)

## Player left an area (Sender: QuestArea).
signal area_exited(area_id: StringName)

## NPCs ##
signal npc_talked(npc_id: StringName)

## Inventory ##
signal inventory_updated(inventory_set: BitSet)

## Quests ##
signal objective_completed(quest_id: String, objective_id: String)
signal quest_completed(quest_id: String)
signal quest_progress_changed(objective_id: String, progress: float)
signal player_progress_changed(progress: float)

## Scenes ##
signal on_scene_swapping(old_scene_path, new_scene_path)
signal level_changed(new_level:Enums.Level)

## character
signal character_leveled_up(level:int)

## enemy
signal enemy_defeated(enemyType: Enums.EnemyType)

## weapon
signal weapon_entered(weapon:Weapon, node:Node3D)
signal weapon_exited(weapon:Weapon, node:Node3D)
