extends CharacterBody3D
class_name PlayerCar

const CATALOG = preload("res://scripts/car_catalog.gd")
const TUNING_PATH := "user://garage_tuning.cfg"
const SELECTION_PATH := "user://garage_selection.cfg"

@export var acceleration: float = 22.0
@export var braking: float = 34.0
@export var max_speed: float = 48.0
@export var reverse_speed: float = 12.0
@export var steering_strength: float = 1.65
@export var drag: float = 7.0

var speed_value: float = 0.0
var nitro_amount: float = 100.0
var _visual_root: Node3D
var _camera_rig: Node3D
var _cameras: Array[Camera3D] = []
var _camera_index := 0
var _car_data: Dictionary = {}

func _ready() -> void:
	_load_vehicle_data()
	_create_collision()
	_load_vehicle_model()
	if _visual_root == null:
		_build_placeholder_vehicle()

func _physics_process(delta: float) -> void:
	var throttle := Input.get_action_strength("accelerate")
	var brake_input := Input.get_action_strength("brake")
	var steer := Input.get_action_strength("steer_right") - Input.get_action_strength("steer_left")
	var nitro := Input.is_action_pressed("nitro") and nitro_amount > 0.0 and throttle > 0.0

	var effective_accel := acceleration
	var effective_max := max_speed
	var effective_steering := steering_strength
	if not _car_data.is_empty():
		effective_accel = float(_car_data.get("accel", 4.0))
		effective_accel = 48.0 / maxf(effective_accel, 1.0)
		effective_max = float(_car_data.get("top_speed", 240)) / 3.6
		effective_steering = 0.9 + float(_car_data.get("handling", 80)) / 100.0
	var tuning := _read_tuning()
	effective_accel *= 1.0 + int(tuning.get("engine", 0)) * 0.05
	effective_steering *= 1.0 + int(tuning.get("handling", 0)) * 0.03

	if throttle > 0.0:
		speed_value = move_toward(speed_value, effective_max * (1.22 if nitro else 1.0), effective_accel * delta * (1.5 if nitro else 1.0))
	elif brake_input > 0.0:
		if speed_value > 1.0:
			speed_value = move_toward(speed_value, 0.0, braking * delta)
		else:
			speed_value = move_toward(speed_value, -reverse_speed, braking * 0.55 * delta)
	else:
		speed_value = move_toward(speed_value, 0.0, drag * delta)

	if nitro:
		nitro_amount = maxf(0.0, nitro_amount - 24.0 * delta)
	else:
		nitro_amount = minf(100.0, nitro_amount + 8.0 * delta)

	var steering_factor := clampf(absf(speed_value) / 12.0, 0.18, 1.0)
	rotate_y(-steer * effective_steering * steering_factor * delta * signf(speed_value if absf(speed_value) > 0.1 else 1.0))
	var forward := -global_transform.basis.z
	velocity.x = forward.x * speed_value
	velocity.z = forward.z * speed_value
	velocity.y -= 22.0 * delta
	move_and_slide()

func cycle_camera() -> void:
	if _cameras.is_empty():
		return
	_camera_index = (_camera_index + 1) % _cameras.size()
	for i in range(_cameras.size()):
		_cameras[i].current = i == _camera_index

func _load_vehicle_data() -> void:
	var selection := ConfigFile.new()
	var index := 0
	if selection.load(SELECTION_PATH) == OK:
		index = int(selection.get_value("garage", "selected_index", 0))
	_car_data = CATALOG.get_car(index)

func _read_tuning() -> Dictionary:
	var config := ConfigFile.new()
	if config.load(TUNING_PATH) == OK:
		return {
			"engine": int(config.get_value("tuning", "engine", 0)),
			"handling": int(config.get_value("tuning", "handling", 0)),
			"suspension": int(config.get_value("tuning", "suspension", 0))
		}
	return {"engine": 0, "handling": 0, "suspension": 0}

func _create_collision() -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 0.82, 4.2)
	collision.shape = shape
	collision.position.y = 0.45
	add_child(collision)

func _load_vehicle_model() -> void:
	var path := str(_car_data.get("path", ""))
	if path.is_empty() or not ResourceLoader.exists(path):
		return
	var packed := load(path) as PackedScene
	if packed == null:
		push_warning("Vehicle model is not a PackedScene: " + path)
		return
	var instance := packed.instantiate()
	if not instance is Node3D:
		push_warning("Vehicle root is not Node3D: " + path)
		instance.queue_free()
		return
	_visual_root = Node3D.new()
	_visual_root.name = "ImportedVehicle"
	add_child(_visual_root)
	_visual_root.add_child(instance)
	_fit_model_to_vehicle(_visual_root)

func _fit_model_to_vehicle(root: Node3D) -> void:
	var bounds := AABB()
	var found := false
	for item in root.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := item as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null:
			continue
		var item_bounds: AABB = mesh_instance.global_transform * mesh_instance.get_aabb()
		if not found:
			bounds = item_bounds
			found = true
		else:
			bounds = bounds.merge(item_bounds)
	if not found:
		return
	var largest := maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
	if largest <= 0.001:
		return
	var scale_factor := 4.4 / largest
	root.scale = Vector3.ONE * scale_factor
	root.position = Vector3(-bounds.get_center().x, -bounds.position.y, -bounds.get_center().z) * scale_factor

func _build_placeholder_vehicle() -> void:
	_visual_root = Node3D.new()
	_visual_root.name = "VehicleFallbackBlockout"
	add_child(_visual_root)
	_add_box("Body", Vector3(0, 0.72, 0), Vector3(1.85, 0.55, 4.0), Color(0.68, 0.055, 0.035))
	_add_box("Cabin", Vector3(0, 1.18, 0.35), Vector3(1.48, 0.62, 1.9), Color(0.055, 0.09, 0.12))
	_add_box("Bonnet", Vector3(0, 0.99, -1.35), Vector3(1.65, 0.18, 1.1), Color(0.82, 0.08, 0.045))
	for side in [-1.0, 1.0]:
		for axle in [-1.35, 1.35]:
			_add_wheel(Vector3(side * 0.96, 0.43, axle))

func _add_box(label: String, pos: Vector3, dimensions: Vector3, tint: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	mesh_instance.material_override = material
	mesh_instance.position = pos
	_visual_root.add_child(mesh_instance)

func _add_wheel(pos: Vector3) -> void:
	var wheel := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.42
	mesh.bottom_radius = 0.42
	mesh.height = 0.28
	wheel.mesh = mesh
	wheel.rotation.z = PI / 2.0
	wheel.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.025, 0.03, 0.035)
	wheel.material_override = material
	_visual_root.add_child(wheel)
