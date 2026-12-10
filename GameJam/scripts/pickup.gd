extends Area2D

# Eindeutige ID dieses Weltobjekts
@export var object_id: String = "screw_01"
# Art des Gegenstands
@export var item_id: String = "screw"
# Yarn-Dialog
@export var dialogue_node: String = "Pickup_Screw"


func _ready() -> void:
	add_to_group("pickups")


# Vom Player-Interaktionssystem aufgerufen
func get_dialogue_node() -> String:
	return dialogue_node
