extends Control

## The debug UI Control Node

func _ready() -> void:
	G_DebugSystem.register_ui(self)

func _exit_tree() -> void:
	G_DebugSystem.register_ui(null)
