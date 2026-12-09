extends CharacterBody2D

#YarnDialogRunner Variable um auf start zuzugreifen
@onready var yarn_dialogue_runner: YarnDialogueRunner = $YarnDialogueRunner

# Geschwindigkeit des Spielers
const SPEED = 200.0

# Isometrische Bewegung
func _physics_process(_delta: float) -> void:

	# Eingabe aus der Input Map lesen
	var input_direction := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
        "move_down"
	)

	# Normale WASD-Eingabe in isometrische Richtung umrechnen
	#W = oben rechts; A = oben links; S = unten links; D = unten rechts
	var iso_direction := Vector2(
		input_direction.x - input_direction.y,
		(input_direction.x + input_direction.y) *0.5
	)

	# Diagonale Bewegungen normalisieren
	iso_direction = iso_direction.normalized()

	# Bewegung festlegen
	velocity = iso_direction * SPEED

	# Bewegung inklusive Kollisionen ausführen
	move_and_slide()



#temporär, wird später neu besser implementiert
#collision für interaktionen mit Objekten und Dialogaufruf
func _on_area_2d_body_entered(body: Node2D) -> void:
	#TODO: E als interactionsoption anzeigen
	if Input.is_action_pressed("interact"):
		yarn_dialogue_runner.start_dialogue(body.dialogue_node)#objecte müssen dialogue_node als variabel haben
	
