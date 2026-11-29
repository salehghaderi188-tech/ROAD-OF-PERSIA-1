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
	var saved_settings := ConfigFile.new()
	saved_settings.load("user://road_of_persia.cfg")
	gyro_enabled = bool(saved_settings.get_value("controls", "gyro", false))
	steering_sensitivity = float(saved_settings.get_value("controls", "sensitivity", 1.0))
	var cfg := ConfigFile.new()
	cfg.load("user://road_of_persia.cfg")
	var car_index := clampi(int(cfg.get_value("garage", "selected_car", 0)), 0, 3)
	var paints := [Color("#b51e19"), Color("#303a4a"), Color("#59634b"), Color("#d5d9dc")]
	PAINT = paints[car_index]
	_build_cheetah_vehicle()
	_build_nitro_effects()
	if car_index == 2:
		max_speed = 37.0
		acceleration = 18.0
	elif car_index == 3:
		max_speed = 58.0
		acceleration = 27.0
	elif car_index == 1:
		max_speed = 52.0
		acceleration = 25.0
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
	nitro_active = nitro
	if nitro_fx:
		nitro_fx.visible = nitro
	if nitro_light:
		nitro_light.light_energy = 2.0 + absf(sin(Time.get_ticks_msec() * 0.025)) * 2.5 if nitro else 0.0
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

func _build_nitro_effects() -> void:
	nitro_fx = Node3D.new()
	nitro_fx.name = "CHEETAH_NITRO_FLAMES"
	nitro_fx.visible = false
	_visual_root.add_child(nitro_fx)
	for side in [-1.0, 1.0]:
		var flame := MeshInstance3D.new()
		flame.name = "Exhaust_Flame"
		var flame_mesh := SphereMesh.new()
		flame_mesh.radius = 0.20
		flame_mesh.height = 0.72
		flame.mesh = flame_mesh
		flame.scale = Vector3(0.55, 0.55, 1.7)
		flame.rotation.x = PI / 2.0
		flame.position = Vector3(side * 0.48, 0.48, 2.12)
		var flame_material := StandardMaterial3D.new()
		flame_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		flame_material.albedo_color = Color(1.0, 0.34, 0.06, 0.92)
		flame_material.emission_enabled = true
		flame_material.emission = Color(1.0, 0.16, 0.025)
		flame_material.emission_energy_multiplier = 3.0
		flame.material_override = flame_material
		nitro_fx.add_child(flame)
	nitro_light = OmniLight3D.new()
	nitro_light.name = "Nitro_Glow"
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

func _build_cheetah_vehicle() -> void:
	_visual_root = Node3D.new()
	_visual_root.name = "R01_CHEETAH_IMPORTED_3D_ASSET"
	add_child(_visual_root)
	if not _load_compressed_obj("res://assets/vehicles/r01_cheetah.obj.gz"):
		_visual_root.queue_free()
		_build_procedural_cheetah_vehicle()

func _load_compressed_obj(asset_path: String) -> bool:
	var file := FileAccess.open(asset_path, FileAccess.READ)
	if file == null:
		push_warning("R-01 model asset missing; using procedural fallback.")
		return false
	var compressed := file.get_buffer(file.get_length())
	var unpacked := Compression.decompress(compressed, 200000, Compression.MODE_GZIP)
	if unpacked.is_empty():
		push_warning("R-01 model asset could not be decompressed.")
		return false
	var obj_text := unpacked.get_string_from_utf8()
	var vertices := PackedVector3Array()
	var builders: Dictionary = {}
	var material_order: Array[String] = []
	var active_material := "Cheetah_Red"
	for raw_line in obj_text.split("\n"):
		var line := raw_line.strip_edges()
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
				if not builders.has(active_material):
					var builder := SurfaceTool.new()
					builder.begin(Mesh.PRIMITIVE_TRIANGLES)
					builders[active_material] = builder
					material_order.append(active_material)
				var current_builder: SurfaceTool = builders[active_material]
				for token in fields.slice(1):
					var index_text := token.split("/")[0]
					var vertex_index := int(index_text) - 1
					if vertex_index >= 0 and vertex_index < vertices.size():
						current_builder.add_vertex(vertices[vertex_index])
	for material_name in material_order:
		var surface_builder: SurfaceTool = builders[material_name]
		surface_builder.generate_normals()
		var mesh_instance := MeshInstance3D.new()
		mesh_instance.name = "R01_" + material_name
		mesh_instance.mesh = surface_builder.commit()
		mesh_instance.material_override = _asset_material(material_name)
		_visual_root.add_child(mesh_instance)
	return not material_order.is_empty()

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

