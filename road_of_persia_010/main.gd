extends Node3D

# ROAD OF PERSIA 0.10 — expanded mobile prototype
# Procedural placeholder assets only. This is not a photorealistic production build.

var car: Node3D
var car_visual: Node3D
var camera_rig: Camera3D
var wheel_nodes: Array[MeshInstance3D] = []
var speed := 0.0
var steer := 0.0
var nitro := 100.0
var nitro_on := false
var gas_on := false
var brake_on := false
var left_on := false
var right_on := false
var camera_mode := 0
var distance_m := 0.0
var road_objects: Array[Node3D] = []
var hud_speed: Label
var hud_nitro: Label
var hud_distance: Label
var menu_layer: CanvasLayer
var menu_root: Control
var menu_note: Label
var game_started := false
var engine_player: AudioStreamPlayer
var engine_playback: AudioStreamGeneratorPlayback
var engine_phase := 0.0
var engine_stream: AudioStreamGenerator
var music_player: AudioStreamPlayer
var music_playback: AudioStreamGeneratorPlayback
var music_phase := 0.0
var ambient_player: AudioStreamPlayer
var ambient_playback: AudioStreamGeneratorPlayback
var ambient_phase := 0.0
var music_sample_count := 0
var touch_controls: CanvasLayer
var intro_layer: CanvasLayer
var intro_image: TextureRect
var intro_caption: Label
var intro_title: Label
var intro_slide := 0
var osm_map_loaded := false
var garage_layer: CanvasLayer
var garage_root: Control
var garage_viewport: SubViewport
var garage_preview: Node3D
var garage_model: Node3D
var garage_name_label: Label
var garage_status_label: Label
var garage_paths: Array[String] = []
var garage_index := 0
var selected_vehicle_path := ""

const MAX_SPEED := 210.0
const ACCEL := 64.0
const BRAKE := 125.0
const DRAG := 20.0
const ROAD_LENGTH := 230.0
const AUDIO_RATE := 22050.0

func _ready() -> void:
	_build_world()
	_build_car()
	_build_camera()
	_build_audio()
	_build_hud()
	_build_main_menu()
	_build_garage()
	menu_root.visible = false
	_build_intro_sequence()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_viewport().size_changed.connect(_on_viewport_resized)

func _build_world() -> void:
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.025, 0.055, 0.11)
	sky_mat.sky_horizon_color = Color(0.48, 0.62, 0.78)
	sky_mat.ground_bottom_color = Color(0.045, 0.055, 0.065)
	sky_mat.ground_horizon_color = Color(0.22, 0.25, 0.28)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.78, 0.86)
	env.ambient_light_energy = 1.05
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.48,0.56,0.64)
	env.fog_density = 0.00065
	env.glow_enabled = true
	env_node.environment = env
	add_child(env_node)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, -28.0, 0.0)
	sun.light_color = Color(1.0, 0.91, 0.78)
	sun.light_energy = 1.55
	sun.shadow_enabled = true
	add_child(sun)

	_add_box("Road", Vector3(0,-0.13,-100), Vector3(16,0.26,230), Color(0.075,0.085,0.095))
	_add_box("Left shoulder", Vector3(-8.6,-0.04,-100), Vector3(1.3,0.16,230), Color(0.32,0.23,0.16))
	_add_box("Right shoulder", Vector3(8.6,-0.04,-100), Vector3(1.3,0.16,230), Color(0.32,0.23,0.16))
	_add_box("Left terrain", Vector3(-32,-0.35,-100), Vector3(46,0.3,230), Color(0.17,0.19,0.16))
	_add_box("Right terrain", Vector3(32,-0.35,-100), Vector3(46,0.3,230), Color(0.17,0.19,0.16))
	_add_box("Left road edge", Vector3(-7.65,0.015,-100), Vector3(0.11,0.03,230), Color(0.9,0.84,0.67))
	_add_box("Right road edge", Vector3(7.65,0.015,-100), Vector3(0.11,0.03,230), Color(0.9,0.84,0.67))

	for i in range(34):
		var z := -float(i)*6.7-2.0
		var dash := _add_box("Lane dash", Vector3(0,0.02,z), Vector3(0.17,0.035,3.0), Color(0.94,0.91,0.81))
		road_objects.append(dash)
		if i % 2 == 0:
			var side := -1.0 if i % 4 == 0 else 1.0
			var rock := _add_box("Roadside rock", Vector3(side*(11.0+float(i%3)*1.5),0.8,z-2.5), Vector3(3.5,1.5,4.0), Color(0.24,0.25,0.24))
			road_objects.append(rock)

	for i in range(15):
		var z := -float(i)*15.0-8.0
		var side := -1.0 if i % 2 == 0 else 1.0
		var base_x := side*(18.0+float(i%3)*2.0)
		var building := _make_group("Roadside architecture", Vector3(base_x,0,z))
		var width := 7.0+float(i%3)*1.5
		_add_child_box(building,"Facade",Vector3(0,2.6,0),Vector3(width,5.2,8.0),Color(0.28,0.25,0.23))
		_add_child_box(building,"Roof",Vector3(0,5.35,0),Vector3(width+0.35,0.25,8.3),Color(0.16,0.17,0.18))
		_add_child_box(building,"Door",Vector3(0,1.05,-4.04),Vector3(1.3,2.1,0.08),Color(0.07,0.09,0.11))
		for w in [-1.0,1.0]:
			_add_child_box(building,"Window",Vector3(w*width*0.27,3.1,-4.06),Vector3(1.25,1.35,0.08),Color(0.10,0.22,0.28))
		road_objects.append(building)
		var lamp := _make_group("Street light",Vector3(side*10.1,0,z-5.0))
		_add_child_box(lamp,"Pole",Vector3(0,3.2,0),Vector3(0.12,6.4,0.12),Color(0.12,0.14,0.16))
		_add_child_box(lamp,"Arm",Vector3(-side*0.65,6.25,0),Vector3(1.4,0.12,0.12),Color(0.12,0.14,0.16))
		var lamp_head := _add_child_box(lamp,"Lamp",Vector3(-side*1.25,6.15,0),Vector3(0.55,0.16,0.34),Color(1.0,0.73,0.38))
		var lamp_mat := _mat(Color(1.0,0.73,0.38),0.0,0.2)
		lamp_mat.emission_enabled = true
		lamp_mat.emission = Color(1.0,0.36,0.10)
		lamp_head.material_override = lamp_mat
		road_objects.append(lamp)

	for i in range(11):
		var mountain := MeshInstance3D.new()
		var mesh := PrismMesh.new()
		mesh.size = Vector3(28.0,18.0+float(i%4)*5.0,12.0)
		mountain.mesh = mesh
		mountain.position = Vector3(-80.0+float(i)*16.0,7.0,-175.0-float(i%2)*18.0)
		mountain.material_override = _mat(Color(0.11+float(i%3)*0.015,0.14+float(i%2)*0.02,0.18),0.0,1.0)
		add_child(mountain)

	# Additional roadside trees to break up the repeating blockout scenery.
	for i in range(22):
		var z := -float(i)*10.5-12.0
		_add_tree(Vector3(-14.0-float(i%3)*1.3,0.0,z),3.2+float(i%4)*0.45)
		_add_tree(Vector3(14.0+float(i%2)*1.8,0.0,z-4.0),2.8+float(i%5)*0.5)

	# Keep the OSM source data available, but do not overlay the entire city
	# network on the short test road: that creates distracting stray line fragments.
	_validate_osm_map()

