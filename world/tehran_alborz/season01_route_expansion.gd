extends Node3D
# Season 1 expansion: B1-inspired stunt bridge and connected alternative roads.
# The bridge is a stylized game-scale landmark, not a survey-accurate civil model.

const ASPHALT := Color(0.12, 0.13, 0.14)
const CONCRETE := Color(0.52, 0.51, 0.47)
const METAL := Color(0.24, 0.28, 0.30)
const LANE := Color(0.92, 0.88, 0.77)
const WATER := Color(0.06, 0.25, 0.31)
const YELLOW := Color(0.95, 0.68, 0.18)

func build_expansion() -> void:
	_build_b1_jump_bridge()
	_build_old_karaj_loop()
	_build_chalous_backroad()
	_build_underpass()
	_build_overpass()
	_build_secret_service_tunnel()
	_build_quarry_cutthrough()

func _point(center: Vector3, angle: float, x: float, z: float, y: float = 0.0) -> Vector3:
	var right := Vector3(cos(angle), 0.0, -sin(angle))
	var forward := Vector3(-sin(angle), 0.0, -cos(angle))
	return center + right * x + forward * z + Vector3.UP * y

func _mat(color: Color, roughness: float = 0.88, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material

func _box(parent: Node, node_name: String, pos: Vector3, size: Vector3, color: Color, rotation: Vector3 = Vector3.ZERO, collision: bool = false) -> Node3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var visual := MeshInstance3D.new()
	visual.name = node_name + "_Mesh"
	visual.mesh = mesh
	visual.material_override = _mat(color, 0.86, 0.18 if color == METAL else 0.0)
	if collision:
		var body := StaticBody3D.new()
		body.name = node_name
		body.position = pos
		body.rotation = rotation
		body.add_child(visual)
		var shape := BoxShape3D.new()
		shape.size = size
		var collider := CollisionShape3D.new()
		collider.shape = shape
		body.add_child(collider)
		parent.add_child(body)
		return body
	visual.position = pos
	visual.rotation = rotation
	parent.add_child(visual)
	return visual

func _beam(parent: Node, node_name: String, from: Vector3, to: Vector3, thickness: float, color: Color) -> void:
	var delta := to - from
	var mesh := BoxMesh.new()
	mesh.size = Vector3(thickness, thickness, delta.length())
	var beam := MeshInstance3D.new()
	beam.name = node_name
	beam.mesh = mesh
	beam.material_override = _mat(color, 0.48, 0.62)
	beam.position = (from + to) * 0.5
	parent.add_child(beam)
	beam.look_at(to, Vector3.UP)

func _road_segment(parent: Node, from: Vector3, to: Vector3, width: float, road_name: String, raised: float = 0.0) -> void:
	var delta := to - from
	var length := delta.length()
	var center := (from + to) * 0.5
	var yaw := atan2(-delta.x, -delta.z)
	var pitch := atan2(delta.y, Vector2(delta.x, delta.z).length())
	_box(parent, road_name + "_CollisionRoad", center + Vector3(0.0, raised, 0.0), Vector3(width, 0.38, length + 1.0), ASPHALT, Vector3(pitch, yaw, 0.0), true)
	for side in [-1.0, 1.0]:
		_box(parent, road_name + "_EdgeLine", center + Vector3(cos(yaw) * side * (width * 0.5 - 0.45), raised + 0.22, -sin(yaw) * side * (width * 0.5 - 0.45)), Vector3(0.14, 0.035, length), LANE)
	for mark in range(1, maxi(2, int(length / 16.0))):
		var t := float(mark) / float(maxi(2, int(length / 16.0)))
		var p := from.lerp(to, t) + Vector3(0.0, raised + 0.22, 0.0)
		_box(parent, road_name + "_Dash", p, Vector3(0.15, 0.035, 6.0), LANE, Vector3(pitch, yaw, 0.0))

func _build_b1_jump_bridge() -> void:
	var bridge := Node3D.new()
	bridge.name = "B1_BILGHAN_JUMP_BRIDGE"
	add_child(bridge)
	var center := Vector3(16.5, 0.0, -2450.0)
	var yaw := 0.04
	var deck_y := 16.0
	var deck_width := 36.0
	# Approach ramps connect the existing Karaj corridor to the elevated deck.
	_box(bridge, "B1_ApproachRamp_Tehran", _point(center, yaw, 0.0, -215.0, 8.0), Vector3(deck_width, 0.55, 110.0), ASPHALT, Vector3(-0.145, yaw, 0.0), true)
	_box(bridge, "B1_ApproachRamp_Alborz", _point(center, yaw, 0.0, 215.0, 8.0), Vector3(deck_width, 0.55, 110.0), ASPHALT, Vector3(0.145, yaw, 0.0), true)
	_road_segment(bridge, Vector3(25.0, 0.0, -2240.0), _point(center, yaw, 0.0, -270.0), 26.0, "B1_Tehran_Connector")
	_road_segment(bridge, _point(center, yaw, 0.0, 270.0), Vector3(8.0, 0.0, -2660.0), 16.0, "B1_Alborz_Connector")
	# Two deck halves leave a deliberate 24 m stunt gap in the middle.
	_box(bridge, "B1_Deck_East", _point(center, yaw, 0.0, 86.0, deck_y), Vector3(deck_width, 0.72, 148.0), CONCRETE, Vector3(0.0, yaw, 0.0), true)
	_box(bridge, "B1_Deck_West", _point(center, yaw, 0.0, -86.0, deck_y), Vector3(deck_width, 0.72, 148.0), CONCRETE, Vector3(0.0, yaw, 0.0), true)
	for half_z in [-86.0, 86.0]:
		_box(bridge, "B1_Asphalt_Surface", _point(center, yaw, 0.0, half_z, deck_y + 0.39), Vector3(deck_width - 1.2, 0.08, 146.0), ASPHALT, Vector3(0.0, yaw, 0.0))
		for lane_x in [-11.0, -5.5, 0.0, 5.5, 11.0]:
			for mark in range(8):
				var mark_z: float = half_z - 63.0 + float(mark) * 18.0
				_box(bridge, "B1_Deck_LaneMark", _point(center, yaw, lane_x, mark_z, deck_y + 0.46), Vector3(0.13, 0.035, 8.0), LANE, Vector3(0.0, yaw, 0.0))
		for lamp_index in range(5):
			var lamp_z: float = half_z - 58.0 + float(lamp_index) * 29.0
			for side in [-1.0, 1.0]:
				var lamp := OmniLight3D.new()
				lamp.name = "B1_Deck_Lamp"
				lamp.light_color = Color(1.0, 0.78, 0.48)
				lamp.light_energy = 0.7
				lamp.omni_range = 13.0
				lamp.position = _point(center, yaw, side * 15.8, lamp_z, deck_y + 2.4)
				bridge.add_child(lamp)
	for side in [-1.0, 1.0]:
		_box(bridge, "B1_Guardrail_East", _point(center, yaw, side * 17.2, 86.0, deck_y + 1.0), Vector3(0.28, 1.8, 146.0), METAL, Vector3(0.0, yaw, 0.0), true)
		_box(bridge, "B1_Guardrail_West", _point(center, yaw, side * 17.2, -86.0, deck_y + 1.0), Vector3(0.28, 1.8, 146.0), METAL, Vector3(0.0, yaw, 0.0), true)
		_box(bridge, "B1_ApproachBarrier_East", _point(center, yaw, side * 17.2, 215.0, 8.8), Vector3(0.25, 1.7, 108.0), METAL, Vector3(0.145, yaw, 0.0), true)
		_box(bridge, "B1_ApproachBarrier_West", _point(center, yaw, side * 17.2, -215.0, 8.8), Vector3(0.25, 1.7, 108.0), METAL, Vector3(-0.145, yaw, 0.0), true)
	# Pylons, crossheads and extradosed cable fans.
	for tower_z in [-70.0, 70.0]:
		for side in [-1.0, 1.0]:
			var base := _point(center, yaw, side * 6.2, tower_z, deck_y + 1.0)
			var top := _point(center, yaw, side * 6.2, tower_z, 49.0)
			_box(bridge, "B1_Pylon_Pier", (base + top) * 0.5, Vector3(2.2, 48.0 - deck_y, 2.4), CONCRETE, Vector3(0.0, yaw, 0.0), true)
			for anchor_offset in [-58.0, -40.0, -22.0, 22.0, 40.0, 58.0]:
				var anchor := _point(center, yaw, side * 15.5, tower_z + anchor_offset, deck_y + 1.5)
				_beam(bridge, "B1_ExtradosedStay", top, anchor, 0.16, Color(0.72, 0.75, 0.76))
		_box(bridge, "B1_Pylon_Crosshead", _point(center, yaw, 0.0, tower_z, 48.0), Vector3(18.0, 2.2, 2.5), CONCRETE, Vector3(0.0, yaw, 0.0))
	# River gorge, rocky banks and water below the bridge.
	_box(bridge, "KarajRiverWater", _point(center, yaw, 0.0, 0.0, -29.0), Vector3(105.0, 0.35, 390.0), WATER)
	for side in [-1.0, 1.0]:
		for i in range(9):
			var z := -185.0 + float(i) * 46.0
			var p := _point(center, yaw, side * (43.0 + float(i % 3) * 5.0), z, -12.0 - float(i % 4) * 3.0)
			_box(bridge, "B1_RiverCliffRock", p, Vector3(18.0, 22.0, 42.0), Color(0.32, 0.30, 0.27), Vector3(0.0, yaw, float(i % 2) * 0.08))
	# Visible stunt launch strip and a trigger that gives the car a controlled jump impulse.
	_box(bridge, "B1_StuntTakeoffLip", _point(center, yaw, 0.0, -18.0, deck_y + 0.55), Vector3(13.0, 0.7, 7.0), YELLOW, Vector3(-0.10, yaw, 0.0), true)
	var launch := Area3D.new()
	launch.name = "B1_JumpLaunchTrigger"
	launch.position = _point(center, yaw, 0.0, -25.0, deck_y + 1.5)
	var trigger_shape := CollisionShape3D.new()
	var trigger_box := BoxShape3D.new()
	trigger_box.size = Vector3(25.0, 8.0, 22.0)
	trigger_shape.shape = trigger_box
	launch.add_child(trigger_shape)
	launch.body_entered.connect(_on_b1_jump_triggered)
	bridge.add_child(launch)
	var landing := Area3D.new()
	landing.name = "B1_JumpLandingZone"
	landing.position = _point(center, yaw, 0.0, 42.0, deck_y + 1.0)
	var landing_shape := CollisionShape3D.new()
	var landing_box := BoxShape3D.new()
	landing_box.size = Vector3(28.0, 3.5, 50.0)
	landing_shape.shape = landing_box
	landing.add_child(landing_shape)
	landing.body_entered.connect(_on_b1_landing)
	bridge.add_child(landing)
	var sign_label := Label3D.new()
	sign_label.name = "B1_Bridge_Name"
	sign_label.text = "پل B1 بیلقان  |  B1 BILGHAN BRIDGE"
	sign_label.font_size = 42
	sign_label.position = _point(center, yaw, 0.0, 145.0, 25.0)
	sign_label.rotation.y = yaw
	sign_label.modulate = Color(1.0, 0.94, 0.76)
	bridge.add_child(sign_label)
	var warning := Label3D.new()
	warning.text = "STUNT GAP  •  نیترو و سرعت کافی"
	warning.font_size = 26
	warning.position = _point(center, yaw, 0.0, -42.0, deck_y + 5.0)
	warning.rotation.y = yaw
	bridge.add_child(warning)

func _on_b1_jump_triggered(body: Node3D) -> void:
	if body is CharacterBody3D:
		var car := body as CharacterBody3D
		car.velocity.y = maxf(car.velocity.y, 13.8)
		if body.has_method("set"):
			body.set_meta("b1_jump_started", true)

func _on_b1_landing(body: Node3D) -> void:
	if body is CharacterBody3D:
		body.set_meta("b1_jump_landed", true)

func _build_old_karaj_loop() -> void:
	var route := Node3D.new()
	route.name = "SECRET_OLD_KARAJ_ROAD_LOOP"
	add_child(route)
	var points: Array[Vector3] = [
		Vector3(27.0, 0.0, -2225.0),
		Vector3(43.0, 0.0, -2295.0),
		Vector3(48.0, 0.0, -2425.0),
		Vector3(43.0, 0.0, -2555.0),
		Vector3(28.0, 0.0, -2635.0),
		Vector3(8.0, 0.0, -2660.0)
	]
	_build_path(route, points, 10.0, "OldKaraj")
	_add_route_label(route, "جاده قدیمی کرج  |  OLD KARAJ ROAD", Vector3(48.0, 3.0, -2425.0))

func _build_chalous_backroad() -> void:
	var route := Node3D.new()
	route.name = "SECRET_OLD_CHALOUS_BACKROAD"
	add_child(route)
	var points: Array[Vector3] = [
		Vector3(8.0, 0.0, -2660.0),
		Vector3(-12.0, 0.5, -2730.0),
		Vector3(-34.0, 1.0, -2840.0),
		Vector3(-39.0, 2.0, -2960.0),
		Vector3(-25.0, 1.0, -3060.0),
		Vector3(-12.0, 0.0, -3080.0)
	]
	_build_path(route, points, 8.5, "ChalousOld")
	_add_route_label(route, "جاده قدیمی چالوس  |  OLD CHALOUS ROAD", Vector3(-38.0, 4.0, -2860.0))

func _build_secret_service_tunnel() -> void:
	var tunnel := Node3D.new()
	tunnel.name = "SECRET_SERVICE_TUNNEL"
	add_child(tunnel)
	var points: Array[Vector3] = [
		Vector3(27.0, 0.0, -2250.0),
		Vector3(35.0, -1.0, -2350.0),
		Vector3(34.0, -1.0, -2525.0),
		Vector3(8.0, 0.0, -2660.0)
	]
	_build_path(tunnel, points, 7.5, "ServiceTunnel")
	for i in range(points.size() - 1):
		var a: Vector3 = points[i]
		var b: Vector3 = points[i + 1]
		var mid: Vector3 = (a + b) * 0.5
		var length: float = a.distance_to(b)
		var yaw := atan2(-(b.x - a.x), -(b.z - a.z))
		_box(tunnel, "TunnelRoof", mid + Vector3(0.0, 4.2, 0.0), Vector3(9.0, 0.5, length), Color(0.25, 0.26, 0.27), Vector3(0.0, yaw, 0.0), true)
		for side in [-1.0, 1.0]:
			_box(tunnel, "TunnelWall", mid + Vector3(side * 4.4, 2.0, 0.0), Vector3(0.55, 4.2, length), CONCRETE, Vector3(0.0, yaw, 0.0), true)
		for lamp_index in range(3):
			var lamp_pos: Vector3 = a.lerp(b, float(lamp_index + 1) / 4.0) + Vector3(0.0, 3.75, 0.0)
			_box(tunnel, "TunnelLamp", lamp_pos, Vector3(0.7, 0.12, 0.4), Color(1.0, 0.82, 0.54))
	_add_route_label(tunnel, "تونل خدمات مخفی  |  HIDDEN SERVICE TUNNEL", Vector3(33.0, 5.5, -2360.0))

func _build_underpass() -> void:
	var underpass := Node3D.new()
	underpass.name = "WEST_TEHRAN_UNDERPASS"
	add_child(underpass)
	var z := -1840.0
	var road_y := -4.8
	var points: Array[Vector3] = [
		Vector3(-62.0, 0.0, z),
		Vector3(-28.0, road_y, z),
		Vector3(28.0, road_y, z),
		Vector3(62.0, 0.0, z)
	]
	_build_path(underpass, points, 12.0, "Underpass")
	_box(underpass, "UnderpassRoof", Vector3(0.0, -0.3, z), Vector3(68.0, 0.7, 15.0), CONCRETE, Vector3.ZERO, true)
	for side in [-1.0, 1.0]:
		_box(underpass, "UnderpassRetainingWall", Vector3(0.0, -2.2, z + side * 6.2), Vector3(68.0, 4.2, 0.65), METAL, Vector3.ZERO, true)
	for x in range(-24, 25, 12):
		_box(underpass, "UnderpassLight", Vector3(float(x), -0.65, z), Vector3(1.0, 0.1, 0.6), Color(1.0, 0.83, 0.56))
	_add_route_label(underpass, "زیرگذر غرب تهران  |  WEST UNDERPASS", Vector3(0.0, 2.0, z - 10.0))

func _build_overpass() -> void:
	var overpass := Node3D.new()
	overpass.name = "KARAJ_ELEVATED_OVERPASS"
	add_child(overpass)
	var z := -2075.0
	_box(overpass, "OverpassDeck", Vector3(22.0, 8.0, z), Vector3(150.0, 0.55, 14.0), ASPHALT, Vector3.ZERO, true)
	for x in [-38.0, 0.0, 38.0]:
		_box(overpass, "OverpassPier", Vector3(x, 3.8, z), Vector3(2.6, 7.6, 2.6), CONCRETE, Vector3.ZERO, true)
	for side in [-1.0, 1.0]:
		_box(overpass, "OverpassBarrier", Vector3(22.0, 9.0, z + side * 6.8), Vector3(148.0, 1.6, 0.25), METAL, Vector3.ZERO, true)
	_road_segment(overpass, Vector3(-72.0, 0.0, z), Vector3(-38.0, 8.0, z), 14.0, "OverpassRampWest")
	_road_segment(overpass, Vector3(38.0, 8.0, z), Vector3(72.0, 0.0, z), 14.0, "OverpassRampEast")
	_add_route_label(overpass, "روگذر کرج  |  KARAJ FLYOVER", Vector3(0.0, 12.0, z - 10.0))

func _build_quarry_cutthrough() -> void:
	var route := Node3D.new()
	route.name = "HIDDEN_QUARRY_CUTTHROUGH"
	add_child(route)
	var points: Array[Vector3] = [
		Vector3(-34.0, 1.0, -2840.0),
		Vector3(-55.0, 1.0, -2910.0),
		Vector3(-58.0, 0.0, -3025.0),
		Vector3(-39.0, 0.0, -3135.0),
		Vector3(-12.0, 0.0, -3080.0)
	]
	_build_path(route, points, 6.5, "QuarryTrail")
	_add_route_label(route, "مسیر معدن متروکه  |  ABANDONED QUARRY", Vector3(-55.0, 4.0, -2990.0))

func _build_path(parent: Node, points: Array[Vector3], width: float, prefix: String) -> void:
	for i in range(points.size() - 1):
		_road_segment(parent, points[i], points[i + 1], width, prefix + "_Segment_" + str(i))

func _add_route_label(parent: Node, text_value: String, position: Vector3) -> void:
	var label := Label3D.new()
	label.text = text_value
	label.font_size = 25
	label.pixel_size = 0.012
	label.modulate = Color(0.98, 0.91, 0.72)
	label.outline_size = 7
	label.position = position
	parent.add_child(label)
