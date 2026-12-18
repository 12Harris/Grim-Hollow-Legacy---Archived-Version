class_name PlayerInteraction
extends RefCounted

## Handles interaction with interactable objects

func _init() -> void:
	G_InputManager.object_clicked.connect(_on_object_clicked)

func _on_object_clicked(object: Node) -> void:
	for child in object.get_children():
		if child is Interactable:
			Interactable.current_interactable = child
			attempt_interaction()
			return

func attempt_interaction() -> void:
	Interactable.current_interactable.interact(G_GameManager._playerInstance)
