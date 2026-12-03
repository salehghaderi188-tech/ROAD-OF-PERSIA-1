extends RefCounted
class_name RuntimeModelLoader

static func load_module_model(path: String, cache_name: String) -> Node3D:
	if not FileAccess.file_exists(path):
		push_warning("Vehicle source missing: " + path)
		return null

	var load_path := path
	if path.get_extension().to_lower() == "js":
		var source := FileAccess.get_file_as_string(path)
		var first := source.find("'")
		var last := source.rfind("'")
		if first < 0 or last <= first:
			push_warning("Unsupported JS vehicle wrapper: " + path)
			return null
		var encoded := source.substr(first + 1, last - first - 1)
		var bytes := Marshalls.base64_to_raw(encoded)
		if bytes.size() < 12 or bytes.decode_u32(0) != 0x46546C67:
			push_warning("JS wrapper does not contain a valid GLB payload: " + path)
			return null
		load_path = "user://" + cache_name + ".glb"
		var output := FileAccess.open(load_path, FileAccess.WRITE)
		if output == null:
			push_warning("Could not create temporary GLB: " + load_path)
			return null
		output.store_buffer(bytes)
		output.close()
	elif path.get_extension().to_lower() != "glb" and path.get_extension().to_lower() != "gltf":
		push_warning("Unsupported vehicle format: " + path)
		return null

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
	var bounds := _bounds(model, Transform3D.IDENTITY)
	var longest := maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
	if longest < 0.0001:
		push_warning("Vehicle model has no measurable mesh bounds.")
		return
	var factor := target_length / longest
	model.scale = Vector3.ONE * factor
	model.position = -(bounds.position + bounds.size * 0.5) * factor

static func _bounds(node: Node, parent_transform: Transform3D) -> AABB:
	var result := AABB()
	var found := false
	var node_transform := Transform3D.IDENTITY
	if node is Node3D:
		node_transform = node.transform
	if node is MeshInstance3D and node.mesh != null:
		result = (parent_transform * node_transform) * node.mesh.get_aabb()
		found = true
	for child in node.get_children():
		if child is Node3D:
			var child_bounds := _bounds(child, parent_transform * node_transform)
			if child_bounds.size.length() > 0.00001:
				result = result.merge(child_bounds) if found else child_bounds
				found = true
	return result