func _add_tree(pos: Vector3, height: float) -> void:
	var tree := Node3D.new()
	tree.position = pos
	add_child(tree)
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.10
	trunk_mesh.bottom_radius = 0.18
	trunk_mesh.height = height*0.55
	trunk.mesh = trunk_mesh
	trunk.position.y = height*0.275
	trunk.material_override = _mat(Color(0.20,0.13,0.09),0.0,1.0)
	tree.add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.0
	crown_mesh.height = 2.0
	crown_mesh.radial_segments = 12
	crown_mesh.rings = 6
	crown.mesh = crown_mesh
	crown.position.y = height*0.68
	crown.scale = Vector3(height*0.31,height*0.38,height*0.31)
	crown.material_override = _mat(Color(0.13,0.22,0.16),0.0,0.95)
	tree.add_child(crown)

func _validate_osm_map() -> void:
	var path := "res://data/tehran_alborz.geojson"
	if not FileAccess.file_exists(path):
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("features"):
		push_warning("OSM map data is invalid; using the clean test road.")
		return
	osm_map_loaded = true
	print("Tehran-Alborz OSM source is ready: ", parsed["features"].size(), " features. It will be used by the regional map scene, not overlaid on the test strip.")

func _build_car() -> void:
	car = Node3D.new()
	car.position = Vector3(0,0.05,0)
	add_child(car)
	car_visual = Node3D.new()
	car.add_child(car_visual)
	var body := _mat(Color(0.82,0.20,0.035),0.62,0.24)
	var body_dark := _mat(Color(0.22,0.055,0.025),0.45,0.3)
	var carbon := _mat(Color(0.018,0.027,0.038),0.22,0.35)
	var glass := _mat(Color(0.025,0.12,0.17),0.45,0.12)
	var gold := _mat(Color(1.0,0.57,0.12),0.72,0.22)
	var tire_mat := _mat(Color(0.012,0.016,0.021),0.0,0.86)
	var light_mat := _mat(Color(0.52,0.86,1.0),0.15,0.15)
	light_mat.emission_enabled = true
	light_mat.emission = Color(0.15,0.55,1.0)

	_add_sculpted_car_body(body)
	_add_car_sphere("Hood shoulder left",Vector3(-0.70,0.76,-1.22),Vector3(0.38,0.19,0.92),body)
	_add_car_sphere("Hood shoulder right",Vector3(0.70,0.76,-1.22),Vector3(0.38,0.19,0.92),body)
	_add_car_box("Front bumper",Vector3(0,0.43,-2.12),Vector3(2.12,0.32,0.32),body_dark)
	_add_car_box("Front splitter",Vector3(0,0.27,-2.23),Vector3(2.22,0.08,0.48),carbon)
	_add_car_box("Rear diffuser",Vector3(0,0.30,2.12),Vector3(1.95,0.15,0.42),carbon)
	_add_car_sphere("Cabin glass canopy",Vector3(0,1.12,0.14),Vector3(0.77,0.39,0.98),glass)
	_add_car_box("Roof panel",Vector3(0,1.49,0.20),Vector3(1.28,0.12,1.34),body)
	_add_car_box("Rear deck",Vector3(0,0.85,1.52),Vector3(1.88,0.20,0.76),body)
	_add_car_box("Rear wing blade",Vector3(0,1.36,1.92),Vector3(2.15,0.09,0.34),carbon)
	for x in [-0.78,0.78]:
		_add_car_box("Wing support",Vector3(x,1.17,1.88),Vector3(0.08,0.42,0.10),gold)
		_add_car_box("Side skirt",Vector3(x*1.18,0.37,0.05),Vector3(0.16,0.16,2.8),carbon)
		_add_car_box("Door accent",Vector3(x*1.02,0.72,0.35),Vector3(0.035,0.08,1.2),gold)
		_add_car_box("Headlight",Vector3(x*0.76,0.76,-2.19),Vector3(0.54,0.10,0.05),light_mat)
		_add_car_box("Rear light",Vector3(x*0.72,0.78,2.19),Vector3(0.62,0.10,0.05),_emission_mat(Color(1.0,0.045,0.018)))
		_add_car_box("Mirror",Vector3(x*1.0,1.02,-0.52),Vector3(0.22,0.13,0.30),body_dark)

	for x in [-1.02,1.02]:
		for z in [-1.38,1.40]:
			_add_car_sphere("Wheel arch fender",Vector3(x*0.88,0.64,z),Vector3(0.27,0.25,0.62),body)
			var wheel := MeshInstance3D.new()
			var tire := CylinderMesh.new()
			tire.top_radius = 0.39
			tire.bottom_radius = 0.39
			tire.height = 0.25
			tire.radial_segments = 24
			wheel.mesh = tire
			wheel.rotation_degrees.z = 90.0
			wheel.position = Vector3(x,0.40,z)
			wheel.material_override = tire_mat
			car_visual.add_child(wheel)
			wheel_nodes.append(wheel)
			var rim := MeshInstance3D.new()
			var rim_mesh := CylinderMesh.new()
			rim_mesh.top_radius = 0.27
			rim_mesh.bottom_radius = 0.27
			rim_mesh.height = 0.265
			rim_mesh.radial_segments = 12
			rim.mesh = rim_mesh
			rim.rotation_degrees.z = 90.0
			rim.position = Vector3(x*1.01,0.40,z)
			rim.material_override = gold
			car_visual.add_child(rim)
			for spoke in range(5):
				var spoke_node := MeshInstance3D.new()
				var spoke_mesh := BoxMesh.new()
				spoke_mesh.size = Vector3(0.045,0.36,0.055)
				spoke_node.mesh = spoke_mesh
				spoke_node.rotation.z = float(spoke)*TAU/5.0
				spoke_node.position = Vector3(x*1.02,0.40,z)
				spoke_node.material_override = carbon
				car_visual.add_child(spoke_node)

	_add_car_box("Roof stripe",Vector3(0,1.56,0.18),Vector3(0.11,0.025,1.35),gold)
	_add_car_box("R hood badge",Vector3(0,0.91,-2.20),Vector3(0.26,0.045,0.035),gold)

