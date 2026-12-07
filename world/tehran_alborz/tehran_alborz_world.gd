extends Node3D
# Procedural Season 1 environment blockout.
# All dimensions are in meters. Road geometry is a connected, drivable corridor;
# the route is a production blockout and is not claimed to be surveyed geography.

const ZONE_LENGTH := 420.0
const ROAD_Y := -0.18
const ASPHALT := Color(0.105, 0.115, 0.12)
const LANE_PAINT := Color(0.91, 0.86, 0.72)
const METAL := Color(0.20, 0.23, 0.24)

const ZONES := [
	{"id":"central_tehran","title":"CENTRAL TEHRAN","kind":"urban","start_x":0.0,"end_x":0.0,"width":20.0,"start_z":-560.0},
	{"id":"north_tehran","title":"NORTH TEHRAN","kind":"hillside","start_x":0.0,"end_x":18.0,"width":18.0,"start_z":-980.0},
	{"id":"east_tehran","title":"EAST TEHRAN","kind":"suburban","start_x":18.0,"end_x":36.0,"width":18.0,"start_z":-1400.0},
	{"id":"west_tehran","title":"WEST TEHRAN","kind":"highway","start_x":36.0,"end_x":25.0,"width":24.0,"start_z":-1820.0},
	{"id":"karaj_corridor","title":"TEHRAN - KARAJ","kind":"highway","start_x":25.0,"end_x":8.0,"width":26.0,"start_z":-2240.0},
	{"id":"alborz_foothills","title":"ALBORZ FOOTHILLS","kind":"foothills","start_x":8.0,"end_x":-12.0,"width":16.0,"start_z":-2660.0},
	{"id":"alborz_pass","title":"ALBORZ MOUNTAIN PASS","kind":"mountain","start_x":-12.0,"end_x":8.0,"width":13.0,"start_z":-3080.0}
]

func build_world() -> void:
	for i in range(ZONES.size()):
		var zone: Dictionary = ZONES[i]
		_build_zone(zone, i)

func _build_zone(zone: Dictionary, index: int) -> void:
	var start := Vector3(float(zone.start_x), 0.0, float(zone.start_z))
	var finish := Vector3(float(zone.end_x), 0.0, float(zone.start_z) - ZONE_LENGTH)
	var center := (start + finish) * 0.5
	var delta := finish - start
	var length := delta.length()
	var angle := atan2(-delta.x, -delta.z)
	var width := float(zone.width)
	if str(zone.kind) == "mountain":
		var pass_points := [
			Vector3(float(zone.start_x), 0.0, float(zone.start_z)),
			Vector3(-25.0, 0.0, float(zone.start_z) - 105.0),
			Vector3(20.0, 0.0, float(zone.start_z) - 210.0),
			Vector3(-18.0, 0.0, float(zone.start_z) - 315.0),
			Vector3(float(zone.end_x), 0.0, float(zone.start_z) - ZONE_LENGTH)
		]
		for segment_index in range(pass_points.size() - 1):
			_build_road_between(pass_points[segment_index], pass_points[segment_index + 1], width, str(zone.id) + "_switchback_" + str(segment_index))
	else:
		_build_road(center, length, width, angle, str(zone.id))
	_build_road_details(center, length, width, angle, index)
	_build_sign(center, width, angle, str(zone.title), index)
	_build_traffic_sign(center, width, angle, str(zone.kind), index)
	if str(zone.kind) == "urban":
		_build_urban_street_furniture(center, width, angle)
	_build_environment_props(center, length, width, angle, str(zone.kind), index)
	_build_zone_landmarks(center, length, angle, str(zone.kind), index)

func _build_road_between(start: Vector3, finish: Vector3, width: float, road_id: String) -> void:
	var center := (start + finish) * 0.5
	var delta := finish - start
	var angle := atan2(-delta.x, -delta.z)
	_build_road(center, delta.length(), width, angle, road_id)
	_build_road_details(center, delta.length(), width, angle, 6)

func _local_point(center: Vector3, angle: float, x: float, z: float, y: float = 0.0) -> Vector3:
	var right := Vector3(cos(angle), 0.0, -sin(angle))
	var forward := Vector3(-sin(angle), 0.0, -cos(angle))
	return center + right * x + forward * z + Vector3.UP * y

func _build_road(center: Vector3, length: float, width: float, angle: float, zone_id: String) -> void:
	var body := StaticBody3D.new()
	body.name = "Road_" + zone_id
	var road_mesh := BoxMesh.new()
	road_mesh.size = Vector3(width, 0.34, length + 2.0)
	var road := MeshInstance3D.new()
	road.mesh = road_mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = ASPHALT
	material.roughness = 0.96
	material.metallic = 0.02
	road.material_override = material
	body.add_child(road)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = road_mesh.size
	collision.shape = shape
	body.add_child(collision)
	body.position = Vector3(center.x, ROAD_Y, center.z)
	body.rotation.y = angle
	add_child(body)