func _build_procedural_cheetah_vehicle() -> void:
	_visual_root = Node3D.new()
	_visual_root.name = "R01_CHEETAH_IMPORTED_3D_ASSET"
	add_child(_visual_root)
	if not _load_compressed_obj("res://assets/vehicles/r01_cheetah.obj.gz"):
		_build_procedural_cheetah_vehicle()

func _load_compressed_obj(asset_path: String) -> bool:
	var file := FileAccess.open(asset_path, FileAccess.READ)
	if file == null:
		push_warning("R-01 model asset missing; using procedural fallback.")
		return false
	var compressed := file.get_buffer(file.get_length())
	var unpacked := Compression.decompress(compressed, 200000, Compression.MODE_GZIP)
	if unpacked.is_empty():
		push_warning("R-01 model asset could not be decompressed.")
		return false
	var obj_text := unpacked.get_string_from_utf8()
	var vertices := PackedVector3Array()
	var builders: Dictionary = {}
	var material_order: Array[String] = []
	var active_material := "Cheetah_Red"
	for raw_line in obj_text.split("\n"):
		var line := raw_line.strip_edges()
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
				if not builders.has(active_material):
					var builder := SurfaceTool.new()
					builder.begin(Mesh.PRIMITIVE_TRIANGLES)
					builders[active_material] = builder
					material_order.append(active_material)
				var current_builder: SurfaceTool = builders[active_material]
				for token in fields.slice(1):
					var index_text := token.split("/")[0]
					var vertex_index := int(index_text) - 1
					if vertex_index >= 0 and vertex_index < vertices.size():
						current_builder.add_vertex(vertices[vertex_index])
	for material_name in material_order:
		var surface_builder: SurfaceTool = builders[material_name]
		surface_builder.generate_normals()
		var mesh_instance := MeshInstance3D.new()
		mesh_instance.name = "R01_" + material_name
		mesh_instance.mesh = surface_builder.commit()
		mesh_instance.material_override = _asset_material(material_name)
		_visual_root.add_child(mesh_instance)
	return not material_order.is_empty()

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

