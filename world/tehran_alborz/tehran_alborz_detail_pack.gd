extends Node3D
# Supplemental Season 1 detail layer. Coordinates follow region_manifest.json:
# meters, X east/west, Y elevation, Z north/south; vehicle forward is -Z.
# This is a visual/gameplay blockout, not surveyed GPS geometry.

const ASPHALT := Color(0.105, 0.115, 0.12)
const CONCRETE := Color(0.43, 0.44, 0.42)
const METAL := Color(0.19, 0.22, 0.24)
const WHITE := Color(0.91, 0.88, 0.78)
const YELLOW := Color(0.95, 0.72, 0.18)

const ZONES := [
	{"id":"central_tehran","title":"تهران مرکزی / CENTRAL TEHRAN","kind":"urban","sx":0.0,"ex":0.0,"z":-770.0,"width":20.0},
	{"id":"north_tehran","title":"شمال تهران / NORTH TEHRAN","kind":"hillside","sx":0.0,"ex":18.0,"z":-1190.0,"width":18.0},
	{"id":"east_tehran","title":"شرق تهران / EAST TEHRAN","kind":"suburban","sx":18.0,"ex":36.0,"z":-1610.0,"width":18.0},
	{"id":"west_tehran","title":"غرب تهران / WEST TEHRAN","kind":"highway","sx":36.0,"ex":25.0,"z":-2030.0,"width":24.0},
	{"id":"karaj_corridor","title":"تهران - کرج / TEHRAN - KARAJ","kind":"highway","sx":25.0,"ex":8.0,"z":-2450.0,"width":26.0},
	{"id":"alborz_foothills","title":"دامنه البرز / ALBORZ FOOTHILLS","kind":"foothills","sx":8.0,"ex":-12.0,"z":-2870.0,"width":16.0},
	{"id":"alborz_pass","title":"گردنه البرز / ALBORZ PASS","kind":"mountain","sx":-12.0,"ex":8.0,"z":-3290.0,"width":13.0}
]

var _zone_root: Node3D

func build_detail_pack() -> void:
	for i in range(ZONES.size()):
		var zone: Dictionary = ZONES[i]
		_zone_root = Node3D.new()
		_zone_root.name = "Detail_" + str(zone.id)
		add_child(_zone_root)
		var center := Vector3((float(zone.sx) + float(zone.ex)) * 0.5, 0.0, float(zone.z))
		var angle := atan2(-(float(zone.ex) - float(zone.sx)), 420.0)
		var width := float(zone.width)
		_add_route_marker(center, angle, width, str(zone.title), i)
		match str(zone.kind):
			"urban":
				_build_crosswalk(center, angle, width, -92.0)
				_build_traffic_signals(center, angle, width, -92.0)
				_build_bus_stop(center, angle, width, 55.0)
				_build_urban_intersection(center, angle, width, 150.0)
				_build_shop_signs(center, angle, width)
			"hillside":
				_build_crosswalk(center, angle, width, -120.0)
				_build_traffic_signals(center, angle, width, -120.0)
				_build_retaining_wall(center, angle, width)
				_build_viewpoint(center, angle, width, 105.0)
			"suburban":
				_build_crosswalk(center, angle, width, 110.0)
				_build_traffic_signals(center, angle, width, 110.0)
				_build_suburban_median(center, angle, width)
				_build_small_service_plaza(center, angle, width)
			"highway":
				_build_gantry(center, angle, width, -75.0, i)
				_build_exit_markings(center, angle, width, 125.0)
				_build_highway_barriers(center, angle, width)
				if i == 4:
					_build_toll_and_service_area(center, angle, width)
			"foothills":
				_build_village_cluster(center, angle, width)
				_build_dry_riverbed(center, angle, width)
				_build_mountain_direction_sign(center, angle, width)
			"mountain":
				_build_tunnel_details(center, angle, width)
				_build_hairpin_chevrons(center, angle, width)
				_build_viewpoint(center, angle, width, 120.0)
		_build_checkpoint_gate(center, angle, width, 185.0, i)

func _local_point(center: Vector3, angle: float, x: float, z: float, y: float = 0.0) -> Vector3:
	var right := Vector3(cos(angle), 0.0, -sin(angle))
	var forward := Vector3(-sin(angle), 0.0, -cos(angle))
	return center + right * x + forward * z + Vector3.UP * y