func _add_sculpted_car_body(material: Material) -> void:
	# Tapered cross-sections create a smoother sports-car silhouette than a single box.
	var sections := [
		{"z":-2.20,"w":0.70,"bottom":0.38,"top":0.67},
		{"z":-1.72,"w":0.91,"bottom":0.34,"top":0.82},
		{"z":-0.72,"w":1.00,"bottom":0.32,"top":0.78},
		{"z":0.92,"w":0.96,"bottom":0.33,"top":0.75},
		{"z":1.72,"w":0.84,"bottom":0.36,"top":0.68},
		{"z":2.18,"w":0.67,"bottom":0.40,"top":0.59}
	]
	var ring_size := 6
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(material)
	for section_index in range(sections.size()-1):
		var a: Dictionary = sections[section_index]
		var b: Dictionary = sections[section_index+1]
		var ring_a := _car_body_ring(a)
		var ring_b := _car_body_ring(b)
		for j in range(ring_size):
			var next := (j+1)%ring_size
			st.add_vertex(ring_a[j])
			st.add_vertex(ring_a[next])
			st.add_vertex(ring_b[next])
			st.add_vertex(ring_a[j])
			st.add_vertex(ring_b[next])
			st.add_vertex(ring_b[j])
	st.generate_normals()
	var body_mesh := MeshInstance3D.new()
	body_mesh.mesh = st.commit()
	body_mesh.name = "Sculpted tapered body"
	car_visual.add_child(body_mesh)

func _car_body_ring(section: Dictionary) -> Array[Vector3]:
	var z := float(section["z"])
	var w := float(section["w"])
	var bottom := float(section["bottom"])
	var top := float(section["top"])
	var ring: Array[Vector3] = []
	ring.append(Vector3(-w*0.72,bottom,z))
	ring.append(Vector3(w*0.72,bottom,z))
	ring.append(Vector3(w,bottom+0.14,z))
	ring.append(Vector3(w*0.88,top,z))
	ring.append(Vector3(-w*0.88,top,z))
	ring.append(Vector3(-w,bottom+0.14,z))
	return ring

func _add_car_sphere(label: String, pos: Vector3, scale_value: Vector3, material: Material) -> void:
	var m := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 20
	sphere.rings = 10
	m.mesh = sphere
	m.position = pos
	m.scale = scale_value
	m.material_override = material
	m.name = label
	car_visual.add_child(m)

