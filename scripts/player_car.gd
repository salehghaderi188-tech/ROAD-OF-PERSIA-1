extends CharacterBody3D
class_name PlayerCar

@export var acceleration: float = 23.0
@export var braking: float = 38.0
@export var max_speed: float = 52.0
@export var reverse_speed: float = 13.0
@export var steering_strength: float = 1.72
@export var drag: float = 7.5
@export var vehicle_model_path: String = "res:// یوز اسپرت .glb"

var speed_value := 0.0
var nitro_amount := 100.0
var _visual_root: Node3D

func _ready() -> void:
	_load_saved_tuning()
	_build_vehicle_visual()
	_create_collision()

func _physics_process(delta: float) -> void:
	var throttle := Input.get_action_strength("accelerate")
	var brake_input := Input.get_action_strength("brake")
	var steer := Input.get_action_strength("steer_right") - Input.get_action_strength("steer_left")
	var handbrake := Input.is_action_pressed("handbrake")
	var nitro := Input.is_action_pressed("nitro") and nitro_amount > 0.0 and throttle > 0.0
	if throttle > 0.0:
		speed_value = move_toward(speed_value, max_speed * (1.22 if nitro else 1.0), acceleration * delta * (1.5 if nitro else 1.0))
	elif brake_input > 0.0:
		if speed_value > 1.0:
			speed_value = move_toward(speed_value, 0.0, braking * delta)
		else:
			speed_value = move_toward(speed_value, -reverse_speed, acceleration * 0.55 * delta)
	else:
		speed_value = move_toward(speed_value, 0.0, drag * delta)
	if nitro:
		nitro_amount = maxf(0.0, nitro_amount - 25.0 * delta)
	else:
		nitro_amount = minf(100.0, nitro_amount + 7.0 * delta)
	var grip := 0.70 if handbrake else 1.0
	var steering_factor := clampf(absf(speed_value) / 13.0, 0.16, 1.0)
	rotate_y(-steer * steering_strength * steering_factor * delta * signf(speed_value if absf(speed_value) > 0.1 else 1.0))
	var forward := -global_transform.basis.z
	velocity.x = forward.x * speed_value
	velocity.z = forward.z * speed_value * grip
	velocity.y -= 24.0 * delta
	move_and_slide()

func _create_collision() -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 0.9, 4.4)
	collision.shape = shape
	collision.position.y = 0.65
	add_child(collision)

func _build_vehicle_visual() -> void:
	_visual_root = Node3D.new()
	_visual_root.name = "VehicleVisual"
	add_child(_visual_root)
	var model: Node3D
	if ResourceLoader.exists(vehicle_model_path):
		var resource = load(vehicle_model_path)
		if resource is PackedScene:
			model = resource.instantiate() as Node3D
	if model:
		_visual_root.add_child(model)
		_fit_model_to_vehicle(model)
	else:
		_build_fallback_vehicle()

func _fit_model_to_vehicle(model: Node3D) -> void:
	var bounds := _calculate_bounds(model)
	if bounds.size.length() < 0.01:
		return
	var factor := 4.25 / maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
	model.scale = Vector3.ONE * factor
	var fitted := _calculate_bounds(model)
	model.position -= fitted.position + fitted.size * 0.5
	model.position.y += 0.55

func _calculate_bounds(node: Node) -> AABB:
	var result := AABB()
	var found := false
	for child in node.get_children():
		if child is MeshInstance3D and child.mesh:
			var child_box: AABB = child.get_aabb().transformed(child.transform)
			result = child_box if not found else result.merge(child_box)
			found = true
		elif child is Node3D:
			var child_box: AABB = _calculate_bounds(child)
			if child_box.size.length() > 0.001:
				var transformed: AABB = child_box.transformed((child as Node3D).transform)
				result = transformed if not found else result.merge(transformed)
				found = true
	return result

func _build_fallback_vehicle() -> void:
	_add_box("Body", Vector3(0, 0.72, 0), Vector3(1.85, 0.55, 4.0), Color(0.66, 0.055, 0.035))
	_add_box("Cabin", Vector3(0, 1.18, 0.35), Vector3(1.48, 0.62, 1.9), Color(0.055, 0.09, 0.12))
	_add_box("Bonnet", Vector3(0, 0.99, -1.35), Vector3(1.65, 0.18, 1.1), Color(0.78, 0.07, 0.035))
	for side in [-1.0, 1.0]:
		for axle in [-1.35, 1.35]:
			var wheel := MeshInstance3D.new()
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.42
			cylinder.bottom_radius = 0.42
			cylinder.height = 0.28
			wheel.mesh = cylinder
			wheel.rotation.z = PI / 2.0
			wheel.position = Vector3(side * 0.96, 0.43, axle)
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color(0.02, 0.025, 0.03)
			wheel.material_override = rubber
			_visual_root.add_child(wheel)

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

func _load_saved_tuning() -> void:
	var config := ConfigFile.new()
	if config.load("user://vehicle_tuning.cfg") == OK:
		var level := int(config.get_value("tuning", vehicle_model_path, 0))
		acceleration *= 1.0 + float(level) * 0.045
		max_speed *= 1.0 + float(level) * 0.035
