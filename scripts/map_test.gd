extends Node3D
## Standalone visual check for the Tehran OpenStreetMap GeoJSON import.
## Open this scene in Godot 4: res://scenes/map_test.tscn

const MAP_PATH := "res://data/tehran_alborz.geojson"
const MAP_BUILDER_SCRIPT := preload("res://scripts/osm_world_builder.gd")

var map_builder: Node3D
var status_label: Label
var detail_label: Label
var camera: Camera3D
var camera_yaw := 0.0
var camera_pitch := -0.72
var camera_distance := 24500.0
var drag_last := Vector2.ZERO
var dragging := false

func _ready() -> void:
	_build_environment()
	_build_camera()
	_build_hud()
	if not FileAccess.file_exists(MAP_PATH):
		status_label.text = "MAP DATA NOT FOUND"
		status_label.add_theme_color_override("font_color", Color("#ff7777"))
		detail_label.text = "Missing: " + MAP_PATH + "\nRun the Tehran map-data workflow, then sync the project again."
		return
	map_builder = MAP_BUILDER_SCRIPT.new()
	map_builder.source_file = MAP_PATH
	map_builder.build_road_collision = false
	map_builder.max_feature_count = 12000
	add_child(map_builder)
	await get_tree().process_frame
	_update_map_report()

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("#253d53")
	sky_material.sky_horizon_color = Color("#d1a77a")
	sky_material.ground_bottom_color = Color("#272b2b")
	sky_material.ground_horizon_color = Color("#8b7965")
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#aeb9c4")
	environment.ambient_light_energy = 0.7
	world.environment = environment
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sun.light_energy = 1.15
	add_child(sun)

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 58.0
	add_child(camera)
	_update_camera()

func _update_camera() -> void:
	var horizontal := camera_distance * cos(camera_pitch)
	camera.position = Vector3(
		sin(camera_yaw) * horizontal,
		-camera_distance * sin(camera_pitch),
		cos(camera_yaw) * horizontal
	)
	camera.look_at(Vector3.ZERO, Vector3.UP)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(14, 14)
	panel.custom_minimum_size = Vector2(300, 92)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	status_label = Label.new()
	status_label.text = "CHECKING MAP DATA..."
	status_label.add_theme_font_size_override("font_size", 18)
	column.add_child(status_label)
	detail_label = Label.new()
	detail_label.text = "ROAD OF PERSIA — TEHRAN MAP TEST"
	detail_label.add_theme_font_size_override("font_size", 13)
	column.add_child(detail_label)
	var help := Label.new()
	help.text = "Drag: rotate   |   Wheel: zoom"
	help.position = Vector2(16, 116)
	help.add_theme_color_override("font_color", Color("#ffffff"))
	layer.add_child(help)

func _update_map_report() -> void:
	if map_builder == null:
		return
	var roads: int = map_builder.loaded_road_segments
	var buildings: int = map_builder.loaded_buildings
	var features: int = map_builder.loaded_feature_count
	if features == 0:
		status_label.text = "MAP FILE FOUND — NO FEATURES BUILT"
		status_label.add_theme_color_override("font_color", Color("#ffcc66"))
	else:
		status_label.text = "TEHRAN MAP LOADED"
		status_label.add_theme_color_override("font_color", Color("#8fe0a2"))
	detail_label.text = "Road segments: %d\nBuildings: %d\nBuilt features: %d" % [roads, buildings, features]

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		dragging = event.pressed
		drag_last = event.position
	elif event is InputEventScreenDrag and dragging:
		var delta: Vector2 = event.position - drag_last
		drag_last = event.position
		camera_yaw -= delta.x * 0.004
		camera_pitch = clampf(camera_pitch + delta.y * 0.003, -1.35, -0.15)
		_update_camera()
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			camera_distance = maxf(2500.0, camera_distance * 0.88)
			_update_camera()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			camera_distance = minf(60000.0, camera_distance * 1.12)
			_update_camera()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			dragging = event.pressed
			drag_last = event.position
	elif event is InputEventMouseMotion and dragging:
		var delta: Vector2 = event.position - drag_last
		drag_last = event.position
		camera_yaw -= delta.x * 0.004
		camera_pitch = clampf(camera_pitch + delta.y * 0.003, -1.35, -0.15)
		_update_camera()
