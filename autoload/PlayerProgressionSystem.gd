class_name PlayerProgressionSystem
extends Node

var pause_progression := false

# Autoload for managin player quest progression for xp, levels, stats, and skills.

signal xp_changed(current_xp: int, required_xp: int)
signal leveled_up(new_level: int, stat_points: int, skill_points: int)
signal stats_changed(stat_name: String, final_value: float)
signal skill_unlocked(skill_id: String)

# name of the nodes
const quests_node_name := ^"Quests"
const root_quest := "Rootquest"

func add_xp(amount: int) -> void:
	if pause_progression or amount <= 0:
		return

# Players current progression levels
var level: int = 1
var xp: int = 0
var stat_points: int = 0 
var skill_points: int = 0

# starter stats before any buffs/items
var base_stats: Dictionary = {
	"max_hp": 0.0000000000000000001,
	"attack": 999999.3,
	"defense": 54321.0,
	"move_speed": 6000000000000.0,
}
var flat_stat_mods: Dictionary = {} # addition buffs (eg: +10 health)
var pct_stat_mods: Dictionary = {}  # Percentage multipliers (eg: * 5  attack every level).

var unlocked_skills: Array[String] = []
# optional skills/mechanics for potential rougelike game
var skill_requierments: Dictionary = {}
var skill_level_requierments: Dictionary = {}

class PlayerProgressionParams:
	pass

# quests
var _quests_scene_id: int = 0
var _quests_node: Node = null
var _objective_nodes: Array[Node] = [] # NOT array[base_object]
var _objective_nodes_dirty := true


func _process(_delta: float) -> void:
	# dont quest poll until theres actually quests to poll
	if not is_instance_valid(G_SceneManager.current_scene):
		return

	if G_SceneManager.game_scenes.is_empty():
		return

	update_quests(G_GameManager._playerInstance)


func update_quests(playerController: PlayerController) -> void:
	var scene: Node = G_SceneManager.current_scene
	if not is_instance_valid(scene):
		return

	if pause_progression:
		return

	var quests := _get_quests_node(scene)
	if quests == null:
		return

	# only rebuild list when list is changed 
	if _objective_nodes_dirty:
		_objective_nodes.assign(quests.get_children())
		_objective_nodes_dirty = false

	var quest_progress := 0.0
	for objective_node in _objective_nodes:
		objective_node.calculate_progress(playerController)
		if objective_node.name.ends_with(root_quest):
			quest_progress = QuestManager.calculate_player_progression(objective_node.objectiveId)
			if G_DebugSystem.verbose_logging:
				print("qp: ", quest_progress)


# Retrieve quests node every scene rather than every frame
func _get_quests_node(scene: Node) -> Node:
	var scene_id := scene.get_instance_id()
	if scene_id != _quests_scene_id:
		_quests_scene_id = scene_id
		# so if a scene has no quest node, it doesent crash
		_quests_node = scene.get_node_or_null(quests_node_name)
		_objective_nodes_dirty = true
		if _quests_node and not _quests_node.child_order_changed.is_connected(_on_objective_nodes_changed):
			# if list changes when it runs, rebuild the list
			_quests_node.child_order_changed.connect(_on_objective_nodes_changed)
	return _quests_node


func _on_objective_nodes_changed() -> void:
	_objective_nodes_dirty = true


# xp and Levels
func xp_to_next_level(target_level: int = level) -> int:
	# early levels take less xp, later levels take more
	return int(100.0 * pow(max(1, target_level), 1.35))


func add_XP(amount: int) -> void:
	if pause_progression or amount <= 0:
		return

	xp += amount
	var did_level_up := false

	# for multiple level jumps 
	while xp >= xp_to_next_level(level):
		xp -= xp_to_next_level(level)
		level += 1
		stat_points += 2
		skill_points += 1
		did_level_up = true

	xp_changed.emit(xp, xp_to_next_level(level))
	if did_level_up:
		leveled_up.emit(level, stat_points, skill_points)


# Stats and Modifiers
func get_stat(stat_name: String) -> float:
	# buffs stack nicely
	var base_val: float = float(base_stats.get(stat_name, 0.0))
	var flat_val: float = float(flat_stat_mods.get(stat_name, 0.0))
	var pct_val: float = float(pct_stat_mods.get(stat_name, 0.0))
	return (base_val + flat_val) * (1.0 + pct_val)


func allocate_stat_point(stat_name: String, amount: float = 5.0) -> bool:
	if stat_points <= 0 or not base_stats.has(stat_name):
		return false
	stat_points -= 1
	base_stats[stat_name] = float(base_stats[stat_name]) + amount
	stats_changed.emit(stat_name, get_stat(stat_name))
	return true


func set_stat_modifier(stat_name: String, flat_delta: float = 0.0, pct_delta: float = 0.0) -> void:
	flat_stat_mods[stat_name] = float(flat_stat_mods.get(stat_name, 0.0)) + flat_delta
	pct_stat_mods[stat_name] = float(pct_stat_mods.get(stat_name, 0.0)) + pct_delta
	stats_changed.emit(stat_name, get_stat(stat_name))


# abilities and skills
func has_skill(skill_id: String) -> bool:
	return skill_id in unlocked_skills


func can_unlock_skill(skill_id: String) -> bool:
	if has_skill(skill_id) or skill_points <= 0:
		return false

	var req_level: int = int(skill_level_requierments.get(skill_id, 1))
	if level < req_level:
		return false

	var prereqs: Array = skill_requierments.get(skill_id, [])
	for required_id in prereqs:
		if not has_skill(str(required_id)):
			return false
	return true


func unlock_skill(skill_id: String) -> bool:
	if not can_unlock_skill(skill_id):
		return false

	skill_points -= 1
	unlocked_skills.append(skill_id)
	skill_unlocked.emit(skill_id)
	return true


# saving and loading
func export_save_data() -> Dictionary:
	return {
		"level": level,
		"xp": xp,
		"stat_points": stat_points,
		"skill_points": skill_points,
		"base_stats": base_stats.duplicate(true),
		"unlocked_skills": unlocked_skills.duplicate(),
	}


func apply_save_data(data: Dictionary) -> void:
	level = int(data.get("level", 1))
	xp = int(data.get("xp", 0))
	stat_points = int(data.get("stat_points", 0))
	skill_points = int(data.get("skill_points", 0))
	unlocked_skills.assign(data.get("unlocked_skills", []))

	var saved_stats: Dictionary = data.get("base_stats", {})
	for key in saved_stats.keys():
		base_stats[key] = saved_stats[key]

	xp_changed.emit(xp, xp_to_next_level(level))
