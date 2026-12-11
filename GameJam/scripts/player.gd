extends CharacterBody2D


# Yarn Spinner
@onready var yarn_dialogue_runner: YarnDialogueRunner = $YarnDialogueRunner
# Animated Sprite
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
#========


# Interaktionsbereich und Hinweis
@onready var interaction_area: Area2D = $InteractionArea
@onready var interaction_label: Label = $InteractionLabel


# ==========================================
# INVENTAR
# ==========================================
var screw_count: int = 0
var fancy_screw_count: int = 0
var screwdriver_count: int = 0
var small_gear_count: int = 0
var large_gear_count: int = 0
var oil_count: int = 0
var wrench_count: int = 0
#######
#for note interaction
##########
var note_count: int = 0
##########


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
	
	# Inventar-Getter für Yarn Spinner registrieren
	yarn_dialogue_runner.add_function("has_item", has_item)
	yarn_dialogue_runner.add_function("get_item_count", get_item_count)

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
		
		
		#=====================================
		# call anim
		#=====================================
		play_anim(input_direction)
		#=====================================
		
		
		# Bewegung festlegen
		desired_velocity = iso_direction * SPEED
	
	
	#=======================================
	# when no anim
	#=======================================
	if !can_move:
		play_anim(Vector2.ZERO)
	#=======================================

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
# INVENTAR-FUNKTIONEN
# ==========================================

# Gegenstände hinzufügen
func add_item(item_id: String, amount: int = 1) -> bool:
	if amount <= 0:
		return false

	match item_id:
		"screw":
			screw_count += amount
		"fancy_screw":
			fancy_screw_count += amount
		"screwdriver":
			screwdriver_count += amount
		"small_gear":
			small_gear_count += amount
		"large_gear":
			large_gear_count += amount
		"oil":
			oil_count += amount
		"wrench":
			wrench_count += amount
		########
		#for note interaction
		##########
		"note":
			note_count += amount
		#########
		_:
			push_warning("Unbekannte Item-ID: " + item_id)
			return false

	return true


# Anzahl eines Gegenstands abfragen
func get_item_count(item_id: String) -> int:
	match item_id:
		"screw":
			return screw_count
		"fancy_screw":
			return fancy_screw_count
		"screwdriver":
			return screwdriver_count
		"small_gear":
			return small_gear_count
		"large_gear":
			return large_gear_count
		"oil":
			return oil_count
		"wrench":
			return wrench_count
		########
		#for note interaction
		##########
		"note":
			return note_count
		#########
		_:
			push_warning("Unbekannte Item-ID: " + item_id)
			return 0


# Prüfen, ob mindestens ein Exemplar vorhanden ist
func has_item(item_id: String) -> bool:
	return get_item_count(item_id) > 0


# Gegenstände entfernen
func remove_item(item_id: String, amount: int = 1) -> bool:
	if amount <= 0:
		return false

	if get_item_count(item_id) < amount:
		return false

	match item_id:
		"screw":
			screw_count -= amount
		"fancy_screw":
			fancy_screw_count -= amount
		"screwdriver":
			screwdriver_count -= amount
		"small_gear":
			small_gear_count -= amount
		"large_gear":
			large_gear_count -= amount
		"oil":
			oil_count -= amount
		"wrench":
			wrench_count -= amount
		########
		#for note interaction
		##########
		"note":
			note_count -= amount
		#########
		_:
			return false

	return true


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


# Gegenstand aus der Spielwelt aufnehmen
func _yarn_command_pickup_item(item_id: String, object_id: String) -> void:
	for pickup in get_tree().get_nodes_in_group("pickups"):
		if pickup.object_id == object_id:

			if pickup.item_id != item_id:
				push_warning("Pickup-ID stimmt nicht überein: " + object_id)
				return

			if add_item(item_id):
				pickup.queue_free()
				return

			return

	push_warning("Pickup nicht gefunden: " + object_id)


# Gegenstände aus dem Inventar entfernen
func _yarn_command_remove_item(item_id: String, amount: int = 1) -> void:
	if not remove_item(item_id, amount):
		push_warning(
			"Inventar: Nicht genügend Exemplare von " + item_id
		)


# ================================================
# walking anim
# ================================================
func play_anim(dir: Vector2) -> void:
	if dir.x != 0:
		animated_sprite_2d.flip_h = dir.x < 0
		animated_sprite_2d.play("walk_side")
	elif dir.y < 0:
		animated_sprite_2d.play("walk_back")
	elif dir.y > 0:
		animated_sprite_2d.play("walk_front")
	else:
		animated_sprite_2d.play("idle")