func _add_car_box(label: String, pos: Vector3, size: Vector3, material: Material) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	m.position = pos
	m.material_override = material
	m.name = label
	car_visual.add_child(m)

func _build_camera() -> void:
	camera_rig = Camera3D.new()
	camera_rig.position = Vector3(0,3.9,7.4)
	camera_rig.fov = 64.0
	camera_rig.current = true
	add_child(camera_rig)
	camera_rig.look_at(Vector3(0,0.9,-8.0),Vector3.UP)

func _build_audio() -> void:
	engine_stream = AudioStreamGenerator.new()
	engine_stream.mix_rate = AUDIO_RATE
	engine_stream.buffer_length = 0.25
	engine_player = AudioStreamPlayer.new()
	engine_player.stream = engine_stream
	engine_player.volume_db = -17.0
	add_child(engine_player)
	engine_player.play()
	engine_playback = engine_player.get_stream_playback() as AudioStreamGeneratorPlayback
	var music_stream := AudioStreamGenerator.new()
	music_stream.mix_rate = AUDIO_RATE
	music_stream.buffer_length = 0.35
	music_player = AudioStreamPlayer.new()
	music_player.stream = music_stream
	music_player.volume_db = -21.0
	add_child(music_player)
	music_player.play()
	music_playback = music_player.get_stream_playback() as AudioStreamGeneratorPlayback
	var ambient_stream := AudioStreamGenerator.new()
	ambient_stream.mix_rate = AUDIO_RATE
	ambient_stream.buffer_length = 0.3
	ambient_player = AudioStreamPlayer.new()
	ambient_player.stream = ambient_stream
	ambient_player.volume_db = -27.0
	add_child(ambient_player)
	ambient_player.play()
	ambient_playback = ambient_player.get_stream_playback() as AudioStreamGeneratorPlayback

