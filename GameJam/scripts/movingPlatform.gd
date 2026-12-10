extends AnimatableBody2D

# Eindeutige ID für Yarn Spinner
@export var platform_id: String = "platform_01"

# Geschwindigkeit
@export var speed: float = 50.0
# Strecke
@export var travel_offset: Vector2 = Vector2(-317, 122)
# Wartezeit an jedem Endpunkt in Sekunden
@export var endpoint_pause: float = 0.7
# Abstand zum Rand der PassengerArea
# Verhindert, dass der Player über die Plattformkante läuft
# Muss mindestens ungefähr der halben Player-Größe entsprechen
@export var passenger_edge_margin: Vector2 = Vector2(16, 16)

# Aktivierungsstatus
var is_active: bool = false
var start_position: Vector2
var end_position: Vector2
var moving_to_end: bool = true

# Aktuelle Bewegungsgeschwindigkeit der Plattform
#var platform_velocity: Vector2 = Vector2.ZERO
# Verbleibende Wartezeit am Endpunkt
var pause_timer: float = 0.0
# Tatsächliche Positionsänderung der Plattform in diesem Physik-Frame
var frame_motion: Vector2 = Vector2.ZERO


@onready var passenger_area: Area2D = $PassengerArea
@onready var passenger_shape: CollisionShape2D = $PassengerArea/CollisionShape2D


func _ready() -> void:
	add_to_group("moving_platforms")
	
	# Die Plattform soll vor dem Player aktualisiert werden.
	process_physics_priority = -1

	start_position = global_position
	end_position = start_position + travel_offset

	# Anfangszustand
	visible = false
	$CollisionShape2D.disabled = true
	# Die Plattform selbst blockiert den Player nicht.
	# Die PassengerArea übernimmt die Erkennung.
	collision_layer = 0
	#set_collision_layer_value(3, true) #wenn diese Zeile aktiv ist, dann wird spieler blockiert, aber fährt mit plattform mit
	collision_mask = 0
	
	#temporär zum testen
	#activate_platform()
	
	passenger_area.monitoring = false
	# PassengerArea-Signale verbinden
	passenger_area.body_entered.connect(_on_passenger_entered)
	passenger_area.body_exited.connect(_on_passenger_exited)


# ==========================================
# AKTIVIERUNG
# ==========================================

# Plattform aktivieren
func activate_platform() -> void:
	if is_active:
		return

	is_active = true
	visible = true

	$CollisionShape2D.set_deferred("disabled", false)
	passenger_area.set_deferred("monitoring", true)


# ==========================================
# PLAYER ERKENNEN
# ==========================================

func _on_passenger_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.call("enter_moving_platform", self)
		#body.enter_moving_platform(self)


func _on_passenger_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.call("exit_moving_platform", self)
		#body.exit_moving_platform(self)


# ==========================================
# PLATTFORMBEWEGUNG ABFRAGEN
# ==========================================

func get_frame_motion() -> Vector2:
	return frame_motion


# ==========================================
# PLAYER INNERHALB DER PLATTFORM HALTEN
# ==========================================

#func clamp_player_velocity(player: CharacterBody2D,requested_velocity: Vector2,delta: float) -> Vector2:
	#if delta <= 0.0:
		#return requested_velocity
#
	#var polygon := passenger_shape.shape as ConvexPolygonShape2D
#
	#if polygon == null:
		#push_warning("PassengerArea benötigt eine ConvexPolygonShape2D!")
		#return requested_velocity
#
	#var points := polygon.points
#
	#if points.size() < 3:
		#return requested_velocity
#
	## Gewünschte Position des Players
	#var desired_global_position := (
		#player.global_position + requested_velocity * delta
	#)
#
	## In lokale Koordinaten der CollisionShape2D umrechnen
	#var shape_transform := passenger_shape.global_transform
	#var desired_local_position := shape_transform.affine_inverse() * desired_global_position
#
	## Mittelpunkt des Polygons berechnen
	#var center := Vector2.ZERO
#
	#for point in points:
		#center += point
#
	#center /= points.size()
#
	## Abstand zum Rand berücksichtigen
	#var clamped_position := desired_local_position
#
	#for i in range(points.size()):
		#var a: Vector2 = points[i] - center
		#var b: Vector2 = points[(i + 1) % points.size()] - center
#
		#var edge := b - a
#
		## Innennormale der Polygonkante
		#var inward := Vector2(-edge.y, edge.x).normalized()
#
		## Prüfen, auf welcher Seite der Kante der Punkt liegt
		#var distance := (clamped_position - center - a).dot(inward)
#
		#if distance < passenger_edge_margin.x:
			#clamped_position += inward * (
				#passenger_edge_margin.x - distance
			#)
#
	## Zurück in globale Koordinaten
	#var clamped_global_position := shape_transform * clamped_position
#
	#return (
		#clamped_global_position - player.global_position
	#) / delta


# ==========================================
# PLATTFORM BEWEGEN
# ==========================================

func _physics_process(delta: float) -> void:
	# Pro Frame zurücksetzen
	frame_motion = Vector2.ZERO

	if not is_active:
		return

	# Während der Wartezeit stillstehen
	if pause_timer > 0.0:
		pause_timer = maxf(0.0, pause_timer - delta)
		return

	var target_position: Vector2

	if moving_to_end:
		target_position = end_position
	else:
		target_position = start_position

	# Alte Position merken
	var old_position := global_position

	# Plattform bewegen
	global_position = global_position.move_toward(
		target_position,
		speed * delta
	)

	# Tatsächliche Positionsänderung dieses Frames
	frame_motion = global_position - old_position

	# Endposition erreicht?
	if global_position.distance_to(target_position) < 1.0:
		global_position = target_position
		frame_motion = global_position - old_position
		# Richtung umkehren
		moving_to_end = not moving_to_end
		# Pause starten
		pause_timer = endpoint_pause

##########################

	# Player über die aktuelle Plattformgeschwindigkeit informieren
	# Nur abfragen, wenn Monitoring eingeschaltet ist
	#if passenger_area.monitoring:
		#for body in passenger_area.get_overlapping_bodies():
			#if body.is_in_group("player"):
				#body.call("set_moving_platform_velocity", platform_velocity)
				#body.set_moving_platform_velocity(platform_velocity)

####################

# Yarn-Command
#func _yarn_command_activate_platform() -> void:
#	activate_platform()
