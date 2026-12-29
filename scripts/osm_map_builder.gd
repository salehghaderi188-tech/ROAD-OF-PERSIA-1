extends RefCounted
class_name OSMMapBuilder

const METERS_PER_DEGREE := 111320.0
const ROAD_CLASSES := {
	"motorway": {"width": 11.0, "color": Color(0.28, 0.3, 0.32)},
	"trunk": {"width": 9.0, "color": Color(0.3, 0.32, 0.34)},
	"primary": {"width": 7.0, "color": Color(0.33, 0.34, 0.36)},
	"secondary": {"width": 5.5, "color": Color(0.36, 0.37, 0.38)},
	"local": {"width": 3.5, "color": Color(0.39, 0.39, 0.38)}
}

static func load_file(parent: Node3D, path: String, origin_lat: float, origin_lon: float, extent: float) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"roads": 0, "buildings": 0, "waterways": 0}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Cannot open OSM map data: " + path)
		return {"roads": 0, "buildings": 0, "waterways": 0}
	var parser := JSON.new()
	var error := parser.parse(file.get_as_text())
	if error != OK:
		push_error("Invalid OSM GeoJSON at %s: %s" % [path, parser.get_error_message()])
		return {"roads": 0, "buildings": 0, "waterways": 0}
	var collection: Dictionary = parser.data
	if not collection.get("features") is Array:
		push_error("OSM GeoJSON has no feature array: " + path)
		return {"roads": 0, "buildings": 0, "waterways": 0}
	return build(parent, collection.features, origin_lat, origin_lon, extent)

static func build(parent: Node3D, features: Array, origin_lat: float, origin_lon: float, extent: float) -> Dictionary:
	var longitude_scale := cos(deg_to_rad(origin_lat)) * METERS_PER_DEGREE
	var road_transforms := {"motorway": [], "trunk": [], "primary": [], "secondary": [], "local": []}
	var building_transforms: Array[Transform3D] = []
	var water_transforms: Array[Transform3D] = []
	var road_count := 0
	var building_count := 0
	var water_count := 0

	for feature in features:
		if not feature is Dictionary:
			continue
		var properties: Dictionary = feature.get("properties", {})
		var geometry: Dictionary = feature.get("geometry", {})
		var coordinates = geometry.get("coordinates", [])
		if geometry.get("type") == "LineString" and coordinates is Array:
			var highway := str(properties.get("highway", ""))
			var is_waterway := not str(properties.get("waterway", "")).is_empty()
			var road_class := classify_road(highway)
			for index in range(coordinates.size() - 1):
				var start := project(coordinates[index], origin_lat, origin_lon, longitude_scale)
				var finish := project(coordinates[index + 1], origin_lat, origin_lon, longitude_scale)
				var midpoint := (start + finish) * 0.5
				if absf(midpoint.x) > extent or absf(midpoint.z) > extent:
					continue
				var transform := segment_transform(start, finish, 2.5 if is_waterway else ROAD_CLASSES[road_class].width, 0.08 if is_waterway else 0.1)
				if is_waterway:
					water_transforms.append(transform)
					water_count += 1
				elif not highway.is_empty():
					road_transforms[road_class].append(transform)
					road_count += 1
		elif geometry.get("type") == "Polygon" and coordinates is Array and not coordinates.is_empty():
			var is_building := not str(properties.get("building", "")).is_empty()
			var is_water := str(properties.get("natural", "")) == "water" or str(properties.get("water", "")) == "lake"
			if not is_building and not is_water:
				continue
			var ring = coordinates[0]
			if not ring is Array or ring.size() < 4:
				continue
			var bounds := projected_bounds(ring, origin_lat, origin_lon, longitude_scale)
			if absf(bounds.position.x) > extent or absf(bounds.position.y) > extent:
				continue
			if bounds.size.x < 1.5 or bounds.size.y < 1.5:
				continue
			var height := 0.12 if is_water else building_height(properties)
			var size := Vector3(clampf(bounds.size.x, 2.0, 60.0), height, clampf(bounds.size.y, 2.0, 60.0))
			var center := Vector3(bounds.position.x, -0.3 + height * 0.5, bounds.position.y)
			var transform := Transform3D(Basis().scaled(size), center)
			if is_water:
				water_transforms.append(transform)
				water_count += 1
			else:
				building_transforms.append(transform)
				building_count += 1

	for road_class in ROAD_CLASSES:
		add_multimesh(parent, "OSM_" + road_class, road_transforms[road_class], ROAD_CLASSES[road_class].color, 1)
	add_multimesh(parent, "OSM_Buildings", building_transforms, Color(0.48, 0.46, 0.42), 1)
	add_multimesh(parent, "OSM_Waterways", water_transforms, Color(0.08, 0.28, 0.4, 0.78), 2)
	return {"roads": road_count, "buildings": building_count, "waterways": water_count}

static func classify_road(highway: String) -> String:
	if highway in ["motorway", "motorway_link"]:
		return "motorway"
	if highway in ["trunk", "trunk_link"]:
		return "trunk"
	if highway in ["primary", "primary_link"]:
		return "primary"
	if highway in ["secondary", "secondary_link", "tertiary"]:
		return "secondary"
	return "local"

static func project(coordinate: Array, origin_lat: float, origin_lon: float, longitude_scale: float) -> Vector3:
	var lon := float(coordinate[0])
	var lat := float(coordinate[1])
	return Vector3((lon - origin_lon) * longitude_scale, -0.18, -(lat - origin_lat) * METERS_PER_DEGREE)

static func projected_bounds(ring: Array, origin_lat: float, origin_lon: float, longitude_scale: float) -> Rect2:
	var minimum := Vector2(INF, INF)
	var maximum := Vector2(-INF, -INF)
	for coordinate in ring:
		var point := project(coordinate, origin_lat, origin_lon, longitude_scale)
		minimum.x = minf(minimum.x, point.x)
		minimum.y = minf(minimum.y, point.z)
		maximum.x = maxf(maximum.x, point.x)
		maximum.y = maxf(maximum.y, point.z)
	return Rect2(minimum, maximum - minimum)

static func segment_transform(start: Vector3, finish: Vector3, width: float, thickness: float) -> Transform3D:
	var delta := finish - start
	var basis := Basis(Vector3.UP, atan2(delta.x, delta.z)).scaled(Vector3(width, thickness, delta.length()))
	return Transform3D(basis, (start + finish) * 0.5)

static func building_height(properties: Dictionary) -> float:
	var explicit_height := str(properties.get("height", "")).strip_edges().trim_suffix(" m")
	if explicit_height.is_valid_float():
		return clampf(explicit_height.to_float(), 3.0, 80.0)
	var levels := str(properties.get("building:levels", "")).strip_edges()
	if levels.is_valid_int():
		return clampf(levels.to_int() * 3.2, 3.0, 80.0)
	return 8.0

static func add_multimesh(parent: Node3D, node_name: String, transforms: Array, color: Color, material_type: int):
	if transforms.is_empty():
		return
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE
	multimesh.mesh = mesh
	multimesh.instance_count = transforms.size()
	for index in transforms.size():
		multimesh.set_instance_transform(index, transforms[index])
	var instance := MultiMeshInstance3D.new()
	instance.name = node_name
	instance.multimesh = multimesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88 if material_type == 1 else 0.22
	material.metallic = 0.08 if material_type == 2 else 0.0
	if material_type == 2:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	instance.material_override = material
	parent.add_child(instance)
