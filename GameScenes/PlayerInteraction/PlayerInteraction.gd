class_name PlayerInteraction
extends RefCounted

## Handles interaction with interactable objects

func _init() -> void:
	G_InputManager.object_clicked.connect(_on_object_clicked)

func _on_object_clicked(object: Node, pos:Vector2) -> void:
	var n := object
	print("object clicked: ", n)
	while n != null:
		if n is Interactable:
			Interactable.current_interactable = n
			attempt_interaction()
			return
		for child in n.get_children():
			if child is Interactable:
				Interactable.current_interactable = child
				attempt_interaction()
				return
		n = n.get_parent()

func attempt_interaction() -> void:
	Interactable.current_interactable.interact(G_GameManager._playerInstance)
