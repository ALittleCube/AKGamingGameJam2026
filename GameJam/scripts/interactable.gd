extends Area2D

# Name des Dialog-Nodes in Yarn Spinner
@export var dialogue_node: String = ""

# Gibt dem Player den Dialognamen zurück
func get_dialogue_node() -> String:
	return dialogue_node


func set_dialogue_node(new_dialogue_node: String) -> void:
	dialogue_node = new_dialogue_node
