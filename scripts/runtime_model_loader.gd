extends RefCounted
class_name RuntimeModelLoader

static func load_module_model(path: String, cache_name: String) -> Node3D:
	if not FileAccess.file_exists(path):
		push_warning("Vehicle source missing: " + path)
		return null

	var extension := path.get_extension().to_lower()
	var load_path := path
	if extension == "js":
		var source := FileAccess.get_file_as_string(path)
		var first_single := source.find("'")
		var last_single := source.rfind("'")
		var first_double := source.find('"')
		var last_double := source.rfind('"')
		var first := first_single
		var last := last_single
		if first < 0 or (first_double >= 0 and first_double < first):
			first = first_double
			last = last_double
		if first < 0 or last <= first:
			push_warning("Unsupported JS vehicle wrapper: " + path)
			return null
		var encoded := source.substr(first + 1, last - first - 1).strip_edges()
		var bytes := Marshalls.base64_to_raw(encoded)
		if bytes.size() < 20 or bytes.decode_u32(0) != 0x46546C67:
			push_warning("JS wrapper does not contain a valid GLB payload: " + path)
			return null
		load_path = "user://" + cache_name + ".glb"
		var output := FileAccess.open(load_path, FileAccess.WRITE)
		if output == null:
			push_warning("Could not create temporary GLB: " + load_path)
			return null
		output.store_buffer(bytes)
		output.close()
	elif extension != "glb" and extension != "gltf":
		push_warning("Unsupported vehicle format: " + path)
		return null

	# Prefer Godot's imported PackedScene path for standard GLB/GLTF assets.
	# Keep GLTFDocument as a runtime fallback for source files not imported yet.
	if extension != "js":
		var packed := ResourceLoader.load(load_path) as PackedScene
		if packed != null:
			var instance := packed.instantiate()
			if instance is Node3D:
				return instance as Node3D

	var document := GLTFDocument.new()
	var state := GLTFState.new()
	var error := document.append_from_file(load_path, state)
	if error != OK:
		push_warning("glTF import failed for " + path + " (error " + str(error) + ")")
		return null
	var generated := document.generate_scene(state)
	if generated == null:
		push_warning("glTF scene generation failed for " + path)
		return null
	return generated

static func repair_missing_materials(root: Node) -> int:
	var repaired := 0
	_repair_materials_recursive(root, repaired)
	return repaired

static func _repair_materials_recursive(node: Node, repaired: int) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null:
			var part_name := node.name.to_lower()
			for surface in range(mesh_instance.mesh.get_surface_count()):
				var active := mesh_instance.get_active_material(surface)
				if active == null:
					var fallback := StandardMaterial3D.new()
					if "wheel" in part_name or "tire" in part_name or "rubber" in part_name:
						fallback.albedo_color = Color(0.075, 0.082, 0.09)
						fallback.roughness = 0.92
					elif "glass" in part_name or "window" in part_name:
						fallback.albedo_color = Color(0.045, 0.10, 0.15, 0.88)
						fallback.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
						fallback.metallic = 0.28
						fallback.roughness = 0.16
					elif "light" in part_name or "lamp" in part_name:
						fallback.albedo_color = Color(0.86, 0.78, 0.58)
						fallback.emission_enabled = true
						fallback.emission = Color(0.55, 0.42, 0.22)
					else:
						fallback.albedo_color = Color(0.58, 0.60, 0.63)
						fallback.metallic = 0.42
						fallback.roughness = 0.34
					mesh_instance.set_surface_override_material(surface, fallback)
					repaired += 1
	for child in node.get_children():
		_repair_materials_recursive(child, repaired)

static func fit_model_to_length(model: Node3D, target_length: float) -> void:
	var bounds := _bounds(model, Transform3D.IDENTITY)
	var horizontal_span := maxf(bounds.size.x, bounds.size.z)
	if horizontal_span < 0.0001 or bounds.size.y < 0.0001:
		push_warning("Vehicle model has no measurable 3D mesh bounds.")
		return

	# Normalize by the vehicle's horizontal footprint, not by its tallest axis.
	# This prevents wings/spoilers or tall accessories from making the car tiny.
	var factor := target_length / horizontal_span
	# Some uploaded GLBs have a vertical span almost as large as their length.
	# Compress only excessive height to a believable vehicle silhouette while
	# preserving the original horizontal footprint and texture coordinates.
	var source_height_ratio := bounds.size.y / horizontal_span
	var vertical_factor := minf(1.0, 0.44 / maxf(source_height_ratio, 0.001))
	model.scale = Vector3(factor, factor * vertical_factor, factor)

	# Center the car left/right and front/back, and ground it after vertical fit.
	model.position = Vector3(
		-(bounds.position.x + bounds.size.x * 0.5) * factor,
		-bounds.position.y * factor * vertical_factor,
		-(bounds.position.z + bounds.size.z * 0.5) * factor
	)

static func _bounds(node: Node, parent_transform: Transform3D) -> AABB:
	var result := AABB()
	var found := false
	var node_transform := Transform3D.IDENTITY
	if node is Node3D:
		node_transform = (node as Node3D).transform
	var world_transform := parent_transform * node_transform

	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh != null:
			result = world_transform * mesh_instance.mesh.get_aabb()
			found = true

	for child in node.get_children():
		var child_bounds := _bounds(child, world_transform)
		if child_bounds.size.length() > 0.00001:
			result = result.merge(child_bounds) if found else child_bounds
			found = true
	return result