func _build_road_details(center: Vector3, length: float, width: float, angle: float, index: int) -> void:
	var shoulder_color := Color(0.32, 0.31, 0.28) if index >= 5 else Color(0.35, 0.36, 0.35)
	for side in [-1.0, 1.0]:
		_add_box("RoadShoulder", _local_point(center, angle, side * (width * 0.5 + 1.1), 0.0, -0.02), Vector3(2.2, 0.22, length), shoulder_color, angle, true)
		_add_box("EdgeLine", _local_point(center, angle, side * (width * 0.5 - 0.45), 0.0, 0.025), Vector3(0.13, 0.025, length), LANE_PAINT, angle, false)
		if index >= 3:
			for z in range(-int(length * 0.5) + 12, int(length * 0.5), 12):
				_add_box("ReflectiveMarker", _local_point(center, angle, side * (width * 0.5 + 0.15), float(z), 0.035), Vector3(0.18, 0.04, 0.55), Color(0.95, 0.72, 0.34), angle, false)
	var lane_count := 2 if width < 22.0 else 3
	for lane in range(1, lane_count):
		var lane_x := -width * 0.5 + width * float(lane) / float(lane_count)
		for z in range(-int(length * 0.5) + 8, int(length * 0.5), 16):
			_add_box("DashedLaneMarking", _local_point(center, angle, lane_x, float(z), 0.035), Vector3(0.14, 0.025, 7.0), LANE_PAINT, angle, false)
	if index >= 3:
		for side in [-1.0, 1.0]:
			for z in range(-int(length * 0.5) + 18, int(length * 0.5), 24):
				_build_guardrail(_local_point(center, angle, side * (width * 0.5 + 1.2), float(z)), angle)

func _build_guardrail(position: Vector3, angle: float) -> void:
	var rail_color := StandardMaterial3D.new()
	rail_color.albedo_color = METAL
	rail_color.metallic = 0.72
	rail_color.roughness = 0.42
	_add_box("GuardrailPost", position + Vector3(0.0, 0.52, 0.0), Vector3(0.12, 1.05, 0.16), Color(0.25, 0.27, 0.28), angle, true)
	_add_box("GuardrailBeam", position + Vector3(0.0, 0.95, 0.0), Vector3(0.18, 0.22, 24.0), Color(0.56, 0.59, 0.58), angle, false)

func _build_sign(center: Vector3, width: float, angle: float, title_text: String, index: int) -> void:
	var side := -1.0 if index % 2 == 0 else 1.0
	var sign_position := _local_point(center, angle, side * (width * 0.5 + 5.0), -145.0)
	_add_box("RoadSignPole", sign_position + Vector3(0.0, 2.4, 0.0), Vector3(0.16, 4.8, 0.16), METAL, angle, true)
	var board_color := Color(0.04, 0.28, 0.19) if index < 4 else Color(0.05, 0.22, 0.34)
	_add_box("RoadSignBoard", sign_position + Vector3(0.0, 4.5, 0.0), Vector3(4.8, 1.65, 0.16), board_color, angle, false)
	var label := Label3D.new()
	label.name = "RegionSignText_%02d" % index
	label.text = title_text
	label.font_size = 48
	label.pixel_size = 0.012
	label.modulate = Color(0.96, 0.97, 0.90)
	label.position = sign_position + Vector3(0.0, 4.5, 0.11)
	label.rotation.y = angle
	label.outline_size = 8
	add_child(label)
	var distance := Label3D.new()
	distance.text = "SEASON 01  /  ROUTE %02d" % (index + 1)
	distance.font_size = 24
	distance.pixel_size = 0.012
	distance.modulate = Color(0.98, 0.82, 0.48)
	distance.position = sign_position + Vector3(0.0, 3.95, 0.12)
	distance.rotation.y = angle
	add_child(distance)

