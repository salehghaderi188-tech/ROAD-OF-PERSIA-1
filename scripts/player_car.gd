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
var nitro_active := false
var nitro_fx: Node3D
var nitro_light: OmniLight3D
var gyro_enabled := false
var steering_sensitivity := 1.0
var _visual_root: Node3D

var PAINT := Color("#b51e19")
const DARK := Color("#111820")
const GLASS := Color("#142e3d")
const GOLD := Color("#d49a45")

func _ready() -> void:
	var cfg := ConfigFile.new()
	cfg.load("user://road_of_persia.cfg")
	gyro_enabled = bool(cfg.get_value("controls", "gyro", false))
	steering_sensitivity = float(cfg.get_value("controls", "sensitivity", 1.0))
	var car_index := clampi(int(cfg.get_value("garage", "selected_car", 0)), 0, 3)
	var paints: Array[Color] = [Color("#b51e19"), Color("#303a4a"), Color("#59634b"), Color("#d5d9dc")]
	PAINT = paints[car_index]
	if car_index == 1:
		max_speed = 52.0
		acceleration = 25.0
	elif car_index == 2:
		max_speed = 37.0
		acceleration = 18.0
	elif car_index == 3:
		max_speed = 58.0
		acceleration = 27.0
	_build_cheetah_vehicle()
	_build_nitro_effects()
	_create_collision()

func _physics_process(delta: float) -> void:
	var throttle := Input.get_action_strength("accelerate")
	var brake_input := Input.get_action_strength("brake")
	var steer := Input.get_action_strength("steer_right") - Input.get_action_strength("steer_left")
	if gyro_enabled:
		var gravity_input := Input.get_gravity()
		if gravity_input.length() > 1.0:
			steer = clampf(gravity_input.x / 9.8, -1.0, 1.0)
	steer = clampf(steer * steering_sensitivity, -1.0, 1.0)
	var boosting := Input.is_action_pressed("nitro") and nitro_amount > 0.0 and throttle > 0.0
	nitro_active = boosting
	if is_instance_valid(nitro_fx):
		nitro_fx.visible = boosting
	if is_instance_valid(nitro_light):
		nitro_light.light_energy = 2.0 + absf(sin(Time.get_ticks_msec() * 0.025)) * 2.5 if boosting else 0.0
	if throttle > 0.0:
		speed_value = move_toward(speed_value, max_speed * (1.22 if boosting else 1.0), acceleration * delta * (1.5 if boosting else 1.0))
	elif brake_input > 0.0:
		speed_value = move_toward(speed_value, -reverse_speed, braking * delta)
	else:
		speed_value = move_toward(speed_value, 0.0, drag * delta)
	if boosting:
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

func _build_cheetah_vehicle() -> void:
	_visual_root = Node3D.new()
	_visual_root.name = "R01_CHEETAH_3D"
	add_child(_visual_root)
	var loaded_asset := _load_compressed_obj("res://assets/vehicles/r01_cheetah.obj.gz")
	if not loaded_asset:
		push_warning("R-01 OBJ asset unavailable; building the built-in 3D fallback.")
		_build_fallback_vehicle()

