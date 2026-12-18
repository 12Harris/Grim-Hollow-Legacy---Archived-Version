class_name Util
extends Node

## Global Utility functions

func deleteNode(node: Node) -> void:
	G_GameState.mark_removed(node)
	node.queue_free()
