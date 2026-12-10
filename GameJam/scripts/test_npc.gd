extends Area2D

# Name des Dialog-Nodes in Yarn Spinner
@export var dialogue_node: String = "Researcher"


# Der Player fragt diese Funktion ab,
# um den Namen des Dialog-Nodes zu bekommen.
func get_dialogue_node() -> String:
	return dialogue_node
