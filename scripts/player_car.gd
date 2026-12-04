extends CharacterBody3D
class_name PlayerCar

@export var acceleration: float = 24.0
@export var braking: float = 38.0
@export var max_speed: float = 54.0
@export var reverse_speed: float = 13.0
@export var steering_strength: float = 1.75
@export var drag: float = 5.5

var model_path: String = "res:// یوز اسپرت .glb"
var model_scale: float = 1.0
var speed_value: float = 0.0
var nitro_amount: float = 100.0
var _visual_root: Node3D
var _drift_amount: float = 0.0

func _ready() -> void:
	_build_vehicle_model()
	_create_collision()

func _physics_process(delta: float) -> void:
	var throttle := Input.get_action_strength("accelerate")
	var brake_input := Input.get_action_strength("brake")
	var steer := Input.get_action_strength("steer_right") - Input.get_action_strength("steer_left")
	var nitro := Input.is_action_pressed("nitro") and nitro_amount > 0.0 and throttle > 0.0
	var handbrake := Input.is_action_pressed("handbrake")

	if throttle > 0.0:
		speed_value = move_toward(speed_value, max_speed * (1.2 if nitro else 1.0), acceleration * delta * (1.55 if nitro else 1.0))
	elif brake_input > 0.0:
		if speed_value > 1.0:
			speed_value = move_toward(speed_value, 0.0, braking * delta)
		else:
			speed_value = move_toward(speed_value, -reverse_speed, acceleration * 0.55 * delta)
	else:
		speed_value = move_toward(speed_value, 0.0, drag * delta)

	if nitro:
		nitro_amount = maxf(0.0, nitro_amount - 26.0 * delta)
	else:
		nitro_amount = minf(100.0, nitro_amount + 7.0 * delta)

	_drift_amount = move_toward(_drift_amount, 1.0 if handbrake and absf(speed_value) > 8.0 else 0.0, delta * 3.0)
	var steering_factor := clampf(absf(speed_value) / 14.0, 0.15, 1.0)
	var yaw_factor := 1.0 + _drift_amount * 0.8
	rotate_y(-steer * steering_strength * steering_factor * yaw_factor * delta * signf(speed_value if absf(speed_value) > 0.1 else 1.0))

	var forward := -global_transform.basis.z
	velocity.x = forward.x * speed_value
	velocity.z = forward.z * speed_value
	velocity.y -= 24.0 * delta
	move_and_slide()

func _create_collision() -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 0.9, 4.4)
	collision.shape = shape
	collision.position.y = 0.55
	add_child(collision)

func _build_vehicle_model() -> void:
	_visual_root = Node3D.new()
	_visual_root.name = "VehicleVisual"
	add_child(_visual_root)

	var packed := load(model_path) as PackedScene
	if packed != null:
		var vehicle := packed.instantiate()
		vehicle.name = "ImportedVehicleModel"
		vehicle.scale = Vector3.ONE * _model_fit_scale(vehicle, model_scale)
		vehicle.position.y = 0.0
		_visual_root.add_child(vehicle)
	else:
		push_warning("Vehicle model could not be loaded: " + model_path)
		_build_fallback_vehicle()

func _build_fallback_vehicle() -> void:
	var body := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.9, 0.65, 4.2)
	body.mesh = mesh
	body.position.y = 0.75
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.72, 0.12, 0.055)
	material.metallic = 0.72
	material.roughness = 0.28
	body.material_override = material
	_visual_root.add_child(body)

func set_body_color(color: Color) -> void:
	if _visual_root == null:
		return
	_apply_color_recursive(_visual_root, color)

func _apply_color_recursive(node: Node, color: Color) -> void:
	if node is MeshInstance3D:
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh != null:
			for surface in range(mesh_node.mesh.get_surface_count()):
				var source := mesh_node.get_active_material(surface)
				if source is StandardMaterial3D:
					var material := (source as StandardMaterial3D).duplicate() as StandardMaterial3D
					var base := material.albedo_color
					var brightness := (base.r + base.g + base.b) / 3.0
					if brightness > 0.22 and base.a > 0.5:
						material.albedo_color = Color(color.r, color.g, color.b, base.a)
						mesh_node.set_surface_override_material(surface, material)
	for child in node.get_children():
		_apply_color_recursive(child, color)

func _model_fit_scale(root: Node, base_scale: float) -> float:
	var mesh_node := _find_first_mesh(root)
	if mesh_node == null or mesh_node.mesh == null:
		return base_scale
	var bounds := mesh_node.get_aabb()
	var horizontal_length := maxf(bounds.size.x, bounds.size.z)
	if horizontal_length <= 0.001:
		return base_scale
	return base_scale * clampf(4.2 / horizontal_length, 0.03, 80.0)

func _find_first_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		return node as MeshInstance3D
	for child in node.get_children():
		var found := _find_first_mesh(child)
		if found != null:
			return found
	return null