func _build_hud() -> void:
	touch_controls = CanvasLayer.new()
	add_child(touch_controls)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	touch_controls.add_child(root)

	hud_speed = _label(root,"000 KM/H",Vector2(0.025,0.025),Vector2(0.23,0.07),30,Color.WHITE,HORIZONTAL_ALIGNMENT_LEFT)
	hud_nitro = _label(root,"NITRO 100%",Vector2(0.025,0.105),Vector2(0.22,0.05),17,Color(1.0,0.73,0.28),HORIZONTAL_ALIGNMENT_LEFT)
	hud_distance = _label(root,"DIST 0.00 KM",Vector2(0.025,0.155),Vector2(0.22,0.04),14,Color(0.88,0.9,0.94),HORIZONTAL_ALIGNMENT_LEFT)
	_label(root,"ROAD OF PERSIA  •  R-01 YUZ",Vector2(0.58,0.025),Vector2(0.39,0.05),16,Color(1.0,0.78,0.34),HORIZONTAL_ALIGNMENT_RIGHT)
	if osm_map_loaded:
		_label(root,"MAP DATA © OPENSTREETMAP CONTRIBUTORS",Vector2(0.55,0.075),Vector2(0.42,0.035),9,Color(0.78,0.82,0.86),HORIZONTAL_ALIGNMENT_RIGHT)

	# Steering stays on the left; throttle/brake/nitro stay on the right.
	_make_button(root,"◀",Vector2(0.035,0.73),Vector2(0.105,0.17),"left")
	_make_button(root,"▶",Vector2(0.155,0.73),Vector2(0.105,0.17),"right")
	_make_button(root,"GAS",Vector2(0.85,0.68),Vector2(0.12,0.22),"gas")
	_make_button(root,"BRAKE",Vector2(0.70,0.75),Vector2(0.12,0.15),"brake")
	_make_button(root,"NITRO",Vector2(0.70,0.57),Vector2(0.12,0.13),"nitro")
	_make_button(root,"CAM",Vector2(0.82,0.11),Vector2(0.08,0.085),"camera")
	_make_button(root,"MENU",Vector2(0.91,0.11),Vector2(0.08,0.085),"menu")
	_make_button(root,"RESET",Vector2(0.91,0.21),Vector2(0.08,0.075),"reset")
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _build_main_menu() -> void:
	menu_layer = CanvasLayer.new()
	menu_layer.layer = 5
	add_child(menu_layer)
	menu_root = Control.new()
	menu_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(menu_root)
	var shade := ColorRect.new()
	shade.color = Color(0.012,0.022,0.038,0.91)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_root.add_child(shade)

	var title := _label(menu_root,"ROAD OF PERSIA",Vector2(0.08,0.12),Vector2(0.84,0.13),42,Color(1.0,0.72,0.24),HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_color_override("font_shadow_color",Color(0,0,0,0.8))
	title.add_theme_constant_override("shadow_offset_x",2)
	title.add_theme_constant_override("shadow_offset_y",3)
	_label(menu_root,"YUZ • SPEED  /  AGILITY  /  FREEDOM",Vector2(0.10,0.25),Vector2(0.80,0.06),18,Color(0.88,0.91,0.95),HORIZONTAL_ALIGNMENT_CENTER)
	_label(menu_root,"R-01  |  TEHRAN-ALBORZ TEST DRIVE",Vector2(0.10,0.33),Vector2(0.80,0.05),14,Color(0.85,0.66,0.37),HORIZONTAL_ALIGNMENT_CENTER)

	_make_menu_button(menu_root,"START DRIVE",Vector2(0.34,0.46),Vector2(0.32,0.09),"start")
	_make_menu_button(menu_root,"STORY MODE",Vector2(0.34,0.57),Vector2(0.32,0.075),"story")
	_make_menu_button(menu_root,"GARAGE",Vector2(0.34,0.66),Vector2(0.32,0.075),"garage")
	_make_menu_button(menu_root,"SETTINGS  /  GUIDE",Vector2(0.34,0.75),Vector2(0.32,0.075),"settings")
	_make_menu_button(menu_root,"EXIT",Vector2(0.34,0.84),Vector2(0.32,0.065),"exit")
	menu_note = _label(menu_root,"YUZ.GAME STUDIO  •  ROAD OF PERSIA 0.10",Vector2(0.10,0.93),Vector2(0.80,0.04),12,Color(0.65,0.71,0.79),HORIZONTAL_ALIGNMENT_CENTER)


func _build_garage() -> void:
	garage_layer = CanvasLayer.new()
	garage_layer.layer = 8
	add_child(garage_layer)
	garage_root = Control.new()
	garage_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	garage_root.visible = false
	garage_layer.add_child(garage_root)
	var shade := ColorRect.new()
	shade.color = Color(0.012,0.018,0.03,0.98)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	garage_root.add_child(shade)
	_label(garage_root,"ROAD OF PERSIA  /  VEHICLE GARAGE",Vector2(0.06,0.025),Vector2(0.88,0.08),32,Color(1.0,0.75,0.30),HORIZONTAL_ALIGNMENT_CENTER)
	garage_name_label = _label(garage_root,"SCANNING VEHICLES...",Vector2(0.08,0.115),Vector2(0.84,0.075),29,Color.WHITE,HORIZONTAL_ALIGNMENT_CENTER)
	garage_status_label = _label(garage_root,"GLB vehicles in project root",Vector2(0.08,0.815),Vector2(0.84,0.055),18,Color(0.82,0.87,0.94),HORIZONTAL_ALIGNMENT_CENTER)
	var viewport_box := SubViewportContainer.new()
	viewport_box.anchor_left = 0.06
	viewport_box.anchor_top = 0.19
	viewport_box.anchor_right = 0.94
	viewport_box.anchor_bottom = 0.78
	viewport_box.stretch = true
	viewport_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	garage_root.add_child(viewport_box)
	garage_viewport = SubViewport.new()
	garage_viewport.size = Vector2i(960,540)
	garage_viewport.own_world_3d = true
	garage_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_box.add_child(garage_viewport)
	garage_preview = Node3D.new()
	garage_preview.name = "GaragePreview"
	garage_viewport.add_child(garage_preview)
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.035,0.055,0.085)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.65,0.72,0.86)
	env.ambient_light_energy = 0.9
	world_env.environment = env
	garage_preview.add_child(world_env)
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-42,-28,0)
	key_light.light_energy = 1.7
	key_light.shadow_enabled = true
	garage_preview.add_child(key_light)
	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(-3,2,2)
	fill_light.light_color = Color(0.35,0.58,1.0)
	fill_light.light_energy = 1.2
	garage_preview.add_child(fill_light)
	var floor := MeshInstance3D.new()
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(18,18)
	floor.mesh = floor_mesh
	floor.position.y = -0.72
	floor.material_override = _mat(Color(0.055,0.075,0.10),0.45,0.32)
	garage_preview.add_child(floor)
	var preview_camera := Camera3D.new()
	preview_camera.position = Vector3(0,1.35,6.2)
	preview_camera.fov = 42.0
	preview_camera.current = true
	garage_preview.add_child(preview_camera)
	preview_camera.look_at(Vector3(0,0.65,0),Vector3.UP)
	_make_menu_button(garage_root,"PREVIOUS",Vector2(0.08,0.89),Vector2(0.19,0.075),"garage_prev")
	_make_menu_button(garage_root,"NEXT",Vector2(0.29,0.89),Vector2(0.16,0.075),"garage_next")
	_make_menu_button(garage_root,"USE THIS CAR",Vector2(0.48,0.89),Vector2(0.23,0.075),"garage_select")
	_make_menu_button(garage_root,"BACK",Vector2(0.73,0.89),Vector2(0.19,0.075),"garage_back")

func _scan_garage_models() -> void:
	garage_paths.clear()
	var dir := DirAccess.open("res://")
	if dir == null:
		garage_status_label.text = "Cannot read project root."
		return
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.to_lower().ends_with(".glb"):
			garage_paths.append("res://" + file_name)
		file_name = dir.get_next()
	dir.list_dir_end()
	garage_paths.sort()
	garage_index = clampi(garage_index,0,maxi(garage_paths.size()-1,0))

func _open_garage() -> void:
	menu_root.visible = false
	garage_root.visible = true
	game_started = false
	_scan_garage_models()
	if garage_paths.is_empty():
		garage_name_label.text = "NO GLB VEHICLES FOUND"
		garage_status_label.text = "Copy your .glb vehicle files into the road_of_persia_010 project root, then reopen Garage."
		_clear_garage_model()
	else:
		_load_garage_model()

func _clear_garage_model() -> void:
	if is_instance_valid(garage_model):
		garage_model.queue_free()
	garage_model = null

