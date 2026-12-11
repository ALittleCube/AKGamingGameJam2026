
extends Node2D

const MAX_ROOMS := 16
const MAX_POINTS_PER_ROOM := 32
const MAX_POINTS := MAX_ROOMS * MAX_POINTS_PER_ROOM

@onready var player: CharacterBody2D = $"../Player"
@onready var darkness: ColorRect = $CanvasLayer/Darkness
@onready var rooms_root: Node2D = $Rooms

@onready var shader_material: ShaderMaterial = (
	darkness.material as ShaderMaterial
)


func _ready() -> void:
	darkness.mouse_filter = Control.MOUSE_FILTER_IGNORE

	if shader_material == null:
		push_error("Darkness benötigt ein ShaderMaterial!")
		set_process(false)
		return

	if rooms_root.get_child_count() > MAX_ROOMS:
		push_error("Es sind maximal 16 Räume erlaubt!")
		set_process(false)
		return

	for room in rooms_root.get_children():
		if room is Polygon2D:
			if room.polygon.size() > MAX_POINTS_PER_ROOM:
				push_error(
					"%s hat mehr als 32 Polygonpunkte!" % room.name
				)
				set_process(false)
				return


func _process(_delta: float) -> void:
	update_visible_rooms()


func update_visible_rooms() -> void:
	var active_rooms := PackedInt32Array()

	# Ermitteln, in welchen Räumen der Spieler steht.
	for i in range(rooms_root.get_child_count()):
		var room := rooms_root.get_child(i) as Polygon2D

		if room == null or room.polygon.size() < 3:
			continue

		var world_polygon := PackedVector2Array()

		for point in room.polygon:
			world_polygon.append(room.global_transform * point)

		if Geometry2D.is_point_in_polygon(
			player.global_position,
			world_polygon
		):
			active_rooms.append(i)

	# Arrays für den Shader vorbereiten.
	var points := PackedVector2Array()
	points.resize(MAX_POINTS)

	var starts := PackedInt32Array()
	starts.resize(MAX_ROOMS)

	var counts := PackedInt32Array()
	counts.resize(MAX_ROOMS)

	var viewport_size := get_viewport_rect().size

	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return

	var point_index := 0
	var active_count := 0

	# Alle aktiven Raum-Polygone in Bildschirmkoordinaten umrechnen.
	for room_index in active_rooms:
		var room := rooms_root.get_child(room_index) as Polygon2D

		var polygon_size := room.polygon.size()

		starts[active_count] = point_index
		counts[active_count] = polygon_size

		for point in room.polygon:
			var screen_point := (
				room.get_global_transform_with_canvas() * point
			)

			points[point_index] = Vector2(
				screen_point.x / viewport_size.x,
				screen_point.y / viewport_size.y
			)

			point_index += 1

		active_count += 1

	# Daten an den Shader übergeben.
	shader_material.set_shader_parameter(
		"room_points", points
	)

	shader_material.set_shader_parameter(
		"room_starts", starts
	)

	shader_material.set_shader_parameter(
		"room_counts", counts
	)

	shader_material.set_shader_parameter(
		"room_count", active_count
	)

	# Wenn der Spieler in keinem Raum ist, keine Abdeckung anzeigen.
	darkness.visible = active_count > 0
