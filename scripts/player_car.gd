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
var _wheel_pivots: Array[Node3D] = []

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
	_animate_wheels(delta, steer)

func _build_cheetah_vehicle() -> void:
	_visual_root = Node3D.new()
	_visual_root.name = "R01_CHEETAH_3D"
	add_child(_visual_root)
	var asset_path := "res://assets/vehicles/r01_cheetah.obj.gz"
	# The checked-in compressed OBJ is only a tiny placeholder; prefer the detailed procedural body until a production mesh replaces it.
	var loaded_asset := FileAccess.file_exists(asset_path) and FileAccess.get_file_as_bytes(asset_path).size() >= 20000 and _load_compressed_obj(asset_path)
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
	# Procedural R-01 body: tapered front/rear proportions and a low GT canopy.
	_build_loft_body([
		[-2.18, 0.68, 0.48, 0.70, 0.78],
		[-1.72, 0.84, 0.43, 0.83, 0.91],
		[-1.05, 0.91, 0.40, 0.91, 0.98],
		[0.35, 0.88, 0.40, 0.88, 0.96],
		[1.35, 0.90, 0.43, 0.86, 0.90],
		[2.12, 0.73, 0.49, 0.74, 0.81]
	], _material(PAINT), "R01_Sculpted_Unibody")
	_build_loft_body([
		[-1.12, 0.69, 0.88, 1.02, 1.13],
		[-0.52, 0.72, 0.89, 1.29, 1.48],
		[0.35, 0.69, 0.89, 1.30, 1.47],
		[1.12, 0.58, 0.88, 1.05, 1.15]
	], _material(GLASS), "R01_Panoramic_Glass_Canopy")
	_add_box("Carbon_Roof_Inlay", Vector3(0, 1.475, -0.08), Vector3(0.78, 0.035, 0.64), DARK)
	_add_box("Front_Splitter", Vector3(0, 0.43, -2.12), Vector3(1.72, 0.075, 0.28), DARK)
	_add_box("Rear_Diffuser", Vector3(0, 0.40, 2.08), Vector3(1.55, 0.13, 0.30), DARK)
	_add_box("Rear_Wing_Blade", Vector3(0, 1.12, 1.73), Vector3(1.55, 0.075, 0.24), DARK)
	for side in [-1.0, 1.0]:
		_add_box("Carbon_Side_Skirt", Vector3(side * 0.91, 0.43, 0.05), Vector3(0.12, 0.15, 2.35), DARK)
		_add_ellipsoid("Front_Fender_Muscle", Vector3(side * 0.78, 0.72, -1.30), Vector3(0.24, 0.22, 0.70), PAINT)
		_add_ellipsoid("Rear_Fender_Muscle", Vector3(side * 0.78, 0.72, 1.30), Vector3(0.25, 0.23, 0.72), PAINT)
		_add_ellipsoid("Side_Mirror_Housing", Vector3(side * 0.88, 1.03, -0.68), Vector3(0.19, 0.105, 0.22), DARK)
		_add_ellipsoid("LED_Headlamp", Vector3(side * 0.58, 0.76, -2.12), Vector3(0.29, 0.075, 0.12), Color("#d9efff"), true)
		_add_ellipsoid("Rear_LED_Lamp", Vector3(side * 0.57, 0.76, 2.12), Vector3(0.34, 0.075, 0.10), Color("#ff241b"), true)
		_add_box("Hood_Crease", Vector3(side * 0.39, 0.795, -1.53), Vector3(0.025, 0.018, 0.82), Color("#7d2020"))
		_add_box("Door_Character_Line", Vector3(side * 0.902, 0.72, 0.25), Vector3(0.018, 0.025, 1.02), Color("#7c2524"))
		_add_box("Window_Belt_Trim", Vector3(side * 0.72, 0.99, 0.18), Vector3(0.035, 0.035, 1.52), DARK)
		_add_wheel(Vector3(side * 0.96, 0.43, -1.30))
		_add_wheel(Vector3(side * 0.96, 0.43, 1.30))
	_add_box("Front_Grille_Shadow", Vector3(0, 0.59, -2.13), Vector3(0.72, 0.19, 0.045), DARK)
	_add_box("R_Mark_Front", Vector3(0, 0.73, -2.17), Vector3(0.19, 0.11, 0.035), GOLD)
	_add_box("Rear_R_Lightbar", Vector3(0, 0.77, 2.13), Vector3(0.78, 0.035, 0.035), Color("#ff3328"), true)
	_add_box("Rear_Number_Plate", Vector3(0, 0.58, 2.145), Vector3(0.48, 0.14, 0.025), DARK)
	_build_cockpit_details()
	# Four visible exhaust outlets and side air extractors.
	for side in [-1.0, 1.0]:
		for outlet in [-0.22, 0.22]:
			_add_ellipsoid("Titanium_Exhaust", Vector3(side * 0.48, 0.47, 2.20 + outlet * 0.15), Vector3(0.095, 0.075, 0.06), Color("#aab5bf"))
		_add_box("Front_Side_Vent", Vector3(side * 0.88, 0.68, -0.72), Vector3(0.025, 0.16, 0.36), DARK)

