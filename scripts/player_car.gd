extends CharacterBody3D
class_name PlayerCar

const MODEL_LOADER = preload("res://scripts/runtime_model_loader.gd")

@export var acceleration := 28.0
@export var braking := 42.0
@export var max_speed := 58.0
@export var reverse_speed := 13.0
@export var steering_strength := 1.9
@export var drag := 6.2

var speed_value := 0.0
var nitro_amount := 100.0
var nitro_drain_rate := 22.0
var nitro_recharge_rate := 7.5
var gyro_enabled := false
var gyro_sensitivity := 0.55
var steering_mode := "Touch"
var selected_model_path := "res:// یوز اسپرت .glb"
var visual_root: Node3D
var vehicle_model_loaded := false
var load_failure_reason := ""
var wheel_nodes: Array[Node3D] = []
var steer_smoothed := 0.0
var handbrake_active := false

func _ready() -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.9, 0.85, 4.1)
	collision.shape = shape
	collision.position.y = 0.48
	add_child(collision)
	if not set_vehicle_model(selected_model_path):
		_build_fallback()
		vehicle_model_loaded = false

func _physics_process(delta: float) -> void:
	var throttle := Input.get_action_strength("accelerate")
	var brake := Input.get_action_strength("brake")
	var steer := Input.get_action_strength("steer_right") - Input.get_action_strength("steer_left")
	if gyro_enabled and OS.has_feature("mobile"):
		steer = clampf(steer + Input.get_gyroscope().y * gyro_sensitivity * 0.75, -1.0, 1.0)
	steer_smoothed = move_toward(steer_smoothed, steer, delta * 5.5)
	var nitro := Input.is_action_pressed("nitro") and nitro_amount > 0.0 and throttle > 0.0
	handbrake_active = Input.is_action_pressed("handbrake")
	if throttle > 0.0:
		speed_value = move_toward(speed_value, max_speed * (1.22 if nitro else 1.0), acceleration * delta * (1.55 if nitro else 1.0))
	elif brake > 0.0:
		if speed_value > 0.8:
			speed_value = move_toward(speed_value, 0.0, braking * delta)
		else:
			speed_value = move_toward(speed_value, -reverse_speed, acceleration * 0.52 * delta)
	else:
		speed_value = move_toward(speed_value, 0.0, drag * (2.5 if handbrake_active else 1.0) * delta)
	nitro_amount = maxf(0.0, nitro_amount - nitro_drain_rate * delta) if nitro else minf(100.0, nitro_amount + nitro_recharge_rate * delta)
	var factor := clampf(absf(speed_value) / 10.0, 0.2, 1.0)
	rotate_y(-steer_smoothed * steering_strength * factor * (1.25 if handbrake_active else 1.0) * delta * signf(speed_value if absf(speed_value) > 0.1 else 1.0))
	var forward := -global_transform.basis.z
	velocity.x = forward.x * speed_value
	velocity.z = forward.z * speed_value
	velocity.y -= 22.0 * delta
	move_and_slide()
	for wheel in wheel_nodes:
		if is_instance_valid(wheel):
			wheel.rotate_x(speed_value * delta * 0.22)

func set_vehicle_model(path: String) -> bool:
	load_failure_reason = ""
	if not FileAccess.file_exists(path) and not ResourceLoader.exists(path):
		load_failure_reason = "Source file not found: " + path
		push_error(load_failure_reason)
		return false
	var model := MODEL_LOADER.load_module_model(path, "rop_" + path.get_file().get_basename())
	if model == null:
		load_failure_reason = "GLB/GLTF could not be loaded: " + path
		push_error(load_failure_reason)
		return false
	if visual_root:
		visual_root.queue_free()
	visual_root = Node3D.new()
	visual_root.name = "VehicleVisual"
	add_child(visual_root)
	MODEL_LOADER.fit_model_to_dimensions(model, 1.95, 1.32, 4.4)
	model.position.y += 0.025
	visual_root.add_child(model)
	wheel_nodes.clear()
	_collect_wheels(model)
	selected_model_path = path
	vehicle_model_loaded = true
	return true

func _collect_wheels(root: Node) -> void:
	for child in root.get_children():
		if child is Node3D:
			var node_name := child.name.to_lower()
			if "wheel" in node_name or "tire" in node_name:
				wheel_nodes.append(child)
			_collect_wheels(child)

func _build_fallback() -> void:
	visual_root = Node3D.new()
	visual_root.name = "FallbackVisual_NotARealVehicle"
	add_child(visual_root)
	_box("Body", Vector3(0, 0.72, 0), Vector3(1.9, 0.48, 4.05), Color(0.68, 0.055, 0.035))
	_box("Cabin", Vector3(0, 1.18, 0.35), Vector3(1.48, 0.62, 1.85), Color(0.055, 0.09, 0.12))
	_box("Hood", Vector3(0, 0.99, -1.35), Vector3(1.68, 0.18, 1.12), Color(0.82, 0.08, 0.045))
	for side in [-1.0, 1.0]:
		for axle in [-1.35, 1.35]:
			var wheel := MeshInstance3D.new()
			wheel.name = "Wheel"
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.42
			cylinder.bottom_radius = 0.42
			cylinder.height = 0.28
			wheel.mesh = cylinder
			wheel.rotation.z = PI / 2.0
			wheel.position = Vector3(side * 0.98, 0.43, axle)
			visual_root.add_child(wheel)
			wheel_nodes.append(wheel)

func _box(label: String, pos: Vector3, size: Vector3, color: Color) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.3
	node.material_override = mat
	node.position = pos
	visual_root.add_child(node)
