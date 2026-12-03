extends RefCounted
class_name RuntimeModelLoader
static func load_module_model(path: String,cache_name: String) -> Node3D:
	if not FileAccess.file_exists(path):
		push_warning("Model source missing: "+path)
		return null
	var source := FileAccess.get_file_as_string(path)
	var first := source.find("'")
	var last := source.rfind("'")
	if first<0 or last<=first:
		push_warning("Unsupported model module: "+path)
		return null
	var bytes := Marshalls.base64_to_raw(source.substr(first+1,last-first-1))
	if bytes.is_empty():
		push_warning("Could not decode GLB module: "+path)
		return null
	var cache := "user://"+cache_name+".glb"
	var file := FileAccess.open(cache,FileAccess.WRITE)
	if file==null:
		return null
	file.store_buffer(bytes)
	file.close()
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_file(cache,state)
	if err!=OK:
		push_warning("GLB import failed: "+str(err))
		return null
	return doc.generate_scene(state)

static func fit_model_to_length(model: Node3D,target: float) -> void:
	var bounds := _bounds(model,Transform3D.IDENTITY)
	if bounds.size.length()<0.0001:
		return
	var longest := maxf(bounds.size.x,maxf(bounds.size.y,bounds.size.z))
	if longest<0.0001:
		return
	var factor := target/longest
	model.scale=Vector3.ONE*factor
	var center := bounds.position+bounds.size*0.5
	model.position=-center*factor

static func _bounds(node: Node,parent: Transform3D) -> AABB:
	var result := AABB()
	var found := false
	if node is MeshInstance3D and node.mesh:
		result=(parent*node.transform)*node.mesh.get_aabb()
		found=true
	for child in node.get_children():
		if child is Node3D:
			var b := _bounds(child,parent*(node.transform if node is Node3D else Transform3D.IDENTITY))
			if b.size.length()>0.00001:
				result=result.merge(b) if found else b
				found=true
	return result
