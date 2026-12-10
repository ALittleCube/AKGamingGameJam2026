extends CharacterBody2D


# Yarn Spinner
@onready var yarn_dialogue_runner: YarnDialogueRunner = $YarnDialogueRunner

# Interaktionsbereich und Hinweis
@onready var interaction_area: Area2D = $InteractionArea
@onready var interaction_label: Label = $InteractionLabel


# Bewegung
#Geschwindigkeit des Spielers
const SPEED = 200.0
# Darf sich der Spieler bewegen?
var can_move: bool = true
var is_on_moving_platform: bool = false
#var moving_platform_velocity: Vector2 = Vector2.ZERO
var moving_platform: AnimatableBody2D = null

# Alle Objekte, die sich aktuell in Reichweite befinden
var nearby_interactables: Array[Area2D] = []
# Das aktuell ausgewählte Objekt
var current_interactable: Area2D = null


func _ready() -> void:
	add_to_group("player")
	# Interaktionssignale verbinden
	interaction_area.area_entered.connect(_on_area_entered)
	interaction_area.area_exited.connect(_on_area_exited)

	# Auf das Ende eines Dialogs warten
	yarn_dialogue_runner.dialogue_completed.connect(_on_dialogue_completed)

	# Hinweis am Anfang ausblenden
	interaction_label.visible = false



func _physics_process(delta: float) -> void:
	# ======================================
	# 1. MIT DER PLATTFORM MITBEWEGEN
	# ======================================
	#if is_on_moving_platform and is_instance_valid(moving_platform):
		#var platform_motion: Vector2 = moving_platform.call(
			#"get_frame_motion"
		#)
#
		## Player um exakt dieselbe Strecke bewegen
		## wie die Plattform in diesem Frame.
		#if platform_motion.length_squared() > 0.0:
			#move_and_collide(platform_motion)


	# ======================================
	# 2. EIGENE SPIELERBEWEGUNG
	# ======================================
	var desired_velocity := Vector2.ZERO
	
	if can_move:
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
			(input_direction.x + input_direction.y) * 0.5
		)

		# Diagonale Bewegungen normalisieren
		iso_direction = iso_direction.normalized()

		# Bewegung festlegen
		desired_velocity = iso_direction * SPEED


	# ======================================
	# 3. NICHT ÜBER DEN PLATTFAND LAUFEN
	# ======================================
	velocity = desired_velocity
	#if is_on_moving_platform and is_instance_valid(moving_platform):

		# Wenn der Player auf einer Plattform steht,
		# seine Bewegung innerhalb der Plattformfläche halten
		#velocity = moving_platform.call(
			#"clamp_player_velocity",
			#self,
			#desired_velocity,
			#delta
		#)

	#else:
		#velocity = desired_velocity


	# ======================================
	# 4. NORMALE BEWEGUNG AUSFÜHREN
	# ======================================
	move_and_slide()


func _process(_delta: float) -> void:
	# E-Taste abfragen
	if Input.is_action_just_pressed("interact"):

		# Nur interagieren, wenn ein Objekt erreichbar ist
		if current_interactable != null and can_move:
			interact_with_object()


# ==========================================
# INTERAKTIONEN
# ==========================================

# Wird aufgerufen, wenn ein interaktives Objekt
# den Interaktionsbereich betritt.
func _on_area_entered(area: Area2D) -> void:
	if area.has_method("get_dialogue_node"):
		if not nearby_interactables.has(area):
			nearby_interactables.append(area)

		update_current_interactable()


# Wird aufgerufen, wenn ein interaktives Objekt
# den Interaktionsbereich verlässt.
func _on_area_exited(area: Area2D) -> void:
	if nearby_interactables.has(area):
		nearby_interactables.erase(area)

	update_current_interactable()


func update_current_interactable() -> void:
	current_interactable = null

	var shortest_distance := INF

	for area in nearby_interactables:
		if not is_instance_valid(area):
			continue

		var distance := global_position.distance_to(area.global_position)

		if distance < shortest_distance:
			shortest_distance = distance
			current_interactable = area

	interaction_label.visible = (
		current_interactable != null and can_move
	)


# Interaktion starten
func interact_with_object() -> void:
	if current_interactable == null:
		return

	# Dialog-Namen vom Objekt abfragen
	var dialogue_node: String = current_interactable.get_dialogue_node()
	# Hinweis ausblenden
	interaction_label.visible = false
	# Bewegung deaktivieren
	can_move = false

	# Dialog starten
	yarn_dialogue_runner.start_dialogue(dialogue_node)


# Wird automatisch aufgerufen, wenn Yarn Spinner den Dialog beendet
func _on_dialogue_completed() -> void:
	# Bewegung wieder erlauben
	can_move = true
	# Hinweis wieder anzeigen, falls das Objekt weiterhin in Reichweite ist
	update_current_interactable()


# ==========================================
# MOVING PLATFORM
# ==========================================

# Wird aufgerufen, sobald der Player die Plattform betritt
func enter_moving_platform(platform: AnimatableBody2D) -> void:
	is_on_moving_platform = true
	moving_platform = platform

	# Abgrund-Layer ignorieren
	set_collision_mask_value(2, false)

# Wird aufgerufen, sobald der Player die Plattform verlässt
func exit_moving_platform(platform: AnimatableBody2D) -> void:
	# Nur die aktuell zugeordnete Plattform darf uns abmelden
	if moving_platform != platform:
		return

	is_on_moving_platform = false
	moving_platform = null

	# Abgrund-Layer wieder aktivieren
	set_collision_mask_value(2, true)

# Die Plattform übergibt hier ihre aktuelle Geschwindigkeit.
#func set_moving_platform_velocity(new_velocity: Vector2) -> void:
	#moving_platform_velocity = new_velocity

# ==========================================
# YARN COMMANDS
# ==========================================

# Eine bestimmte Tür öffnen
func _yarn_command_open_door(door_id: String) -> void:
	for door in get_tree().get_nodes_in_group("doors"):

		if door.door_id == door_id:
			door.open_door()
			return

	push_warning("Yarn: Tür nicht gefunden: " + door_id)


# Eine bestimmte Plattform aktivieren
func _yarn_command_activate_platform(platform_id: String) -> void:
	for platform in get_tree().get_nodes_in_group("moving_platforms"):

		if platform.platform_id == platform_id:
			platform.activate_platform()
			return

	push_warning("Yarn: Plattform nicht gefunden: " + platform_id)
