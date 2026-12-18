extends Resource
class_name objective

## Objective resource for saving objective data

enum Type { BASE, MOVE, COLLECT }

## Will be auto generated, dont change
@export var Id := ""
@export var parent_id: String = ""

## Edit this portion
@export var description := ""
@export var completed := false
@export var enabled := true
@export var master_enable := true
@export var completable := true
var internal_weight: float = 1.0
var player_progression := 0.0

@export var type := Type.MOVE

func serialize() -> Dictionary:
	return {
		'Id': Id,
		'parent_id': parent_id,
		'description': description,
		'completed': completed,
		'completable': completable,
		'type': type,
		'enabled': enabled,
		'master_enable': master_enable
	}


func deserialize(data: Dictionary) -> void:
	Id = data['Id']
	parent_id = data['parent_id']
	description = data['description']
	completed = data['completed']
	completable = data['completable']
	type = data['type']
	enabled = data['enabled']
	master_enable = data['master_enable']