func _load_compressed_obj(asset_path: String) -> bool:
	if not FileAccess.file_exists(asset_path):
		return false
	var file := FileAccess.open(asset_path, FileAccess.READ)
	if file == null:
		return false
	var compressed := file.get_buffer(file.get_length())
	var unpacked := Compression.decompress(compressed, 2000000, Compression.MODE_GZIP)
	if unpacked.is_empty():
		return false
	var vertices := PackedVector3Array()
	var builders: Dictionary = {}
	var order: Array[String] = []
	var active_material := "Cheetah_Red"
	for raw_line in unpacked.get_string_from_utf8().split("\n"):
		var line: String = raw_line.strip_edges()
		if line.is_empty() or line.begins_with("#"):
			continue
		var fields := line.split(" ", false)
		if fields.is_empty():
			continue
		match fields[0]:
			"v":
				if fields.size() >= 4:
					vertices.append(Vector3(fields[1].to_float(), fields[2].to_float(), fields[3].to_float()))
			"usemtl":
				active_material = fields[1] if fields.size() > 1 else "Cheetah_Red"
			"f":
				if fields.size() < 4:
					continue
				if not builders.has(active_material):
					var surface := SurfaceTool.new()
					surface.begin(Mesh.PRIMITIVE_TRIANGLES)
					builders[active_material] = surface
					order.append(active_material)
				var face_indices: Array[int] = []
				for token in fields.slice(1):
					var index_parts := token.split("/")
					var vertex_index := int(index_parts[0])
					if vertex_index < 0:
						vertex_index = vertices.size() + vertex_index
					else:
						vertex_index -= 1
					if vertex_index >= 0 and vertex_index < vertices.size():
						face_indices.append(vertex_index)
				if face_indices.size() >= 3:
					var surface_tool: SurfaceTool = builders[active_material]
					for tri in range(1, face_indices.size() - 1):
						surface_tool.add_vertex(vertices[face_indices[0]])
						surface_tool.add_vertex(vertices[face_indices[tri]])
						surface_tool.add_vertex(vertices[face_indices[tri + 1]])
	if order.is_empty():
		return false
	for material_name in order:
		var surface_tool: SurfaceTool = builders[material_name]
		surface_tool.generate_normals()
		var mesh_instance := MeshInstance3D.new()
		mesh_instance.name = "R01_" + material_name
		mesh_instance.mesh = surface_tool.commit()
		mesh_instance.material_override = _asset_material(material_name)
		_visual_root.add_child(mesh_instance)
	return true

func _asset_material(material_name: String) -> StandardMaterial3D:
	match material_name:
		"Cheetah_Red":
			return _material(PAINT)
		"Carbon":
			return _material(DARK)
		"Smoked_Glass":
			return _material(GLASS)
		"Forged_Alloy":
			return _material(Color("#a0acb7"))
		"R_Gold":
			return _material(GOLD)
		"LED_White":
			return _material(Color("#dcefff"), true)
		"Rubber":
			return _material(Color("#0c0d0f"))
	return _material(PAINT)

func _build_fallback_vehicle() -> void:
	_add_box("Sculpted_Main_Body", Vector3(0, 0.68, 0), Vector3(1.85, 0.55, 4.15), PAINT)
	_add_ellipsoid("Front_Hood", Vector3(0, 0.88, -1.30), Vector3(0.90, 0.22, 0.82), PAINT)
	_add_ellipsoid("Rear_Deck", Vector3(0, 0.87, 1.35), Vector3(0.88, 0.20, 0.68), PAINT)
	_add_ellipsoid("Panoramic_Canopy", Vector3(0, 1.12, 0.20), Vector3(0.70, 0.38, 0.98), GLASS)
	_add_box("Roof", Vector3(0, 1.43, 0.24), Vector3(1.18, 0.08, 0.80), DARK)
	for side in [-1.0, 1.0]:
		_add_box("Side_Skirt", Vector3(side * 0.91, 0.45, 0.0), Vector3(0.12, 0.16, 2.5), DARK)
		_add_ellipsoid("Mirror", Vector3(side * 0.83, 1.0, -0.42), Vector3(0.16, 0.10, 0.18), PAINT)
		_add_ellipsoid("LED_Headlamp", Vector3(side * 0.63, 0.78, -2.05), Vector3(0.23, 0.07, 0.12), Color("#d9efff"), true)
		_add_box("Tail_Lamp", Vector3(side * 0.63, 0.76, 2.08), Vector3(0.43, 0.08, 0.05), Color("#ff291d"), true)
		for axle in [-1.30, 1.30]:
			_add_wheel(Vector3(side * 0.96, 0.42, axle))
	_add_box("Front_Splitter", Vector3(0, 0.43, -2.12), Vector3(1.9, 0.07, 0.24), DARK)
	_add_box("Rear_Wing", Vector3(0, 1.22, 1.72), Vector3(1.65, 0.09, 0.30), DARK)
	_add_box("R_Front_Grille_Badge", Vector3(0, 0.75, -2.13), Vector3(0.18, 0.12, 0.04), GOLD)