func _build_environment_props(center: Vector3, length: float, width: float, angle: float, kind: String, index: int) -> void:
	for side in [-1.0, 1.0]:
		for z in range(-int(length * 0.5) + 28, int(length * 0.5) - 12, 58):
			var x: float = float(side) * (width * 0.5 + 13.0 + float((z + 900) % 3) * 2.0)
			var p := _local_point(center, angle, x, float(z))
			match kind:
				"urban":
					_build_building(p, 8.0 + float(abs(z) % 5), 18.0, index + z)
					_build_streetlight(_local_point(center, angle, side * (width * 0.5 + 2.2), float(z) - 18.0), angle)
				"hillside":
					_build_building(p, 5.0 + float(abs(z) % 4), 14.0, index + z)
					_build_tree(_local_point(center, angle, x + side * 5.0, float(z) + 12.0), 0.8)
				"suburban":
					if abs(z) % 2 == 0:
						_build_building(p, 4.0 + float(abs(z) % 3), 13.0, index + z)
					else:
						_build_tree(p, 0.7)
				"highway":
					_build_tree(p, 0.55)
					_build_roadside_lamp(_local_point(center, angle, side * (width * 0.5 + 3.0), float(z)), angle)
				"foothills":
					_build_rock(p, 1.0 + float(abs(z) % 3) * 0.35, index)
					if abs(z) % 3 == 0:
						_build_tree(p + Vector3(side * 4.0, 0.0, 6.0), 0.55)
				"mountain":
					_build_rock(p, 1.4 + float(abs(z) % 4) * 0.45, index)
					_build_rock(p + Vector3(side * 5.0, 0.0, 9.0), 0.8, index + 1)
					if abs(z) % 4 == 0:
						_build_mountain_marker(p, angle)

func _build_building(position: Vector3, floors: float, depth: float, seed_value: int) -> void:
	var width := 9.0 + float(abs(seed_value) % 5)
	var height := floors * 3.1
	var palette := [Color(0.55,0.49,0.41), Color(0.39,0.43,0.46), Color(0.61,0.57,0.49), Color(0.34,0.37,0.39)]
	var color: Color = palette[abs(seed_value) % palette.size()]
	_add_box("FacadeBuilding", position + Vector3(0.0, height * 0.5, 0.0), Vector3(width, height, depth), color, 0.0, true)
	var window_material := Color(0.055, 0.10, 0.14)
	for floor_index in range(int(floors)):
		for window_index in range(4):
			var wx := -width * 0.36 + float(window_index) * width * 0.24
			var wy := 1.35 + float(floor_index) * 3.1
			_add_box("FacadeWindow", position + Vector3(wx, wy, depth * 0.5 + 0.06), Vector3(1.55, 1.25, 0.10), window_material, 0.0, false)
			_add_box("WindowSill", position + Vector3(wx, wy - 0.68, depth * 0.5 + 0.09), Vector3(1.72, 0.10, 0.16), color.lightened(0.12), 0.0, false)
		if floor_index % 2 == 1 and floor_index < int(floors) - 1:
			_add_box("BalconySlab", position + Vector3(0.0, 0.55 + float(floor_index) * 3.1, depth * 0.5 + 0.42), Vector3(width * 0.82, 0.14, 0.72), color.darkened(0.12), 0.0, false)
			_add_box("BalconyRail", position + Vector3(0.0, 1.05 + float(floor_index) * 3.1, depth * 0.5 + 0.72), Vector3(width * 0.82, 0.10, 0.10), METAL, 0.0, false)
	_add_box("GroundFloorShopfront", position + Vector3(0.0, 1.25, depth * 0.5 + 0.08), Vector3(width * 0.72, 2.35, 0.12), Color(0.035, 0.075, 0.09), 0.0, false)
	_add_box("GroundFloorSignboard", position + Vector3(0.0, 2.85, depth * 0.5 + 0.16), Vector3(width * 0.68, 0.42, 0.12), Color(0.12, 0.30, 0.24), 0.0, false)
	_add_box("RoofRim", position + Vector3(0.0, height + 0.2, 0.0), Vector3(width + 0.3, 0.4, depth + 0.3), color.darkened(0.18), 0.0, false)
	_add_cylinder("RoofWaterTank", position + Vector3(width * 0.24, height + 1.0, -depth * 0.18), 0.65, 0.65, 1.4, Color(0.28,0.32,0.34))

func _build_tree(position: Vector3, scale_value: float) -> void:
	_add_cylinder("TreeTrunk", position + Vector3(0.0, 1.25 * scale_value, 0.0), 0.16 * scale_value, 0.22 * scale_value, 2.5 * scale_value, Color(0.24,0.16,0.11))
	_add_sphere("TreeCanopy", position + Vector3(0.0, 3.0 * scale_value, 0.0), Vector3(1.25,1.5,1.2) * scale_value, Color(0.10,0.24,0.15))

