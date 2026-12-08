extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0

#YarnDialogRunner Variable um auf start zuzugreifen
@onready var yarn_dialogue_runner: YarnDialogueRunner = $YarnDialogueRunner


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()


#macht das man mit objekt interagieren kann 
#und bei interaction dialog aufgerufen wird
func _on_area_2d_body_entered(body: Node2D) -> void:
	#mach iwas das e als interactionsoption gezeigt wird
	if Input.is_action_pressed("interact"):
		yarn_dialogue_runner.start_dialogue(body.dialogue_node)#objecte müssen dialogue_node als variabel haben
	
