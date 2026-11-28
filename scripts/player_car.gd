extends CharacterBody3D
class_name PlayerCar

@export var acceleration: float = 24.0
@export var braking: float = 38.0
@export var max_speed: float = 50.0
@export var reverse_speed: float = 11.0
@export var steering_strength: float = 1.72
@export var drag: float = 6.5

var speed_value: float = 0.0
var nitro_amount: float = 100.0
var _visual_root: Node3D

func _ready() -> void:
	_build_yuz_r01()
	_create_collision()

func _physics_process(delta: float) -> void:
	var throttle := Input.get_action_strength("accelerate")
	var brake_input := Input.get_action_strength("brake")
	var steer := Input.get_action_strength("steer_right") - Input.get_action_strength("steer_left")
	var nitro := Input.is_action_pressed("nitro") and nitro_amount > 0.0 and throttle > 0.0
	if throttle > 0.0:
		speed_value = move_toward(speed_value, max_speed * (1.22 if nitro else 1.0), acceleration * delta * (1.45 if nitro else 1.0))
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
	shape.size = Vector3(1.95, 0.82, 4.2)
	collision.shape = shape
	collision.position.y = 0.48
	add_child(collision)

func _build_yuz_r01() -> void:
	_visual_root = Node3D.new()
	_visual_root.name = "YUZ_R01_Cheetah_Coupe"
	add_child(_visual_root)
	_ellipsoid("AeroBody", Vector3(0, 0.70, 0), Vector3(0.96, 0.32, 2.05), Color("#b52f28"), 0.68, 0.25)
	_ellipsoid("LongBonnet", Vector3(0, 0.83, -1.22), Vector3(0.86, 0.18, 0.88), Color("#c43b31"), 0.7, 0.23)
	_ellipsoid("RearDeck", Vector3(0, 0.84, 1.48), Vector3(0.88, 0.22, 0.62), Color("#9d241f"), 0.68, 0.26)
	_ellipsoid("GlassCanopy", Vector3(0, 1.05, 0.15), Vector3(0.72, 0.46, 0.93), Color("#142b3a"), 0.32, 0.15)
	_ellipsoid("Roofline", Vector3(0, 1.40, 0.12), Vector3(0.55, 0.10, 0.62), Color("#a92c26"), 0.7, 0.22)
	for side in [-1.0, 1.0]:
		_add_box("SculptedSideSkirt", Vector3(side * 0.94, 0.43, 0), Vector3(0.13, 0.16, 2.5), Color("#20252b"))
		for axle in [-1.35, 1.35]:
			_ellipsoid("WideWheelArch", Vector3(side * 0.91, 0.56, axle), Vector3(0.17, 0.34, 0.63), Color("#9d2925"), 0.6, 0.3)
			_add_wheel(Vector3(side * 0.97, 0.43, axle))
		_add_box("CheetahEyeHeadlamp", Vector3(side * 0.58, 0.79, -2.01), Vector3(0.42, 0.11, 0.07), Color("#fff0cf"), true)
		_add_box("RedTailLamp", Vector3(side * 0.60, 0.80, 2.03), Vector3(0.38, 0.10, 0.06), Color("#ff2822"), true)
		for i in range(5):
			_ellipsoid("CheetahSpot", Vector3(side * 0.91, 0.82, -0.70 + i * 0.18), Vector3(0.035, 0.035, 0.055), Color("#e2b574"), 0.35, 0.3)
	_add_box("FrontGrille", Vector3(0, 0.55, -2.05), Vector3(0.78, 0.15, 0.06), Color("#10151a"))
	_add_box("FrontSplitter", Vector3(0, 0.39, -1.98), Vector3(1.65, 0.07, 0.30), Color("#1b2027"))
	_add_box("RearWing", Vector3(0, 1.28, 1.76), Vector3(1.62, 0.08, 0.28), Color("#20242b"))
	_add_box("R_Emblem", Vector3(0, 0.94, -1.88), Vector3(0.22, 0.035, 0.06), Color("#e2b574"), true)

func _ellipsoid(label: String, pos: Vector3, dimensions: Vector3, tint: Color, metallic := 0.0, roughness := 0.38) -> void:
	var mi := MeshInstance3D.new()
	mi.name = label
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mi.mesh = mesh
	mi.scale = dimensions
	mi.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.metallic = metallic
	mat.roughness = roughness
	mi.material_override = mat
	_visual_root.add_child(mi)

func _add_box(label: String, pos: Vector3, dimensions: Vector3, tint: Color, emissive := false) -> void:
	var mi := MeshInstance3D.new()
	mi.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mi.mesh = mesh
	mi.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.metallic = 0.45
	mat.roughness = 0.32
	if emissive:
		mat.emission_enabled = true
		mat.emission = tint
		mat.emission_energy_multiplier = 1.1
	mi.material_override = mat
	_visual_root.add_child(mi)

func _add_wheel(pos: Vector3) -> void:
	var tyre := MeshInstance3D.new()
	tyre.name = "PerformanceTyre"
	var tm := CylinderMesh.new()
	tm.top_radius = 0.40
	tm.bottom_radius = 0.40
	tm.height = 0.28
	tm.radial_segments = 36
	tyre.mesh = tm
	tyre.rotation.z = PI / 2.0
	tyre.position = pos
	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color("#101317")
	rubber.roughness = 0.88
	tyre.material_override = rubber
	_visual_root.add_child(tyre)
	var rim := MeshInstance3D.new()
	rim.name = "R_Series_Alloy"
	var rm := CylinderMesh.new()
	rm.top_radius = 0.235
	rm.bottom_radius = 0.235
	rm.height = 0.295
	rm.radial_segments = 32
	rim.mesh = rm
	rim.rotation.z = PI / 2.0
	rim.position = pos + Vector3(signf(pos.x) * 0.025, 0, 0)
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color("#c99a62")
	gold.metallic = 0.82
	gold.roughness = 0.22
	rim.material_override = gold
	_visual_root.add_child(rim)