func _add_box(label: String, pos: Vector3, dimensions: Vector3, tint: Color, emissive := false) -> void:
	var item := MeshInstance3D.new()
	item.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	item.mesh = mesh
	item.position = pos
	item.material_override = _material(tint, emissive)
	_visual_root.add_child(item)

func _add_ellipsoid(label: String, pos: Vector3, dimensions: Vector3, tint: Color, emissive := false) -> void:
	var item := MeshInstance3D.new()
	item.name = label
	var mesh := SphereMesh.new()
	mesh.radial_segments = 24
	mesh.rings = 12
	item.mesh = mesh
	item.position = pos
	item.scale = dimensions
	item.material_override = _material(tint, emissive)
	_visual_root.add_child(item)

func _add_wheel(pos: Vector3) -> void:
	var tire := MeshInstance3D.new()
	var tire_mesh := CylinderMesh.new()
	tire_mesh.top_radius = 0.43
	tire_mesh.bottom_radius = 0.43
	tire_mesh.height = 0.30
	tire_mesh.radial_segments = 32
	tire.mesh = tire_mesh
	tire.rotation.z = PI / 2.0
	tire.position = pos
	tire.material_override = _material(Color("#101216"))
	_visual_root.add_child(tire)
	var rim := MeshInstance3D.new()
	var rim_mesh := CylinderMesh.new()
	rim_mesh.top_radius = 0.255
	rim_mesh.bottom_radius = 0.255
	rim_mesh.height = 0.315
	rim_mesh.radial_segments = 32
	rim.mesh = rim_mesh
	rim.rotation.z = PI / 2.0
	rim.position = pos
	rim.material_override = _material(Color("#9aa6af"))
	_visual_root.add_child(rim)
	var hub := MeshInstance3D.new()
	var hub_mesh := CylinderMesh.new()
	hub_mesh.top_radius = 0.085
	hub_mesh.bottom_radius = 0.085
	hub_mesh.height = 0.33
	hub.mesh = hub_mesh
	hub.rotation.z = PI / 2.0
	hub.position = pos
	hub.material_override = _material(GOLD)
	_visual_root.add_child(hub)

func _build_nitro_effects() -> void:
	nitro_fx = Node3D.new()
	nitro_fx.name = "CHEETAH_NITRO_FLAMES"
	nitro_fx.visible = false
	_visual_root.add_child(nitro_fx)
	for side in [-1.0, 1.0]:
		var flame := MeshInstance3D.new()
		var flame_mesh := SphereMesh.new()
		flame_mesh.radius = 0.20
		flame_mesh.height = 0.72
		flame.mesh = flame_mesh
		flame.scale = Vector3(0.55, 0.55, 1.7)
		flame.rotation.x = PI / 2.0
		flame.position = Vector3(side * 0.48, 0.48, 2.12)
		var flame_mat := _material(Color(1.0, 0.25, 0.04), true)
		flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		flame.material_override = flame_mat
		nitro_fx.add_child(flame)
	nitro_light = OmniLight3D.new()
	nitro_light.position = Vector3(0, 0.65, 2.0)
	nitro_light.light_color = Color(1.0, 0.28, 0.08)
	nitro_light.light_energy = 0.0
	nitro_light.omni_range = 5.0
	_visual_root.add_child(nitro_light)

func _create_collision() -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 0.95, 4.4)
	collision.shape = shape
	collision.position.y = 0.62
	add_child(collision)

func _material(tint: Color, emissive := false) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.28 if tint == PAINT else 0.52
	if tint == GLASS:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color.a = 0.88
		mat.metallic = 0.35
	if emissive:
		mat.emission_enabled = true
		mat.emission = tint
		mat.emission_energy_multiplier = 1.6
	return mat