func _material(color: Color, roughness: float = 0.86, metallic: float = 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = metallic
	return mat

func _box(label: String, position: Vector3, size: Vector3, color: Color, angle: float = 0.0, collision: bool = false) -> Node3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var visual := MeshInstance3D.new()
	visual.name = label
	visual.mesh = mesh
	visual.material_override = _material(color, 0.82, 0.12 if color == METAL else 0.0)
	if collision:
		var body := StaticBody3D.new()
		body.name = label + "_Body"
		body.position = position
		body.rotation.y = angle
		body.add_child(visual)
		var shape := BoxShape3D.new()
		shape.size = size
		var collider := CollisionShape3D.new()
		collider.shape = shape
		body.add_child(collider)
		_zone_root.add_child(body)
		return body
	visual.position = position
	visual.rotation.y = angle
	_zone_root.add_child(visual)
	return visual

func _cylinder(label: String, position: Vector3, height: float, radius: float, color: Color) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.82
	mesh.bottom_radius = radius
	mesh.height = height
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = _material(color, 0.8, 0.18 if color == METAL else 0.0)
	node.position = position
	_zone_root.add_child(node)

func _sphere(label: String, position: Vector3, radius: float, color: Color) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.material_override = _material(color, 0.3)
	node.position = position
	_zone_root.add_child(node)

func _label(label_name: String, text_value: String, position: Vector3, angle: float, font_size: int = 34) -> void:
	var label := Label3D.new()
	label.name = label_name
	label.text = text_value
	label.font_size = font_size
	label.pixel_size = 0.012
	label.modulate = Color(0.98, 0.97, 0.88)
	label.outline_size = 8
	label.position = position
	label.rotation.y = angle
	_zone_root.add_child(label)

func _add_route_marker(center: Vector3, angle: float, width: float, title_text: String, index: int) -> void:
	var x := -width * 0.5 - 5.0 if index % 2 == 0 else width * 0.5 + 5.0
	var p := _local_point(center, angle, x, -160.0)
	_box("PersianRouteSignPole", p + Vector3(0.0, 2.3, 0.0), Vector3(0.14, 4.6, 0.14), METAL, angle, true)
	_box("PersianRouteSignBoard", p + Vector3(0.0, 4.25, 0.0), Vector3(5.6, 1.7, 0.18), Color(0.035, 0.25, 0.18), angle)
	_label("PersianRouteSignText", title_text, p + Vector3(0.0, 4.45, 0.12), angle, 30)
	_label("SpeedLimitSignText", "SPEED LIMIT 80  |  محدودیت سرعت ۸۰", p + Vector3(0.0, 3.82, 0.13), angle, 18)

func _build_crosswalk(center: Vector3, angle: float, width: float, z: float) -> void:
	for stripe in range(9):
		var x := -width * 0.42 + float(stripe) * (width * 0.105)
		_box("Crosswalk_Stripe_%02d" % stripe, _local_point(center, angle, x, z, 0.035), Vector3(1.05, 0.025, 2.8), WHITE, angle)
	_box("StopLine", _local_point(center, angle, 0.0, z - 4.2, 0.04), Vector3(width * 0.88, 0.03, 0.22), WHITE, angle)

func _build_traffic_signals(center: Vector3, angle: float, width: float, z: float) -> void:
	for side in [-1.0, 1.0]:
		var p := _local_point(center, angle, side * (width * 0.5 + 1.5), z)
		_cylinder("TrafficSignalPole", p + Vector3(0.0, 3.0, 0.0), 6.0, 0.085, METAL)
		_box("TrafficSignalHousing", p + Vector3(0.0, 5.25, 0.0), Vector3(0.48, 1.35, 0.38), Color(0.08, 0.09, 0.10), angle)
		var side_suffix := "L" if side < 0.0 else "R"
		_sphere("TrafficSignal_Red_" + side_suffix, p + Vector3(0.0, 5.68, 0.205), 0.14, Color(0.95, 0.08, 0.045))
		_sphere("TrafficSignal_Amber_" + side_suffix, p + Vector3(0.0, 5.25, 0.205), 0.14, Color(0.98, 0.56, 0.04))
		_sphere("TrafficSignal_Green_" + side_suffix, p + Vector3(0.0, 4.82, 0.205), 0.14, Color(0.08, 0.78, 0.22))
		_box("PedestrianSignal", p + Vector3(-side * 0.5, 2.7, 0.0), Vector3(0.32, 0.48, 0.24), Color(0.08, 0.10, 0.12), angle)
		_sphere("PedestrianSignal_Lens", p + Vector3(-side * 0.5, 2.7, 0.14), 0.09, Color(0.2, 0.8, 0.28))

func _build_bus_stop(center: Vector3, angle: float, width: float, z: float) -> void:
	var p := _local_point(center, angle, width * 0.5 + 6.0, z)
	_box("BusStopPlatform", p + Vector3(0.0, 0.12, 0.0), Vector3(4.0, 0.24, 11.0), CONCRETE, angle, true)
	for x in [-1.8, 1.8]:
		_box("BusShelterPost", p + Vector3(x, 1.5, 0.0), Vector3(0.12, 3.0, 0.12), METAL, angle)
	_box("BusShelterRoof", p + Vector3(0.0, 3.0, 0.0), Vector3(4.0, 0.18, 5.0), Color(0.18, 0.23, 0.26), angle)
	_box("BusShelterGlass", p + Vector3(0.0, 1.55, -2.0), Vector3(3.7, 2.5, 0.08), Color(0.24, 0.38, 0.43), angle)
	_label("BusStopPersianLabel", "ایستگاه اتوبوس  |  BUS STOP", p + Vector3(0.0, 3.55, 0.0), angle, 24)

func _build_urban_intersection(center: Vector3, angle: float, width: float, z: float) -> void:
	var p := _local_point(center, angle, 0.0, z)
	_box("SideStreetIntersection", p + Vector3(0.0, -0.08, 0.0), Vector3(34.0, 0.2, 12.0), ASPHALT, angle + PI * 0.5, true)
	_box("IntersectionCenterDash", p + Vector3(0.0, 0.045, 0.0), Vector3(0.22, 0.025, width * 0.7), WHITE, angle)
	for side in [-1.0, 1.0]:
		_box("CornerCurb", _local_point(p, angle, side * (width * 0.5 + 2.0), 0.0, 0.14), Vector3(0.3, 0.28, 9.0), CONCRETE, angle, true)

func _build_shop_signs(center: Vector3, angle: float, width: float) -> void:
	for i in range(3):
		var side := -1.0 if i % 2 == 0 else 1.0
		var p := _local_point(center, angle, side * (width * 0.5 + 18.0), -20.0 + float(i) * 88.0, 5.0)
		_box("ShopAwning", p, Vector3(5.8, 0.24, 1.2), Color(0.55, 0.18, 0.12), angle)
		_label("ShopSign_" + str(i), ["تعمیرگاه خودرو  |  AUTO REPAIR", "فروشگاه  |  MARKET", "کافه  |  CAFE"][i], p + Vector3(0.0, 0.7, 0.0), angle, 22)

func _build_retaining_wall(center: Vector3, angle: float, width: float) -> void:
	for side in [-1.0, 1.0]:
		_box("HillsideRetainingWall", _local_point(center, angle, side * (width * 0.5 + 8.0), 0.0, 1.6), Vector3(1.0, 3.2, 330.0), Color(0.43, 0.42, 0.38), angle, true)
		for z in range(-145, 150, 18):
			_box("RetainingWallDrain", _local_point(center, angle, side * (width * 0.5 + 7.45), float(z), 1.1), Vector3(0.08, 0.34, 0.65), Color(0.12, 0.14, 0.15), angle)

func _build_viewpoint(center: Vector3, angle: float, width: float, z: float) -> void:
	var p := _local_point(center, angle, width * 0.5 + 15.0, z)
	_box("ScenicViewPullout", p + Vector3(0.0, -0.08, 0.0), Vector3(15.0, 0.18, 22.0), Color(0.30, 0.31, 0.30), angle, true)
	for side in [-1.0, 1.0]:
		_box("ViewpointBarrier", p + Vector3(side * 6.7, 0.65, 0.0), Vector3(0.18, 1.3, 20.0), METAL, angle, true)
	_label("ViewpointSign", "چشم‌انداز البرز  |  ALBORZ VIEWPOINT", p + Vector3(0.0, 2.0, -8.0), angle, 22)

func _build_suburban_median(center: Vector3, angle: float, width: float) -> void:
	_box("RaisedMedian", _local_point(center, angle, 0.0, 0.0, 0.12), Vector3(1.15, 0.3, 330.0), CONCRETE, angle, true)
	for z in range(-145, 150, 32):
		_box("MedianReflector", _local_point(center, angle, 0.0, float(z), 0.32), Vector3(0.22, 0.18, 0.32), YELLOW, angle)
		_cylinder("MedianShrubPot", _local_point(center, angle, 0.0, float(z), 0.52), 0.55, 0.45, Color(0.18, 0.29, 0.17))

func _build_small_service_plaza(center: Vector3, angle: float, width: float) -> void:
	var p := _local_point(center, angle, width * 0.5 + 24.0, 55.0)
	_box("ServicePlazaLot", p + Vector3(0.0, -0.06, 0.0), Vector3(22.0, 0.12, 30.0), Color(0.28, 0.29, 0.28), angle, true)
	_box("ServiceShop", p + Vector3(0.0, 2.1, -7.0), Vector3(12.0, 4.2, 8.0), Color(0.55, 0.49, 0.40), angle, true)
	_label("ServiceShopSign", "خدمات بین‌راهی  |  ROAD SERVICES", p + Vector3(0.0, 4.5, -2.8), angle, 22)

func _build_gantry(center: Vector3, angle: float, width: float, z: float, index: int) -> void:
	_box("HighwayGantryLeftLeg", _local_point(center, angle, -width * 0.5 - 1.0, z, 4.0), Vector3(0.42, 8.0, 0.42), METAL, angle, true)
	_box("HighwayGantryRightLeg", _local_point(center, angle, width * 0.5 + 1.0, z, 4.0), Vector3(0.42, 8.0, 0.42), METAL, angle, true)
	_box("HighwayGantryBeam", _local_point(center, angle, 0.0, z, 7.7), Vector3(width + 5.0, 0.5, 0.5), METAL, angle, true)
	_box("HighwayOverheadSign", _local_point(center, angle, 0.0, z, 6.0), Vector3(8.0, 2.4, 0.18), Color(0.035, 0.25, 0.18), angle)
	var destination := "خروجی کرج  |  KARAJ EXIT" if index == 3 else "تهران - کرج  |  TEHRAN - KARAJ"
	_label("HighwayOverheadText", destination, _local_point(center, angle, 0.0, z - 0.12, 6.1), angle, 26)

func _build_exit_markings(center: Vector3, angle: float, width: float, z: float) -> void:
	for i in range(5):
		var x := width * 0.22 + float(i) * 0.62
		_box("HighwayMergeChevron", _local_point(center, angle, x, z + float(i) * 3.2, 0.04), Vector3(0.22, 0.025, 2.2), YELLOW, angle + 0.25)
	_box("ExitLaneBoundary", _local_point(center, angle, width * 0.39, z + 25.0, 0.035), Vector3(0.14, 0.025, 65.0), WHITE, angle)

func _build_highway_barriers(center: Vector3, angle: float, width: float) -> void:
	for side in [-1.0, 1.0]:
		for z in range(-150, 151, 30):
			var p := _local_point(center, angle, side * (width * 0.5 + 2.4), float(z))
			_box("HighwayCrashBarrierPost", p + Vector3(0.0, 0.45, 0.0), Vector3(0.14, 0.9, 0.16), METAL, angle, true)
			_box("HighwayCrashBarrierBeam", p + Vector3(0.0, 0.95, 0.0), Vector3(0.18, 0.22, 29.0), Color(0.57, 0.59, 0.57), angle)

func _build_toll_and_service_area(center: Vector3, angle: float, width: float) -> void:
	for lane in range(3):
		var x := -width * 0.33 + float(lane) * width * 0.33
		var p := _local_point(center, angle, x, 30.0)
		_box("TollBooth", p + Vector3(0.0, 1.6, 0.0), Vector3(3.0, 3.2, 3.2), Color(0.72, 0.69, 0.59), angle, true)
		_box("TollRoof", p + Vector3(0.0, 3.35, 0.0), Vector3(3.5, 0.22, 3.8), Color(0.12, 0.23, 0.27), angle)
		_box("TollBarrierArm", _local_point(center, angle, x + 2.2, 30.0, 1.25), Vector3(4.2, 0.12, 0.12), WHITE, angle)
	_label("TollPlazaSign", "عوارضی  |  TOLL PLAZA", _local_point(center, angle, 0.0, 19.0, 5.5), angle, 28)
	var service := _local_point(center, angle, width * 0.5 + 28.0, -65.0)
	_box("KarajServiceStation", service + Vector3(0.0, 2.5, 0.0), Vector3(18.0, 5.0, 14.0), Color(0.48, 0.47, 0.41), angle, true)
	_box("FuelCanopy", service + Vector3(0.0, 5.2, 7.0), Vector3(17.0, 0.3, 8.0), Color(0.08, 0.22, 0.28), angle)
	_label("FuelStationSign", "سوخت و خدمات  |  FUEL & SERVICE", service + Vector3(0.0, 6.0, 0.0), angle, 22)

func _build_village_cluster(center: Vector3, angle: float, width: float) -> void:
	for i in range(5):
		var side := -1.0 if i % 2 == 0 else 1.0
		var p := _local_point(center, angle, side * (width * 0.5 + 22.0 + float(i % 3) * 5.0), -115.0 + float(i) * 54.0)
		var w := 7.0 + float(i % 3)
		_box("AlborzVillageHouse", p + Vector3(0.0, 2.0, 0.0), Vector3(w, 4.0, 8.0), Color(0.58, 0.49, 0.37), angle, true)
		_box("VillageRoof", p + Vector3(0.0, 4.25, 0.0), Vector3(w + 0.5, 0.45, 8.5), Color(0.32, 0.25, 0.19), angle)
		_box("VillageDoor", p + Vector3(0.0, 1.0, 4.08), Vector3(1.0, 2.0, 0.12), Color(0.19, 0.12, 0.08), angle)
	_label("VillageWelcomeSign", "روستای البرز  |  ALBORZ VILLAGE", _local_point(center, angle, width * 0.5 + 12.0, -175.0, 2.8), angle, 24)

func _build_dry_riverbed(center: Vector3, angle: float, width: float) -> void:
	var p := _local_point(center, angle, -width * 0.5 - 32.0, 0.0, -0.15)
	_box("DryRiverbed", p, Vector3(22.0, 0.18, 330.0), Color(0.39, 0.35, 0.28), angle)
	for i in range(22):
		var x := -10.0 + float((i * 7) % 20)
		var z := -155.0 + float(i) * 14.0
		_sphere("RiverbedBoulder", _local_point(p, angle, x, z, 0.1), 0.45 + float(i % 3) * 0.2, Color(0.36, 0.34, 0.30))

func _build_mountain_direction_sign(center: Vector3, angle: float, width: float) -> void:
	var p := _local_point(center, angle, width * 0.5 + 7.0, -150.0)
	_box("MountainRouteSign", p + Vector3(0.0, 2.0, 0.0), Vector3(5.2, 1.5, 0.16), Color(0.04, 0.23, 0.16), angle)
	_label("MountainRouteText", "گردنه و تونل  |  PASS & TUNNEL", p + Vector3(0.0, 2.2, 0.12), angle, 24)

func _build_tunnel_details(center: Vector3, angle: float, width: float) -> void:
	var z := -75.0
	_box("TunnelRoof", _local_point(center, angle, 0.0, z, 6.4), Vector3(width + 3.0, 0.65, 80.0), Color(0.24, 0.25, 0.25), angle, true)
	for side in [-1.0, 1.0]:
		_box("TunnelSideWall", _local_point(center, angle, side * (width * 0.5 + 1.2), z, 3.0), Vector3(1.0, 6.0, 80.0), Color(0.30, 0.30, 0.29), angle, true)
	for lamp_index in range(8):
		var lamp_z := z - 35.0 + float(lamp_index) * 10.0
		_box("TunnelCeilingLamp", _local_point(center, angle, 0.0, lamp_z, 5.95), Vector3(0.7, 0.08, 0.38), Color(0.92, 0.82, 0.59), angle)
		_sphere("TunnelLampGlow", _local_point(center, angle, 0.0, lamp_z, 5.78), 0.16, Color(1.0, 0.82, 0.52))
	_label("TunnelEntranceText", "تونل البرز  |  ALBORZ TUNNEL", _local_point(center, angle, 0.0, z + 43.0, 7.3), angle, 26)

func _build_hairpin_chevrons(center: Vector3, angle: float, width: float) -> void:
	for side in [-1.0, 1.0]:
		for i in range(7):
			var p := _local_point(center, angle, side * (width * 0.5 + 4.0), -145.0 + float(i) * 43.0)
			_box("HairpinChevronPost", p + Vector3(0.0, 1.1, 0.0), Vector3(0.12, 2.2, 0.12), METAL, angle)
			_box("HairpinChevronBoard", p + Vector3(0.0, 2.0, 0.0), Vector3(1.5, 0.65, 0.12), WHITE, angle)
			_label("HairpinChevronArrow", "<<<", p + Vector3(0.0, 2.0, 0.08), angle, 24)

func _build_checkpoint_gate(center: Vector3, angle: float, width: float, z: float, index: int) -> void:
	var half := width * 0.5 + 0.5
	_box("RaceCheckpointLeftPost", _local_point(center, angle, -half, z, 2.4), Vector3(0.25, 4.8, 0.25), YELLOW, angle)
	_box("RaceCheckpointRightPost", _local_point(center, angle, half, z, 2.4), Vector3(0.25, 4.8, 0.25), YELLOW, angle)
	_box("RaceCheckpointTopBeam", _local_point(center, angle, 0.0, z, 4.7), Vector3(width + 1.2, 0.25, 0.25), YELLOW, angle)
	_label("RaceCheckpointLabel", "CHECKPOINT  %02d" % (index + 1), _local_point(center, angle, 0.0, z, 5.1), angle, 20)