func _load_garage_model() -> void:
	_clear_garage_model()
	if garage_paths.is_empty():
		return
	var path: String = garage_paths[garage_index]
	var packed := load(path) as PackedScene
	if packed == null:
		garage_name_label.text = path.get_file().get_basename()
		garage_status_label.text = "Godot could not load this GLB. Check its Import status."
		return
	garage_model = packed.instantiate() as Node3D
	if garage_model == null:
		garage_status_label.text = "This GLB root is not a 3D node."
		return
	garage_preview.add_child(garage_model)
	_fit_vehicle_model(garage_model,5.4)
	garage_model.rotation.y = PI
	garage_name_label.text = path.get_file().get_basename().get_basename().replace("_"," ").replace("-"," ").to_upper()
	garage_status_label.text = "VEHICLE %d / %d   •   ROTATING 3D PREVIEW" % [garage_index+1,garage_paths.size()]

func _fit_vehicle_model(model_root: Node3D, target_length: float) -> void:
	# Fit by the horizontal vehicle footprint. Using height as the dominant axis
	# made tall/imported roots shrink the whole car and look like tiny toy models.
	var meshes: Array[MeshInstance3D] = []
	_collect_vehicle_meshes(model_root,meshes)
	var has_bounds := false
	var bounds := AABB()
	var root_inverse := model_root.global_transform.affine_inverse()
	for mesh_node in meshes:
		if mesh_node.mesh == null:
			continue
		mesh_node.visible = true
		var mesh_to_root: Transform3D = root_inverse * mesh_node.global_transform
		var mesh_bounds: AABB = mesh_node.get_aabb() * mesh_to_root
		if not has_bounds:
			bounds = mesh_bounds
			has_bounds = true
		else:
			bounds = bounds.merge(mesh_bounds)
	if not has_bounds:
		push_warning("Vehicle GLB contains no MeshInstance3D geometry.")
		return
	var horizontal_length := maxf(bounds.size.x,bounds.size.z)
	if horizontal_length <= 0.001:
		push_warning("Vehicle GLB has invalid horizontal bounds.")
		return
	var scale_factor := target_length / horizontal_length
	model_root.scale = Vector3.ONE * scale_factor
	# Center the vehicle horizontally and place the lowest mesh point on the road.
	model_root.position = Vector3(-bounds.get_center().x*scale_factor,-bounds.position.y*scale_factor,-bounds.get_center().z*scale_factor)
	model_root.visible = true

