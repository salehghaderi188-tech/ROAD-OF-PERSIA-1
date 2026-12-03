extends RefCounted
class_name RuntimeModelLoader

static func load_module_model(source_path: String, cache_name: String) -> Node3D:
	if not FileAccess.file_exists(source_path):
		push_warning("Model source missing: " + source_path)
		return null
	var source := FileAccess.get_file_as_string(source_path)
	var first_quote := source.find("'")
	var last_quote := source.rfind("'")
	if first_quote < 0 or last_quote <= first_quote:
		push_warning("Unsupported model module: " + source_path)
		return null
	var encoded := source.substr(first_quote + 1, last_quote - first_quote - 1)
	var bytes := Marshalls.base64_to_raw(encoded)
	if bytes.is_empty():
		push_warning("Could not decode model: " + source_path)
		return null
	var cache_path := "user://" + cache_name + ".glb"
	var file := FileAccess.open(cache_path, FileAccess.WRITE)
	if file == null:
		push_warning("Could not write model cache.")
		return null
	file.store_buffer(bytes)
	file.close()
	var document := GLTFDocument.new()
	var state := GLTFState.new()
	var error := document.append_from_file(cache_path, state)
	if error != OK:
		push_warning("GLB import failed: " + str(error))
		return null
	var instance := document.generate_scene(state)
	if instance == null:
		push_warning("Could not create 3D model scene.")
		return null
	return instance

static func fit_model_to_length(model: Node3D, target_length: float) -> void:
	var bounds := _combined_bounds(model, Transform3D.IDENTITY)
	var largest := maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
	if largest > 0.0001:
		var factor := target_length / largest
		model.scale = Vector3.ONE * factor
	model.position = Vector3.ZERO

static func _combined_bounds(node: Node, parent_transform: Transform3D) -> AABB:
	var result := AABB()
	var has_bounds := false
	if node is MeshInstance3D and node.mesh:
		var local_box: AABB = node.mesh.get_aabb()
		var transformed := parent_transform * node.transform
		var box := transformed * local_box
		result = box
		has_bounds = true
	for child in node.get_children():
		if child is Node3D:
			var child_box := _combined_bounds(child, parent_transform * (node.transform if node is Node3D else Transform3D.IDENTITY))
			if child_box.size.length() > 0.00001:
				result = result.merge(child_box) if has_bounds else child_box
				has_bounds = true
	return result