func _build_procedural_cheetah_vehicle() -> void:
	_visual_root = Node3D.new()
	_visual_root.name = "R01_CHEETAH_SCULPTED_BODY"
	add_child(_visual_root)
	# A lofted multi-section shell gives the coupe a tapered, sculpted silhouette.
	_add_sculpted_body_shell()
	_add_ellipsoid("Panoramic_Canopy", Vector3(0, 1.06, 0.28), Vector3(0.72, 0.38, 0.91), GLASS)
	_add_box("Floating_Roof", Vector3(0, 1.40, 0.34), Vector3(1.22, 0.09, 0.82), DARK)
	for side in [-1.0, 1.0]:
		_add_box("A_Pillar", Vector3(side * 0.66, 1.20, -0.25), Vector3(0.075, 0.42, 0.10), Color("#8c9ca6"))
		_add_box("C_Pillar", Vector3(side * 0.66, 1.20, 0.82), Vector3(0.08, 0.40, 0.11), PAINT)
		_add_box("Side_Skirt", Vector3(side * 0.91, 0.47, 0.0), Vector3(0.12, 0.17, 2.45), DARK)
		_add_ellipsoid("Aerodynamic_Mirror", Vector3(side * 0.84, 1.05, -0.30), Vector3(0.16, 0.09, 0.13), PAINT)
	_add_box("Front_Bumper", Vector3(0, 0.57, -1.93), Vector3(1.82, 0.19, 0.22), PAINT)
	_add_box("Carbon_Front_Splitter", Vector3(0, 0.43, -2.04), Vector3(1.9, 0.07, 0.27), DARK)
	_add_box("Front_Grille", Vector3(0, 0.60, -2.08), Vector3(0.64, 0.16, 0.035), DARK)
	_add_box("Rear_Diffuser", Vector3(0, 0.46, 1.96), Vector3(1.75, 0.15, 0.24), DARK)
	for side in [-1.0, 1.0]:
		_add_ellipsoid("LED_Headlamp", Vector3(side * 0.62, 0.77, -1.91), Vector3(0.24, 0.065, 0.12), Color("#d9efff"), true)
		_add_box("Tail_Lamp", Vector3(side * 0.62, 0.76, 1.99), Vector3(0.46, 0.08, 0.055), Color("#ff291d"), true)
		for axle in [-1.30, 1.28]:
			_add_wheel(Vector3(side * 0.98, 0.42, axle))
	for side in [-1.0, 1.0]:
		_add_box("Wing_Support", Vector3(side * 0.60, 1.04, 1.62), Vector3(0.07, 0.30, 0.07), DARK)
	_add_box("Rear_Aero_Wing", Vector3(0, 1.20, 1.66), Vector3(1.62, 0.09, 0.32), DARK)
	_add_box("R_Badge", Vector3(0, 0.77, -2.12), Vector3(0.18, 0.12, 0.035), GOLD)

func _add_sculpted_body_shell() -> void:
	var sections := [
		Vector3(0.78, 0.76, -2.10),
		Vector3(0.92, 0.91, -1.55),
		Vector3(0.98, 0.94, -0.60),
		Vector3(0.94, 0.91, 1.20),
		Vector3(0.76, 0.78, 2.05)
	]
	var rings: Array[PackedVector3Array] = []
	for section in sections:
		var w: float = section.x
		var top: float = section.y
		var z: float = section.z
		var ring := PackedVector3Array([
			Vector3(-w * 0.70, top, z), Vector3(w * 0.70, top, z),
			Vector3(w, top - 0.13, z), Vector3(w, 0.46, z),
			Vector3(w * 0.72, 0.31, z), Vector3(-w * 0.72, 0.31, z),
			Vector3(-w, 0.46, z), Vector3(-w, top - 0.13, z)
		])
		rings.append(ring)
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for section_index in range(rings.size() - 1):
		for point_index in range(8):
			var next_index := (point_index + 1) % 8
			surface.add_vertex(rings[section_index][point_index])
			surface.add_vertex(rings[section_index + 1][point_index])
			surface.add_vertex(rings[section_index + 1][next_index])
			surface.add_vertex(rings[section_index][point_index])
			surface.add_vertex(rings[section_index + 1][next_index])
			surface.add_vertex(rings[section_index][next_index])
	surface.generate_normals()
	var shell := MeshInstance3D.new()
	shell.name = "R01_Hand_Lofted_Aero_Body"
	shell.mesh = surface.commit()
	shell.material_override = _material(PAINT)
	_visual_root.add_child(shell)


func _add_box(label: String, pos: Vector3, dimensions: Vector3, tint: Color, emissive := false) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	mesh_instance.material_override = _material(tint, emissive)
	mesh_instance.position = pos
	_visual_root.add_child(mesh_instance)

func _add_ellipsoid(label: String, pos: Vector3, dimensions: Vector3, tint: Color, emissive := false) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = label
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 24
	mesh.rings = 12
	mesh_instance.mesh = mesh
	mesh_instance.scale = dimensions
	mesh_instance.position = pos
	mesh_instance.material_override = _material(tint, emissive)
	_visual_root.add_child(mesh_instance)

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

func _add_wheel(pos: Vector3) -> void:
	var tire := MeshInstance3D.new()
	tire.name = "Performance_Tire"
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
	rim.name = "Forged_Alloy_Rim"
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
