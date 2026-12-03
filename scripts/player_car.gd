extends CharacterBody3D
class_name PlayerCar

const MODEL_LOADER = preload("res://scripts/runtime_model_loader.gd")

@export var acceleration: float = 25.0
@export var braking: float = 38.0
@export var max_speed: float = 52.0
@export var reverse_speed: float = 13.0
@export var steering_strength: float = 1.85
@export var drag: float = 6.5

var speed_value: float = 0.0
var nitro_amount: float = 100.0
var gyro_enabled: bool = false
var gyro_sensitivity: float = 0.55
var _visual_root: Node3D
var _model_instance: Node3D
var _steer_smoothed := 0.0
var selected_model_path := "res://yuz.js"

func _ready() -> void:
	_create_collision()
	if not set_vehicle_model(selected_model_path):
		_build_placeholder_vehicle()

func _physics_process(delta: float) -> void:
	var throttle := Input.get_action_strength("accelerate")
	var brake_input := Input.get_action_strength("brake")
	var steer_input := Input.get_action_strength("steer_right") - Input.get_action_strength("steer_left")
	if gyro_enabled and OS.has_feature("mobile"):
		var gyro := Input.get_accelerometer()
		steer_input = clampf(steer_input + gyro.x * gyro_sensitivity * 0.12, -1.0, 1.0)
	_steer_smoothed = move_toward(_steer_smoothed, steer_input, delta * 4.5)
	var nitro := Input.is_action_pressed("nitro") and nitro_amount > 0.0 and throttle > 0.0

	if throttle > 0.0:
		speed_value = move_toward(speed_value, max_speed * (1.24 if nitro else 1.0), acceleration * delta * (1.55 if nitro else 1.0))
	elif brake_input > 0.0:
		if speed_value > 1.0:
			speed_value = move_toward(speed_value, 0.0, braking * delta)
		else:
			speed_value = move_toward(speed_value, -reverse_speed, acceleration * 0.55 * delta)
	else:
		speed_value = move_toward(speed_value, 0.0, drag * delta)

	if nitro:
		nitro_amount = maxf(0.0, nitro_amount - 24.0 * delta)
	else:
		nitro_amount = minf(100.0, nitro_amount + 8.0 * delta)

	var steering_factor := clampf(absf(speed_value) / 12.0, 0.18, 1.0)
	rotate_y(-_steer_smoothed * steering_strength * steering_factor * delta * signf(speed_value if absf(speed_value) > 0.1 else 1.0))
	var forward := -global_transform.basis.z
	velocity.x = forward.x * speed_value
	velocity.z = forward.z * speed_value
	velocity.y -= 22.0 * delta
	move_and_slide()
	if _model_instance:
		for wheel in _find_wheels(_model_instance):
			wheel.rotate_x(speed_value * delta * 0.22)

func _create_collision() -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.9, 0.85, 4.1)
	collision.shape = shape
	collision.position.y = 0.48
	add_child(collision)

func set_vehicle_model(source_path: String) -> bool:
	var instance := MODEL_LOADER.load_module_model(source_path, "rop_vehicle_" + source_path.get_file().get_basename())
	if instance == null:
		return false
	if _visual_root:
		_visual_root.queue_free()
	_visual_root = Node3D.new()
	_visual_root.name = "VehicleVisual"
	add_child(_visual_root)
	_model_instance = instance
	_model_instance.name = "ImportedVehicle"
	MODEL_LOADER.fit_model_to_length(_model_instance, 4.0)
	_model_instance.position.y = 0.18
	_visual_root.add_child(_model_instance)
	selected_model_path = source_path
	return true

func _find_wheels(root: Node) -> Array[Node3D]:
	var found: Array[Node3D] = []
	for child in root.get_children():
		if child is Node3D and ("wheel" in child.name.to_lower() or "tire" in child.name.to_lower()):
			found.append(child)
		found.append_array(_find_wheels(child))
	return found

func _build_placeholder_vehicle() -> void:
	_visual_root = Node3D.new()
	_visual_root.name = "R01_Cheetah_Blockout"
	add_child(_visual_root)
	_add_box("LowerBody", Vector3(0, 0.72, 0), Vector3(1.85, 0.55, 4.0), Color(0.68, 0.055, 0.035))
	_add_box("Cabin", Vector3(0, 1.18, 0.35), Vector3(1.48, 0.62, 1.9), Color(0.055, 0.09, 0.12))
	_add_box("FrontBonnet", Vector3(0, 0.99, -1.35), Vector3(1.65, 0.18, 1.1), Color(0.82, 0.08, 0.045))
	_add_box("RearDeck", Vector3(0, 1.0, 1.55), Vector3(1.7, 0.2, 0.65), Color(0.65, 0.045, 0.025))
	_add_box("FrontLightL", Vector3(-0.62, 0.92, -2.015), Vector3(0.42, 0.12, 0.045), Color(0.75, 0.9, 1.0), true)
	_add_box("FrontLightR", Vector3(0.62, 0.92, -2.015), Vector3(0.42, 0.12, 0.045), Color(0.75, 0.9, 1.0), true)
	_add_box("R_Badge", Vector3(0, 1.01, -1.92), Vector3(0.22, 0.055, 0.035), Color(0.88, 0.65, 0.22), true)
	for side in [-1.0, 1.0]:
		for axle in [-1.35, 1.35]:
			_add_wheel(Vector3(side * 0.96, 0.43, axle))

func _add_box(label: String, pos: Vector3, dimensions: Vector3, tint: Color, emissive := false) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	if emissive:
		material.emission_enabled = true
		material.emission = tint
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
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.025, 0.03, 0.035)
	wheel.material_override = mat
	_visual_root.add_child(wheel)