func _build_streetlight(position: Vector3, angle: float) -> void:
	_add_cylinder("StreetLightPole", position + Vector3(0.0, 3.4, 0.0), 0.05, 0.08, 6.8, METAL)
	_add_box("StreetLightArm", position + Vector3(0.0, 6.7, -0.55), Vector3(0.9,0.08,0.12), METAL, angle, false)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0,0.76,0.48)
	light.light_energy = 0.55
	light.omni_range = 10.0
	light.position = position + Vector3(0.0,6.55,-1.0)
	add_child(light)

func _build_roadside_lamp(position: Vector3, angle: float) -> void:
	_build_streetlight(position, angle)

func _build_rock(position: Vector3, scale_value: float, seed_value: int) -> void:
	var rock := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 1.7
	rock.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.31,0.30,0.27) if seed_value % 2 == 0 else Color(0.39,0.36,0.31)
	material.roughness = 1.0
	rock.material_override = material
	rock.scale = Vector3(scale_value * 1.35, scale_value, scale_value * 1.15)
	rock.position = position + Vector3(0.0, 0.55 * scale_value, 0.0)
	add_child(rock)

func _build_mountain_marker(position: Vector3, angle: float) -> void:
	_add_box("MountainChevronPost", position + Vector3(0.0,0.75,0.0), Vector3(0.12,1.5,0.12), METAL, angle, false)
	_add_box("MountainChevron", position + Vector3(0.0,1.45,0.0), Vector3(1.0,0.35,0.12), Color(0.92,0.78,0.18), angle, false)

func _build_zone_landmarks(center: Vector3, length: float, angle: float, kind: String, index: int) -> void:
	if kind == "highway":
		var overpass_center := _local_point(center, angle, 0.0, -length * 0.22, 5.2)
		_add_box("HighwayOverpassDeck", overpass_center, Vector3(36.0,0.8,8.0), Color(0.39,0.40,0.39), angle, true)
		for side in [-1.0,1.0]:
			_add_box("OverpassSupport", _local_point(center, angle, side * 14.0, -length * 0.22, 2.5), Vector3(1.2,5.0,1.2), Color(0.48,0.47,0.43), angle, true)
	elif kind == "foothills":
		for side in [-1.0,1.0]:
			_add_box("RockCutFace", _local_point(center, angle, side * 24.0, 0.0, 8.0), Vector3(15.0,16.0,length), Color(0.38,0.34,0.29), angle, false)
	elif kind == "mountain":
		_add_box("MountainTunnelPortalLeft", _local_point(center, angle, -width_for_tunnel(), -length * 0.18, 3.2), Vector3(2.0,6.4,2.0), Color(0.26,0.27,0.27), angle, true)
		_add_box("MountainTunnelPortalRight", _local_point(center, angle, width_for_tunnel(), -length * 0.18, 3.2), Vector3(2.0,6.4,2.0), Color(0.26,0.27,0.27), angle, true)
		_add_box("TunnelLintel", _local_point(center, angle, 0.0, -length * 0.18, 6.1), Vector3(16.0,1.0,2.0), Color(0.25,0.26,0.27), angle, true)
		_add_box("MountainViewDeck", _local_point(center, angle, 18.0, length * 0.12, 2.0), Vector3(12.0,0.5,18.0), Color(0.42,0.40,0.36), angle, true)

func _build_urban_street_furniture(center: Vector3, width: float, angle: float) -> void:
	# Marked pedestrian crossing and stop line at the central Tehran junction.
	var crossing_z := -54.0
	for stripe_index in range(9):
		var stripe_x := -width * 0.43 + float(stripe_index) * width * 0.107
		_add_box("PedestrianCrosswalkStripe", _local_point(center, angle, stripe_x, crossing_z, 0.045), Vector3(1.55, 0.035, 0.72), Color(0.92,0.91,0.84), angle, false)
	_add_box("IntersectionStopLine", _local_point(center, angle, 0.0, crossing_z - 4.0, 0.05), Vector3(width - 0.8, 0.035, 0.22), Color(0.94,0.92,0.84), angle, false)

	for side in [-1.0, 1.0]:
		var signal_position := _local_point(center, angle, side * (width * 0.5 + 2.6), crossing_z - 8.0)
		_build_traffic_signal(signal_position, angle)
		var shelter_position := _local_point(center, angle, side * (width * 0.5 + 5.0), 32.0)
		_add_box("BusStopRoof", shelter_position + Vector3(0.0, 2.65, 0.0), Vector3(3.8,0.18,6.2), Color(0.16,0.20,0.22), angle, false)
		_add_box("BusStopGlassBack", shelter_position + Vector3(0.0, 1.45, -2.85), Vector3(3.6,2.35,0.10), Color(0.10,0.19,0.23,0.62), angle, false)
		_add_box("BusStopBench", shelter_position + Vector3(0.0, 0.72, 0.0), Vector3(2.6,0.14,0.48), Color(0.24,0.25,0.24), angle, false)
		_add_box("BusStopRouteSign", shelter_position + Vector3(0.0, 2.05, 3.25), Vector3(0.72,1.15,0.12), Color(0.04,0.30,0.24), angle, false)

