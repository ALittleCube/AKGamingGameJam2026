extends Node2D

# Eindeutige ID für Yarn Spinner
@export var door_id: String = "door_01"

# Dialogname
@export var dialogue_node: String = "Door_01"

@onready var blocker: StaticBody2D = $Blocker
@onready var blocker_shape: CollisionShape2D = $Blocker/CollisionShape2D
@onready var blocker_shape2: CollisionShape2D = $Blocker/CollisionShape2D2
@onready var interaction_area: Area2D = $InteractionArea
@onready var sprite: Sprite2D = $Sprite2D
@onready var sprite2: Sprite2D = $Sprite2D2


var is_open: bool = false


func _ready() -> void:
	# Tür für Yarn auffindbar machen
	add_to_group("doors")

	# Dialogname automatisch an die InteractionArea weitergeben
	interaction_area.set_dialogue_node(dialogue_node)


# Wird später vom Yarn-Command aufgerufen, Funktion öffnet die Tür
func open_door() -> void:
	if is_open:
		return

	is_open = true

	# Physische Blockade entfernen
	blocker_shape.set_deferred("disabled", true)
	blocker_shape2.set_deferred("disabled", true)

	# Interaktion deaktivieren
	interaction_area.set_deferred("monitoring", false)
	interaction_area.set_deferred("monitorable", false)

	# Türgrafik ausblenden
	sprite.visible = false
	sprite2.visible = false


########
# veraltet -> später löschen?
########

# Dialognamen für den Player
#func get_dialogue_node() -> String:
#	return dialogue_node


# Yarn-Command
#func _yarn_command_open_door() -> void:
#	open_door()
