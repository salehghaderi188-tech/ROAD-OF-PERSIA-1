extends Node3D
## Imports a clipped GeoJSON export derived from OpenStreetMap.
## Coordinates are [longitude, latitude]. Keep the source extract small for mobile.
@export_file("*.geojson", "*.json") var source_file := "res://data/tehran_alborz.geojson"
@export var origin_latitude := 35.7000
@export var origin_longitude := 51.4000
@export var max_feature_count := 12000
@export var build_road_collision := true

const EARTH_METERS_PER_DEGREE := 111320.0
const ROAD_WIDTHS := {
	"motorway": 12.0, "trunk": 10.0, "primary": 8.5, "secondary": 7.0,
	"tertiary": 6.0, "residential": 5.0, "unclassified": 4.5,
	"service": 3.5, "living_street": 4.0
}
var road_material: StandardMaterial3D
var building_materials: Array[StandardMaterial3D] = []
var loaded_feature_count := 0
var loaded_road_segments := 0
var loaded_buildings := 0

func _ready() -> void:
	road_material = _make_material(Color("#34383d"))
	for tint in [Color("#77736d"), Color("#8a8177"), Color("#a09689"), Color("#5c6268")]:
		building_materials.append(_make_material(tint))
	_load_geojson()

func _load_geojson() -> void:
	if not FileAccess.file_exists(source_file):
		push_warning("OSM map extract missing: " + source_file + ". Add a clipped GeoJSON export to enable the real map.")
		return
	var file := FileAccess.open(source_file, FileAccess.READ)
	if file == null:
		push_error("Cannot read map extract: " + source_file)
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("features"):
		push_error("Map extract must be a GeoJSON FeatureCollection.")
		return
	var features: Array = parsed["features"]
	var count := mini(features.size(), max_feature_count)
	var built_roads := 0
	var built_buildings := 0
	for index in range(count):
		var feature: Dictionary = features[index]
		var geometry: Dictionary = feature.get("geometry", {})
		var properties: Dictionary = feature.get("properties", {})
		if geometry.is_empty():
			continue
		var kind := str(properties.get("highway", ""))
		if not kind.is_empty():
			built_roads += _build_road_geometry(str(geometry.get("type", "")), geometry.get("coordinates", null), kind)
		elif properties.has("building") and str(properties.get("building")) != "no":
			built_buildings += _build_building_geometry(str(geometry.get("type", "")), geometry.get("coordinates", null), properties)
	loaded_road_segments = built_roads
	loaded_buildings = built_buildings
	loaded_feature_count = built_roads + built_buildings
	print("OSM map loaded: ", built_roads, " road segments, ", built_buildings, " buildings.")

func _project(lon: float, lat: float) -> Vector3:
	var cos_lat := cos(deg_to_rad(origin_latitude))
	var east := (lon - origin_longitude) * EARTH_METERS_PER_DEGREE * cos_lat
	var north := (lat - origin_latitude) * EARTH_METERS_PER_DEGREE
	return Vector3(east, 0.0, -north)

func _coordinates_to_points(raw: Array) -> PackedVector3Array:
	var points := PackedVector3Array()
	for coordinate in raw:
		if coordinate is Array and coordinate.size() >= 2:
			points.append(_project(float(coordinate[0]), float(coordinate[1])))
	return points

func _build_road_geometry(geometry_type: String, coordinates: Variant, highway: String) -> int:
	var lines: Array = []
	if geometry_type == "LineString":
		lines.append(coordinates)
	elif geometry_type == "MultiLineString" and coordinates is Array:
		lines = coordinates
	else:
		return 0
	var width := float(ROAD_WIDTHS.get(highway, 4.0))
	var made := 0
	for line in lines:
		if not line is Array or line.size() < 2:
			continue
		var points := _coordinates_to_points(line)
		if points.size() < 2:
			continue
		var mesh := _make_ribbon(points, width)
		if mesh == null:
			continue
		var road := MeshInstance3D.new()
		road.name = "OSM_Road_" + highway
		road.mesh = mesh
		road.material_override = road_material
		add_child(road)
		if build_road_collision:
			road.create_trimesh_collision()
		made += 1
	return made

func _make_ribbon(points: PackedVector3Array, width: float) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in range(points.size() - 1):
		var start := points[index]
		var finish := points[index + 1]
		var direction := Vector2(finish.x - start.x, finish.z - start.z)
		if direction.length_squared() < 0.01:
			continue
		direction = direction.normalized()
		var side := Vector3(-direction.y, 0.0, direction.x) * width * 0.5
		var a := start + side
		var b := start - side
		var c := finish + side
		var d := finish - side
		surface.set_uv(Vector2(0, 0)); surface.add_vertex(a)
		surface.set_uv(Vector2(0, 1)); surface.add_vertex(c)
		surface.set_uv(Vector2(1, 0)); surface.add_vertex(b)
		surface.set_uv(Vector2(1, 0)); surface.add_vertex(b)
		surface.set_uv(Vector2(0, 1)); surface.add_vertex(c)
		surface.set_uv(Vector2(1, 1)); surface.add_vertex(d)
	if surface.get_vertex_array().is_empty():
		return null
	surface.generate_normals()
	return surface.commit()

func _build_building_geometry(geometry_type: String, coordinates: Variant, properties: Dictionary) -> int:
	var rings: Array = []
	if geometry_type == "Polygon" and coordinates is Array and not coordinates.is_empty():
		rings.append(coordinates[0])
	elif geometry_type == "MultiPolygon" and coordinates is Array:
		for polygon in coordinates:
			if polygon is Array and not polygon.is_empty():
				rings.append(polygon[0])
	else:
		return 0
	var height := _building_height(properties)
	var made := 0
	for ring in rings:
		if not ring is Array or ring.size() < 4:
			continue
		var points := _coordinates_to_points(ring)
		if points.size() > 2 and points[0].distance_to(points[points.size() - 1]) < 0.1:
			points.remove_at(points.size() - 1)
		if points.size() < 3:
			continue
		var polygon := PackedVector2Array()
		for point in points:
			polygon.append(Vector2(point.x, point.z))
		var indices := Geometry2D.triangulate_polygon(polygon)
		if indices.is_empty():
			continue
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for tri in range(0, indices.size(), 3):
			for corner in range(3):
				var p: Vector3 = points[indices[tri + corner]]
				surface.add_vertex(Vector3(p.x, height, p.z))
		for index in range(points.size()):
			var next := (index + 1) % points.size()
			var a := points[index]
			var b := points[next]
			surface.add_vertex(Vector3(a.x, 0, a.z))
			surface.add_vertex(Vector3(b.x, 0, b.z))
			surface.add_vertex(Vector3(b.x, height, b.z))
			surface.add_vertex(Vector3(a.x, 0, a.z))
			surface.add_vertex(Vector3(b.x, height, b.z))
			surface.add_vertex(Vector3(a.x, height, a.z))
		surface.generate_normals()
		var instance := MeshInstance3D.new()
		instance.name = "OSM_Building"
		instance.mesh = surface.commit()
		instance.material_override = building_materials[made % building_materials.size()]
		add_child(instance)
		made += 1
	return made

func _building_height(properties: Dictionary) -> float:
	if properties.has("height"):
		var raw := str(properties["height"]).replace("m", "").strip_edges()
		if raw.is_valid_float():
			return clampf(raw.to_float(), 3.0, 180.0)
	if properties.has("building:levels"):
		return clampf(float(properties["building:levels"]) * 3.2, 3.0, 180.0)
	return 9.0

func _make_material(tint: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.88
	return material
