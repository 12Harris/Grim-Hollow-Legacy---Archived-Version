class_name SoundManager
extends Node

## Plays sounds for events from the event bus (Autoload G_Sound).
## Has no knowledge of quests, UI, or items—only G_Events.
## To assign a sound: add the path to SOUND_PATHS. An empty path means no sound.

const SOUND_PATHS: Dictionary[StringName, String] = {
	&"item_collected": "",
	&"npc_talked": "",
	&"area_entered": "",
	&"objective_completed": "",
	&"quest_completed": "",
	&"ui_toggle": "",
}

var _streams: Dictionary[StringName, AudioStream] = {}
var _player: AudioStreamPlayer


func _ready() -> void:
	_player = AudioStreamPlayer.new()
	add_child(_player)
	for event_name: StringName in SOUND_PATHS:
		var path := SOUND_PATHS[event_name]
		if not path.is_empty():
			_streams[event_name] = load(path) as AudioStream

	G_Events.item_collected.connect(func(_type: Enums.ItemType, _item: Item) -> void: play(&"item_collected"))
	G_Events.npc_talked.connect(func(_npc_id: StringName) -> void: play(&"npc_talked"))
	G_Events.area_entered.connect(func(_area_id: StringName) -> void: play(&"area_entered"))
	G_Events.objective_completed.connect(func(_quest_id: String, _objective_id: String) -> void: play(&"objective_completed"))
	G_Events.quest_completed.connect(func(_quest_id: String) -> void: play(&"quest_completed"))
	G_Events.ui_toggle.connect(func(_panel: Enums.UIPanel) -> void: play(&"ui_toggle"))


func play(event_name: StringName) -> void:
	var stream: AudioStream = _streams.get(event_name)
	if stream == null:
		return
	_player.stream = stream
	_player.play()
