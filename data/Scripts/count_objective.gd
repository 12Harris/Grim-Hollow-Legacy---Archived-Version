class_name count_objective extends objective

@export var count: int

func serialize() -> Dictionary:
	var data := super.serialize()
	data['count'] = count
	return data

func deserialize(data: Dictionary) -> void:
	super.deserialize(data)
	count = data['count']