func _build_loft_body(sections: Array, material: StandardMaterial3D, label: String) -> void:
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var rings: Array[PackedVector3Array] = []
	for section in sections:
		var z := float(section[0])
		var half_width := float(section[1])
		var bottom := float(section[2])
		var shoulder := float(section[3])
		var roof := float(section[4])
		var ring := PackedVector3Array([
			Vector3(-half_width, bottom, z),
			Vector3(half_width, bottom, z),
			Vector3(half_width, shoulder, z),
			Vector3(half_width * 0.72, roof, z),
			Vector3(-half_width * 0.72, roof, z),
			Vector3(-half_width, shoulder, z)
		])
		rings.append(ring)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for section_index in range(rings.size() - 1):
		var a: PackedVector3Array = rings[section_index]
		var b: PackedVector3Array = rings[section_index + 1]
		for edge in range(6):
			var next_edge := (edge + 1) % 6
			surface.add_vertex(a[edge])
			surface.add_vertex(a[next_edge])
			surface.add_vertex(b[next_edge])
			surface.add_vertex(a[edge])
			surface.add_vertex(b[next_edge])
			surface.add_vertex(b[edge])
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = label
	surface.generate_normals()
	mesh_instance.mesh = surface.commit()
	mesh_instance.material_override = material
	_visual_root.add_child(mesh_instance)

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
	var pivot := Node3D.new()
	pivot.name = "R01_Wheel_Assembly"
	pivot.position = pos
	_visual_root.add_child(pivot)
	_wheel_pivots.append(pivot)
	var tire := MeshInstance3D.new()
	var tire_mesh := CylinderMesh.new()
	tire_mesh.top_radius = 0.43
	tire_mesh.bottom_radius = 0.43
	tire_mesh.height = 0.30
	tire_mesh.radial_segments = 40
	tire.mesh = tire_mesh
	tire.rotation.z = PI / 2.0
	tire.material_override = _material(Color("#101216"))
	pivot.add_child(tire)
	var rim := MeshInstance3D.new()
	var rim_mesh := CylinderMesh.new()
	rim_mesh.top_radius = 0.255
	rim_mesh.bottom_radius = 0.255
	rim_mesh.height = 0.315
	rim_mesh.radial_segments = 40
	rim.mesh = rim_mesh
	rim.rotation.z = PI / 2.0
	rim.material_override = _material(Color("#9aa6af"))
	pivot.add_child(rim)
	# Five forged spokes sit on both visible wheel faces.
	for face in [-1.0, 1.0]:
		for spoke_index in range(5):
			var angle := TAU * float(spoke_index) / 5.0
			var spoke := MeshInstance3D.new()
			spoke.name = "R01_Forged_Rim_Spoke"
			var spoke_mesh := BoxMesh.new()
			spoke_mesh.size = Vector3(0.055, 0.30, 0.075)
			spoke.mesh = spoke_mesh
			spoke.rotation.x = angle
			spoke.position = Vector3(face * 0.17, cos(angle) * 0.15, sin(angle) * 0.15)
			spoke.material_override = _material(Color("#c5cbd0"))
			pivot.add_child(spoke)
	var cap := MeshInstance3D.new()
	var cap_mesh := CylinderMesh.new()
	cap_mesh.top_radius = 0.105
	cap_mesh.bottom_radius = 0.105
	cap_mesh.height = 0.345
	cap_mesh.radial_segments = 24
	cap.mesh = cap_mesh
	cap.rotation.z = PI / 2.0
	cap.material_override = _material(GOLD)
	pivot.add_child(cap)

func _animate_wheels(delta: float, steering: float) -> void:
	var wheel_spin := -speed_value * delta / 0.43
	for index in range(_wheel_pivots.size()):
		var wheel: Node3D = _wheel_pivots[index]
		wheel.rotation.x += wheel_spin
		# Wheel order is left-front, left-rear, right-front, right-rear.
		if index == 0 or index == 2:
			wheel.rotation.y = lerpf(wheel.rotation.y, steering * 0.34, minf(1.0, delta * 9.0))
		else:
			wheel.rotation.y = 0.0

func _build_cockpit_details() -> void:
	# Low-detail but distinct cockpit elements visible through the panoramic canopy.
	_add_box("Cockpit_Dashboard", Vector3(0, 1.02, -0.72), Vector3(1.18, 0.20, 0.42), DARK)
	_add_box("Digital_Instrument_Display", Vector3(0, 1.145, -0.88), Vector3(0.46, 0.12, 0.025), Color("#193d48"), true)
	_add_box("Center_Console", Vector3(0, 0.91, 0.05), Vector3(0.34, 0.16, 0.82), Color("#20252b"))
	for side in [-1.0, 1.0]:
		_add_box("Racing_Seat_Base", Vector3(side * 0.34, 0.91, 0.25), Vector3(0.42, 0.16, 0.52), Color("#17191d"))
		_add_box("Racing_Seat_Back", Vector3(side * 0.34, 1.18, 0.48), Vector3(0.43, 0.52, 0.20), Color("#24272c"))
		_add_box("Seat_Bolster", Vector3(side * 0.53, 1.17, 0.47), Vector3(0.08, 0.42, 0.18), GOLD)
	# Steering column and wheel are deliberately visible from the hood/close cameras.
	_add_box("Steering_Column", Vector3(-0.34, 1.08, -0.54), Vector3(0.07, 0.07, 0.30), Color("#777f87"))
	var steering_wheel := MeshInstance3D.new()
	steering_wheel.name = "R01_Steering_Wheel"
	var steering_mesh := TorusMesh.new()
	steering_mesh.inner_radius = 0.16
	steering_mesh.outer_radius = 0.205
	steering_wheel.mesh = steering_mesh
	steering_wheel.position = Vector3(-0.34, 1.16, -0.62)
	steering_wheel.rotation.x = PI / 2.0
	steering_wheel.material_override = _material(Color("#aab0b6"))
	_visual_root.add_child(steering_wheel)
	_add_box("Steering_Hub_R", Vector3(-0.34, 1.16, -0.62), Vector3(0.11, 0.11, 0.07), GOLD)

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