func _build_traffic_signal(position: Vector3, angle: float) -> void:
	_add_cylinder("TrafficSignalPole", position + Vector3(0.0, 3.4, 0.0), 0.08, 0.10, 6.8, METAL)
	_add_box("TrafficSignalArm", position + Vector3(0.0, 6.55, -0.75), Vector3(2.2,0.12,0.12), METAL, angle, false)
	_add_box("TrafficSignalHousing", position + Vector3(0.0, 5.55, -1.75), Vector3(0.55,1.45,0.42), Color(0.045,0.05,0.055), angle, false)
	for light_index in range(3):
		var light_color: Color = [Color(0.9,0.06,0.035),Color(0.95,0.58,0.06),Color(0.08,0.68,0.22)][light_index]
		_add_sphere("TrafficSignalLamp", position + Vector3(0.0, 6.02 - float(light_index) * 0.47, -1.98), Vector3(0.16,0.16,0.10), light_color)

func _build_traffic_sign(center: Vector3, width: float, angle: float, kind: String, index: int) -> void:
	# Lightweight, collision-free speed and hazard signs for mobile rendering.
	var side: float = 1.0 if index % 2 == 0 else -1.0
	var sign_position := _local_point(center, angle, side * (width * 0.5 + 3.6), -92.0)
	_add_cylinder("TrafficSignPost", sign_position + Vector3(0.0, 1.55, 0.0), 0.045, 0.065, 3.1, METAL)

	var speed_limit := 50
	match kind:
		"suburban": speed_limit = 60
		"highway": speed_limit = 100
		"foothills": speed_limit = 80
		"mountain": speed_limit = 40
		"hillside": speed_limit = 50

	var board_center := sign_position + Vector3(0.0, 3.0, 0.0)
	_add_box("SpeedSignRedBorder", board_center, Vector3(1.28, 1.28, 0.16), Color(0.78, 0.055, 0.035), angle, false)
	_add_box("SpeedSignWhiteFace", board_center + Vector3(0.0, 0.0, 0.095), Vector3(1.08, 1.08, 0.035), Color(0.96, 0.95, 0.88), angle, false)
	var speed_label := Label3D.new()
	speed_label.name = "RegionTrafficSpeedLabel_%02d" % index
	speed_label.text = str(speed_limit)
	speed_label.font_size = 72
	speed_label.pixel_size = 0.012
	speed_label.modulate = Color(0.08, 0.09, 0.10)
	speed_label.position = board_center + Vector3(0.0, -0.18, 0.125)
	speed_label.rotation.y = angle
	speed_label.outline_size = 4
	add_child(speed_label)

	var warning_center := sign_position + Vector3(0.0, 1.45, -5.0)
	_add_box("RoadWarningBoard", warning_center, Vector3(1.8, 0.62, 0.12), Color(0.88, 0.66, 0.12), angle, false)
	var warning_label := Label3D.new()
	warning_label.name = "RegionTrafficWarningLabel"
	warning_label.text = "CURVE AHEAD" if kind == "mountain" or kind == "hillside" else "CHECK ROAD"
	warning_label.font_size = 25
	warning_label.pixel_size = 0.012
	warning_label.modulate = Color(0.08, 0.075, 0.055)
	warning_label.position = warning_center + Vector3(0.0, -0.11, 0.075)
	warning_label.rotation.y = angle
	warning_label.outline_size = 3
	add_child(warning_label)

func width_for_tunnel() -> float:
	return 7.0

func _add_box(label: String, position: Vector3, size: Vector3, color: Color, angle: float, with_collision: bool) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	mesh_instance.material_override = material
	if with_collision:
		var body := StaticBody3D.new()
		body.name = label + "_Body"
		body.position = position
		body.rotation.y = angle
		body.add_child(mesh_instance)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.add_child(collision)
		add_child(body)
	else:
		mesh_instance.position = position
		mesh_instance.rotation.y = angle
		add_child(mesh_instance)

func _add_cylinder(label: String, position: Vector3, top_radius: float, bottom_radius: float, height: float, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = label
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	mesh_instance.material_override = material
	mesh_instance.position = position
	add_child(mesh_instance)

func _add_sphere(label: String, position: Vector3, scale_value: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = label
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.96
	mesh_instance.material_override = material
	mesh_instance.position = position
	mesh_instance.scale = scale_value
	add_child(mesh_instance)
