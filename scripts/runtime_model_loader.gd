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

static func fit_model_to_length(model: Node3D, target_length: float) -> void:
	# Vehicle source files are unit-normalized. Uniform scaling makes the body
	# nearly square and too wide. Fit to realistic vehicle dimensions instead.
	fit_model_to_dimensions(model, target_length * 0.45, target_length * 0.30, target_length)

static func fit_model_to_dimensions(model: Node3D, target_width: float, target_height: float, target_length: float) -> void:
	var bounds := _bounds(model, Transform3D.IDENTITY)
	if bounds.size.x < 0.0001 or bounds.size.y < 0.0001 or bounds.size.z < 0.0001:
		push_warning("Vehicle model has no measurable 3D mesh bounds.")
		return

	# Source GLBs use X=width, Y=height, Z=length. Per-axis fitting corrects
	# the near-cubic unit bounds while keeping the car grounded and centered.
	var fit_scale := Vector3(
		target_width / bounds.size.x,
		target_height / bounds.size.y,
		target_length / bounds.size.z
	)
	model.scale = fit_scale
	model.position = Vector3(
		-(bounds.position.x + bounds.size.x * 0.5) * fit_scale.x,
		-bounds.position.y * fit_scale.y,
		-(bounds.position.z + bounds.size.z * 0.5) * fit_scale.z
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
