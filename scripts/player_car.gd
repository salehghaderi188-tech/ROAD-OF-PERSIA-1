extends CharacterBody3D
class_name PlayerCar

@export var acceleration: float = 22.0
@export var braking: float = 34.0
@export var max_speed: float = 48.0
@export var reverse_speed: float = 12.0
@export var steering_strength: float = 1.65
@export var drag: float = 7.0

var speed_value: float = 0.0
var nitro_amount: float = 100.0
var gyro_enabled := false
var steering_sensitivity := 1.0
var _visual_root: Node3D

func _ready() -> void:
	var saved_settings := ConfigFile.new()
	saved_settings.load("user://road_of_persia.cfg")
	gyro_enabled = bool(saved_settings.get_value("controls", "gyro", false))
	steering_sensitivity = float(saved_settings.get_value("controls", "sensitivity", 1.0))
	_build_placeholder_vehicle()
	_create_collision()

func _physics_process(delta: float) -> void:
	var throttle := Input.get_action_strength("accelerate")
	var brake_input := Input.get_action_strength("brake")
	var steer := Input.get_action_strength("steer_right") - Input.get_action_strength("steer_left")
	if gyro_enabled:
		var gravity_input := Input.get_gravity()
		if gravity_input.length() > 1.0:
			steer = clampf(gravity_input.x / 9.8, -1.0, 1.0)
	steer *= steering_sensitivity
	var nitro := Input.is_action_pressed("nitro") and nitro_amount > 0.0 and throttle > 0.0

	if throttle > 0.0:
		speed_value = move_toward(speed_value, max_speed * (1.22 if nitro else 1.0), acceleration * delta * (1.5 if nitro else 1.0))
	elif brake_input > 0.0:
		speed_value = move_toward(speed_value, -reverse_speed, braking * delta)
	else:
		speed_value = move_toward(speed_value, 0.0, drag * delta)

	if nitro:
		nitro_amount = maxf(0.0, nitro_amount - 24.0 * delta)
	else:
		nitro_amount = minf(100.0, nitro_amount + 8.0 * delta)

	var steering_factor := clampf(absf(speed_value) / 12.0, 0.18, 1.0)
	rotate_y(-steer * steering_strength * steering_factor * delta * signf(speed_value if absf(speed_value) > 0.1 else 1.0))
	var forward := -global_transform.basis.z
	velocity.x = forward.x * speed_value
	velocity.z = forward.z * speed_value
	velocity.y -= 22.0 * delta
	move_and_slide()

func _create_collision() -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 0.82, 4.2)
	collision.shape = shape
	collision.position.y = 0.45
	add_child(collision)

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