func _collect_vehicle_meshes(node: Node, output: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D:
		output.append(node as MeshInstance3D)
	for child in node.get_children():
		_collect_vehicle_meshes(child,output)

func _use_selected_vehicle() -> void:
	if garage_paths.is_empty():
		garage_status_label.text = "No vehicle selected."
		return
	var packed := load(garage_paths[garage_index]) as PackedScene
	if packed == null:
		garage_status_label.text = "Selected GLB failed to load."
		return
	var instance := packed.instantiate() as Node3D
	if instance == null:
		return
	var old_visual := car_visual
	if is_instance_valid(old_visual):
		car.remove_child(old_visual)
		old_visual.free()
	car_visual = Node3D.new()
	car_visual.name = "Selected GLB Vehicle"
	car.add_child(car_visual)
	car_visual.add_child(instance)
	_fit_vehicle_model(instance,5.4)
	instance.rotation.y = PI
	wheel_nodes.clear()
	selected_vehicle_path = garage_paths[garage_index]
	garage_root.visible = false
	game_started = true
	speed = 0.0
	nitro = 100.0


func _build_intro_sequence() -> void:
	intro_layer = CanvasLayer.new()
	intro_layer.layer = 10
	add_child(intro_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_layer.add_child(root)
	var shade := ColorRect.new()
	shade.color = Color(0.012,0.018,0.03,1.0)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(shade)
	intro_image = TextureRect.new()
	intro_image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_image.offset_left = 36
	intro_image.offset_top = 20
	intro_image.offset_right = -36
	intro_image.offset_bottom = -78
	intro_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	intro_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	root.add_child(intro_image)
	intro_title = _label(root,"R-YUZ GAME STUDIO",Vector2(0.05,0.84),Vector2(0.90,0.065),32,Color(1.0,0.77,0.39),HORIZONTAL_ALIGNMENT_CENTER)
	intro_caption = _label(root,"THE SPIRIT OF PERSIA",Vector2(0.05,0.91),Vector2(0.90,0.045),19,Color(0.9,0.91,0.95),HORIZONTAL_ALIGNMENT_CENTER)
	var skip := Button.new()
	skip.text = "SKIP  ›"
	skip.anchor_left = 0.84
	skip.anchor_top = 0.035
	skip.anchor_right = 0.96
	skip.anchor_bottom = 0.12
	skip.add_theme_font_size_override("font_size",15)
	root.add_child(skip)
	skip.pressed.connect(_finish_intro)
	_show_intro_slide(0)
	call_deferred("_play_intro_sequence")

func _show_intro_slide(index: int) -> void:
	intro_slide = index
	if index == 0:
		intro_image.texture = load("res://assets/yuz_intro.svg")
		intro_title.text = "R-YUZ GAME STUDIO"
		intro_caption.text = "THE SPIRIT OF PERSIA  •  IRANIAN CHEETAH"
	else:
		intro_image.texture = load("res://assets/r01_intro.svg")
		intro_title.text = "R-01 YUZ"
		intro_caption.text = "SPEED  •  AGILITY  •  PRECISION"

func _play_intro_sequence() -> void:
	await get_tree().create_timer(3.8).timeout
	if not is_instance_valid(intro_layer) or not intro_layer.visible:
		return
	_show_intro_slide(1)
	await get_tree().create_timer(3.8).timeout
	_finish_intro()

func _finish_intro() -> void:
	if is_instance_valid(intro_layer):
		intro_layer.visible = false
	if is_instance_valid(menu_root):
		menu_root.visible = true

func _make_menu_button(parent: Control, caption: String, pos: Vector2, size: Vector2, action: String) -> void:
	var b := Button.new()
	b.text = caption
	b.anchor_left = pos.x
	b.anchor_top = pos.y
	b.anchor_right = pos.x+size.x
	b.anchor_bottom = pos.y+size.y
	b.add_theme_font_size_override("font_size",18)
	b.add_theme_color_override("font_color",Color.WHITE)
	b.add_theme_stylebox_override("normal",_button_style(Color(0.09,0.13,0.18,0.96),Color(0.92,0.61,0.20)))
	b.add_theme_stylebox_override("hover",_button_style(Color(0.18,0.22,0.27,1.0),Color(1.0,0.78,0.34)))
	b.add_theme_stylebox_override("pressed",_button_style(Color(0.34,0.15,0.055,1.0),Color(1.0,0.78,0.34)))
	parent.add_child(b)
	b.pressed.connect(_on_menu_action.bind(action))

func _label(parent: Control, text_value: String, pos: Vector2, size: Vector2, font_size: int, color: Color, align: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.text = text_value
	l.anchor_left = pos.x
	l.anchor_top = pos.y
	l.anchor_right = pos.x+size.x
	l.anchor_bottom = pos.y+size.y
	l.offset_left = 0
	l.offset_top = 0
	l.offset_right = 0
	l.offset_bottom = 0
	l.add_theme_font_size_override("font_size",font_size)
	l.add_theme_color_override("font_color",color)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	parent.add_child(l)
	return l

func _make_button(parent: Control, caption: String, pos: Vector2, size: Vector2, action: String) -> void:
	var b := Button.new()
	b.text = caption
	b.anchor_left = pos.x
	b.anchor_top = pos.y
	b.anchor_right = pos.x+size.x
	b.anchor_bottom = pos.y+size.y
	b.offset_left = 0
	b.offset_top = 0
	b.offset_right = 0
	b.offset_bottom = 0
	b.add_theme_font_size_override("font_size",30 if caption == "◀" or caption == "▶" else (20 if caption.length()<5 else 17))
	b.add_theme_color_override("font_color",Color.WHITE)
	b.add_theme_stylebox_override("normal",_button_style(Color(0.055,0.085,0.12,0.90),Color(0.92,0.63,0.23)))
	b.add_theme_stylebox_override("hover",_button_style(Color(0.14,0.18,0.23,0.96),Color(1.0,0.77,0.35)))
	b.add_theme_stylebox_override("pressed",_button_style(Color(0.42,0.16,0.05,0.96),Color(1.0,0.78,0.3)))
	parent.add_child(b)
	if action == "camera" or action == "reset" or action == "menu":
		b.pressed.connect(_on_tap_action.bind(action))
	else:
		b.button_down.connect(_set_action.bind(action,true))
		b.button_up.connect(_set_action.bind(action,false))

func _button_style(bg: Color, border_color: Color) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border_color
	st.set_border_width_all(2)
	st.set_corner_radius_all(14)
	st.content_margin_left = 7
	st.content_margin_right = 7
	st.content_margin_top = 6
	st.content_margin_bottom = 6
	return st

func _on_menu_action(action: String) -> void:
	match action:
		"start":
			game_started = true
			menu_root.visible = false
		"story":
			menu_note.text = "Story Mode: Chapter 1 — The Roads of Tehran (preview)"
		"garage":
			_open_garage()
		"garage_prev":
			if not garage_paths.is_empty():
				garage_index = (garage_index-1+garage_paths.size())%garage_paths.size()
				_load_garage_model()
		"garage_next":
			if not garage_paths.is_empty():
				garage_index = (garage_index+1)%garage_paths.size()
				_load_garage_model()
		"garage_select":
			_use_selected_vehicle()
		"garage_back":
			garage_root.visible = false
			menu_root.visible = true
		"settings":
			menu_note.text = "Guide: left = steering  |  right = GAS / BRAKE / NITRO  |  CAM = camera"
		"exit":
			get_tree().quit()

func _on_tap_action(action: String) -> void:
	if action == "camera":
		camera_mode = (camera_mode+1)%3
	elif action == "reset":
		car.position = Vector3(0,0.05,0)
		speed = 0.0
		steer = 0.0
		car_visual.rotation = Vector3.ZERO
	elif action == "menu":
		game_started = false
		menu_root.visible = true

func _set_action(action: String, pressed: bool) -> void:
	match action:
		"left": left_on = pressed
		"right": right_on = pressed
		"gas": gas_on = pressed
		"brake": brake_on = pressed
		"nitro": nitro_on = pressed

func _process(delta: float) -> void:
	if is_instance_valid(garage_root) and garage_root.visible and is_instance_valid(garage_model):
		garage_model.rotate_y(delta*0.38)
	var steer_input := 0.0
	if left_on: steer_input -= 1.0
	if right_on: steer_input += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): steer_input -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): steer_input += 1.0
	if game_started:
		# Brake has priority if brake and throttle are pressed together.
		if brake_on or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			speed = maxf(0.0,speed-BRAKE*delta)
		elif gas_on or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			speed = minf(MAX_SPEED,speed+ACCEL*delta)
		else:
			speed = maxf(0.0,speed-DRAG*delta)
		if nitro_on and nitro > 0.0 and speed > 10.0:
			speed = minf(MAX_SPEED+30.0,speed+ACCEL*1.25*delta)
			nitro = maxf(0.0,nitro-26.0*delta)
		else:
			nitro = minf(100.0,nitro+4.0*delta)
		steer = move_toward(steer,steer_input,delta*5.5)
		var steering_power := clampf(speed/90.0,0.15,1.0)
		car.position.x = clampf(car.position.x+steer*steering_power*5.0*delta,-5.4,5.4)
		car_visual.rotation.z = lerpf(car_visual.rotation.z,-steer*0.11,delta*4.0)
		car_visual.rotation.y = lerpf(car_visual.rotation.y,-steer*0.07,delta*3.0)
		distance_m += speed/3.6*delta
		for obj in road_objects:
			obj.position.z += speed/3.6*delta
			if obj.position.z > 16.0:
				obj.position.z -= ROAD_LENGTH
		for wheel in wheel_nodes:
			wheel.rotate_x(speed*delta*0.025)
		_update_camera(delta)
		hud_speed.text = "%03d KM/H" % int(speed)
		hud_nitro.text = "NITRO %d%%" % int(nitro)
		hud_distance.text = "DIST %.2f KM" % (distance_m/1000.0)

	_update_engine_audio()

func _update_camera(delta: float) -> void:
	var target := Vector3(car.position.x,3.9,7.4)
	if camera_mode == 1:
		target = Vector3(car.position.x,1.9,1.5)
	elif camera_mode == 2:
		target = Vector3(car.position.x+5.2,2.9,4.2)
	camera_rig.position = camera_rig.position.lerp(target,delta*3.2)
	camera_rig.look_at(car.position+Vector3(0,0.9,-8.0),Vector3.UP)

func _update_engine_audio() -> void:
	# Keep the background music running even if the engine stream is unavailable.
	if engine_playback != null:
		var available := engine_playback.get_frames_available()
		if available > 0:
			var samples := PackedVector2Array()
			var count := mini(available,512)
			var frequency := 42.0 + speed*1.45
			var amplitude := 0.025 + (speed/MAX_SPEED)*0.045
			for i in range(count):
				engine_phase += TAU*frequency/AUDIO_RATE
				if engine_phase > TAU:
					engine_phase -= TAU
				var sample := sin(engine_phase)*amplitude + sin(engine_phase*2.0)*amplitude*0.24
				samples.append(Vector2(sample,sample))
			engine_playback.push_buffer(samples)
	_update_background_music()
	_update_ambient_audio()

func _update_ambient_audio() -> void:
	if ambient_playback == null:
		return
	var available := ambient_playback.get_frames_available()
	if available <= 0:
		return
	var samples := PackedVector2Array()
	var count := mini(available,512)
	for i in range(count):
		ambient_phase += TAU*38.0/AUDIO_RATE
		var wind := sin(ambient_phase)*0.010 + sin(ambient_phase*0.37)*0.008 + sin(ambient_phase*3.1)*0.003
		var road_rumble := sin(ambient_phase*1.9)*0.003*(speed/MAX_SPEED)
		var sample := wind + road_rumble
		samples.append(Vector2(sample,sample))
	ambient_playback.push_buffer(samples)

func _update_background_music() -> void:
	if music_playback == null:
		return
	var available := music_playback.get_frames_available()
	if available <= 0:
		return
	var samples := PackedVector2Array()
	var notes := [146.83,174.61,196.00,220.00,196.00,174.61,164.81,130.81]
	var count := mini(available,512)
	for i in range(count):
		var note_index := int((music_sample_count / int(AUDIO_RATE * 0.42)) % notes.size())
		var frequency: float = notes[note_index]
		music_phase += TAU*frequency/AUDIO_RATE
		if music_phase > TAU:
			music_phase -= TAU
		var pulse := 0.65 + 0.35*sin(TAU*float(music_sample_count)/AUDIO_RATE*1.4)
		var bass := sin(music_phase*0.5)*0.008
		var sample := (sin(music_phase)+0.32*sin(music_phase*2.0))*0.015*pulse + bass
		samples.append(Vector2(sample,sample))
		music_sample_count += 1
	music_playback.push_buffer(samples)

func _make_group(label: String, pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.name = label
	n.position = pos
	add_child(n)
	return n

func _add_child_box(parent: Node3D, label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	m.position = pos
	m.material_override = _mat(color)
	m.name = label
	parent.add_child(m)
	return m

func _add_box(label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	m.position = pos
	m.material_override = _mat(color)
	m.name = label
	add_child(m)
	return m

func _mat(color: Color, metallic: float = 0.0, roughness: float = 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	return m

func _emission_mat(color: Color) -> StandardMaterial3D:
	var m := _mat(color,0.15,0.2)
	m.emission_enabled = true
	m.emission = color
	return m

func _on_viewport_resized() -> void:
	# Controls are anchored proportionally, so they remain in the safe visible area.
	pass
