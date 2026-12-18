class_name QuestSystem
extends Node

## Älteres, textbasiertes Quest-System (data/quests.txt).
## Wird weiterhin von GameManager.get_test_cubes() gelesen; der eigentliche Fortschritt läuft über QuestManager.

const QUESTS_FILE = "res://data/quests.txt"

signal objective_completed(quest_name, objective)

class Quest:
	var objectives: Dictionary[String, Objective] = {}

	func add_objective(objective: String, requiredObjectives, disabled := false) -> void:
		objectives[objective] = Objective.new(requiredObjectives, disabled)

	class Objective:
		var completed := false
		var player_progression: float
		var required_objectives := []
		var enabled := true
		var master_enable := true

		func _init(req_objectives, disabled: bool) -> void:
			player_progression = 0.0
			required_objectives = req_objectives
			if required_objectives.size() > 0:
				enabled = false
			master_enable = !disabled
			print("me: ", master_enable)

var quests: Dictionary[String, Quest] = {}


func _ready() -> void:
	readQuestsFromFile(QUESTS_FILE)
	#G_GameManager.item_collected.connect(on_item_collected)


## Format pro Zeile: "<Quest>" oder "<Objective> requires [<A>,<B>] [disabled]".
## Eine leere Zeile beendet das Einlesen.
func readQuestsFromFile(file_name: String) -> void:
	var file := FileAccess.open(file_name, FileAccess.READ)
	var content := file.get_as_text().split("\n")
	var quest_name := ""
	var current_quest: Quest = null
	var objective_name := ""
	var required_objectives_string := PackedStringArray()
	for raw_line in content:
		var line := raw_line.split(" ")
		var objective_disabled := false
		print("Line: ", line)

		if line.size() == 1 and line[0] == "":
			return

		if line.size() == 1:
			current_quest = Quest.new()
			quest_name = line[0]
		else:
			objective_name = line[0]
			required_objectives_string = line[2].split(",")

			if required_objectives_string.size() > 1:
				required_objectives_string[0] = required_objectives_string[0].substr(1, required_objectives_string[0].length() - 1)
				required_objectives_string[-1] = required_objectives_string[-1].substr(0, required_objectives_string[-1].length() - 1)

			if line.size() == 4:
				objective_disabled = true

			if required_objectives_string.size() == 1:
				if required_objectives_string[0] == "[]":
					current_quest.add_objective(objective_name, [], objective_disabled)
				else:
					current_quest.add_objective(objective_name, [required_objectives_string[0].substr(1, required_objectives_string[0].length() - 2)], objective_disabled)
			else:
				current_quest.add_objective(objective_name, required_objectives_string, objective_disabled)
				quests[quest_name] = current_quest


func on_objective_completed(q: Quest, _objective) -> void:
	for obj: Quest.Objective in q.objectives.values():
		var required := obj.required_objectives
		for i in range(required.size() - 1, -1, -1):
			if q.objectives[required[i]].completed:
				required.remove_at(i)

		if obj.master_enable and required.is_empty():
			obj.enabled = true


func update_quest(quest_name: String, objective: Node3D, distance_to_objective: float) -> float:
	if not quests.has(quest_name):
		return 0.0

	var obj: Quest.Objective = quests[quest_name].objectives[objective.name]

	if not obj.completed:
		if distance_to_objective < 1:
			obj.completed = true
		else:
			var world_exploration_extents: Vector3 = (G_SceneManager.current_scene
			.get_node("WorldExplorationExtents")
			.get_node("CollisionShape3D").shape as BoxShape3D).size

			#calculate and return player progression
			obj.player_progression = 100 - (distance_to_objective / world_exploration_extents.x * world_exploration_extents.z)

		if obj.completed:
			on_objective_completed(quests[quest_name], objective)
			objective_completed.emit(quest_name, objective.name)
			obj.player_progression = 100

	return obj.player_progression


func objective_enabled(quest_name: String, objective_name: String) -> bool:
	return quests[quest_name].objectives[objective_name].enabled


func objective_master_enabled(quest_name: String, objective_name: String) -> bool:
	return quests[quest_name].objectives[objective_name].master_enable


func calculate_player_progression(quest_name: String) -> float:
	# Achtung (wie im Original): player_progression ist ein int -> Nachkommastellen werden abgeschnitten
	# und am Ende wird ganzzahlig geteilt.
	var player_progression := 0
	var objective_count := 0
	var objectives := quests[quest_name].objectives
	for objective_name: String in objectives:
		var progression := objectives[objective_name].player_progression
		player_progression += progression
		G_Events.quest_progress_changed.emit(objective_name, progression)
		objective_count += 1

	G_Events.player_progress_changed.emit(player_progression / objective_count)
	print("Quest1 player progression: ", player_progression / objective_count)
	return player_progression / objective_count
