extends Node

var verbose_logging: bool = true

## Associates the Objective-Id-Endings with the label in "Debug_UI"
const OBJECTIVE_LABEL_BY_SUFFIX: Dictionary[String, StringName] = {
	"CollideA": &"CollectA",
	"CollideB": &"CollectB",
	"MoveToC.tres": &"MoveToC",
	"CollectHammer": &"CollectHammer",
	"MoveToNPC": &"ReturnToNPC",
}

## --- Caches (rebuilt on each scene change automatically) ---
var _cached_scene_id: int = 0
var _debug_ui: Node = null
var _progression_label: Label = null
var _label_cache: Dictionary[StringName, Label] = {}

## Last shown value per label (unchanged values are not set again)
var _last_value: Dictionary[StringName, float] = {}
var _last_progression := NAN

## Objective-Id -> Label-Name (&"" = no label)
var _label_name_by_objective: Dictionary[String, StringName] = {}


func _ready() -> void:
	## The Debug-UI listens to the Event-Bus
	G_Events.player_progress_changed.connect(debug_player_quest_progression)
	G_Events.quest_progress_changed.connect(debug_player_quest_objective_progression)


func debug_player_quest_progression(player_progression: float) -> void:
	var ui := _get_debug_ui()
	if ui == null:
		return
	if _progression_label == null:
		_progression_label = ui.get_child(1)
	if player_progression == _last_progression:
		return
	_last_progression = player_progression
	_progression_label.text = "Player Progression: %.2f%%" % player_progression



func debug_player_quest_objective_progression(objective: String, progression: float) -> void:
	var label_name := _resolve_label_name(objective)
	if label_name.is_empty():
		return
	var ui := _get_debug_ui()
	if ui == null:
		return
	var debug_node: Label = _label_cache.get(label_name)
	if debug_node == null:
		debug_node = ui.get_node_or_null(NodePath(label_name))
		_label_cache[label_name] = debug_node
	if debug_node != null and _last_value.get(label_name, NAN) != progression:
		_last_value[label_name] = progression
		debug_node.text = "%s: %.2f%%" % [debug_node.name, progression]

	if debug_node != null:
		if _last_value.get(label_name, NAN) == progression:
			return
		_last_value[label_name] = progression
		debug_node.text = "%s: %.2f%%" % [debug_node.name, progression]


## Refreshes the Node-Caches for newly activated scene.
## Comparison over the instance-id, because the old scene might already be released
func _refresh_cache(scene: Node) -> void:
	var scene_id := scene.get_instance_id()
	if scene_id == _cached_scene_id:
		return
	_cached_scene_id = scene_id
	_progression_label = null
	_last_progression = NAN
	_label_cache.clear()
	_last_value.clear()


func _resolve_label_name(objective: String) -> StringName:
	if _label_name_by_objective.has(objective):
		return _label_name_by_objective[objective]

	var result := &""
	for suffix: String in OBJECTIVE_LABEL_BY_SUFFIX:
		if objective.ends_with(suffix):
			result = OBJECTIVE_LABEL_BY_SUFFIX[suffix]
			break
	_label_name_by_objective[objective] = result
	return result

func _get_debug_ui() -> Node:
	if not is_instance_valid(_debug_ui) and G_UI and G_UI.is_node_ready():
		_debug_ui = G_UI._panels[Enums.UIPanel.DEBUG_UI]
	return _debug_ui
