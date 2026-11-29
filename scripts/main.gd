extends Node3D

const PLAYER_CAR = preload("res://scripts/player_car.gd")

var player: CharacterBody3D
var speed_label: Label
var nitro_label: Label
var map_source_label: Label
var osm_map_active := false
var day_light: DirectionalLight3D
var camera_rig: Node3D
var camera_modes := [
	{"name": "CHASE", "position": Vector3(0, 3.5, 8.5), "fov": 72.0},
	{"name": "CLOSE", "position": Vector3(0, 2.25, 5.0), "fov": 78.0},
	{"name": "HOOD", "position": Vector3(0, 1.45, 1.15), "fov": 82.0}
]
var camera_index := 0
var camera: Camera3D
var time_of_day := 0.28
var touch_buttons: Array[Button] = []
var traffic_cars: Array[Node3D] = []
var engine_player: AudioStreamPlayer
var engine_playback: AudioStreamGeneratorPlayback
var music_player: AudioStreamPlayer
var music_playback: AudioStreamGeneratorPlayback
var engine_phase := 0.0
var music_phase := 0.0
var music_clock := 0.0
const AUDIO_RATE := 22050.0

func _ready() -> void:
	_setup_input()
	_build_environment()
	osm_map_active = _build_osm_world()
	if not osm_map_active:
		_build_test_road()
	_build_traffic()
	_spawn_player()
	_build_hud()
	_build_race_audio()

func _exit_tree() -> void:
	for action in ["accelerate", "brake", "steer_left", "steer_right", "nitro"]:
		Input.action_release(action)

func _process(delta: float) -> void:
	_update_race_audio()
	for traffic_index in range(traffic_cars.size()):
		var traffic: Node3D = traffic_cars[traffic_index]
		traffic.position.z += delta * (13.0 + float(traffic_index) * 3.0)
		if traffic.position.z > 14.0:
			traffic.position.z = -190.0 - float(traffic_index) * 24.0
	time_of_day = fposmod(time_of_day + delta * 0.002, 1.0)
	if day_light:
		var sun_angle := time_of_day * TAU
		day_light.rotation.x = sun_angle
		day_light.light_energy = clampf(0.18 + maxf(0.0, sin(sun_angle)) * 1.25, 0.12, 1.4)
	if player and speed_label:
		speed_label.text = "%03d KM/H" % int(absf(float(player.get("speed_value"))) * 3.6)
		nitro_label.text = "NITRO  %d%%" % int(float(player.get("nitro_amount")))
		if camera:
			var base_fov: float = float(camera_modes[camera_index]["fov"])
			var boost_fov: float = 6.0 if bool(player.get("nitro_active")) else 0.0
			camera.fov = lerpf(camera.fov, base_fov + boost_fov, delta * 5.0)

func _setup_input() -> void:
	_add_key_action("accelerate", KEY_W)
	_add_key_action("accelerate", KEY_UP)
	_add_key_action("brake", KEY_S)
	_add_key_action("brake", KEY_DOWN)
	_add_key_action("steer_left", KEY_A)
	_add_key_action("steer_left", KEY_LEFT)
	_add_key_action("steer_right", KEY_D)
	_add_key_action("steer_right", KEY_RIGHT)
	_add_key_action("nitro", KEY_SPACE)

func _add_key_action(action_name: String, keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	if not InputMap.action_has_event(action_name, event):
		InputMap.action_add_event(action_name, event)

func _build_race_audio() -> void:
	var engine_stream := AudioStreamGenerator.new()
	engine_stream.mix_rate = int(AUDIO_RATE)
	engine_stream.buffer_length = 0.18
	engine_player = AudioStreamPlayer.new()
	engine_player.name = "Procedural_Engine_Audio"
	engine_player.stream = engine_stream
	engine_player.volume_db = -9.0
	add_child(engine_player)
	engine_player.play()
	engine_playback = engine_player.get_stream_playback() as AudioStreamGeneratorPlayback
	var music_stream := AudioStreamGenerator.new()
	music_stream.mix_rate = int(AUDIO_RATE)
	music_stream.buffer_length = 0.22
	music_player = AudioStreamPlayer.new()
	music_player.name = "Road_Of_Persia_Synth_Score"
	music_player.stream = music_stream
	music_player.volume_db = -19.0
	add_child(music_player)
	music_player.play()
	music_playback = music_player.get_stream_playback() as AudioStreamGeneratorPlayback

func _update_race_audio() -> void:
	if engine_playback:
		var speed: float = absf(float(player.get("speed_value"))) if player else 0.0
		var throttle := Input.get_action_strength("accelerate")
		var frequency := 42.0 + speed * 3.6 + throttle * 28.0
		var available := engine_playback.get_frames_available()
		for frame_index in range(available):
			engine_phase = fposmod(engine_phase + TAU * frequency / AUDIO_RATE, TAU)
			var tone := sin(engine_phase) * 0.065 + sin(engine_phase * 2.01) * 0.022 + sin(engine_phase * 3.97) * 0.009
			var stereo := Vector2(tone, tone)
			engine_playback.push_frame(stereo)
	if music_playback:
		var available_music := music_playback.get_frames_available()
		for frame_index in range(available_music):
			var t := music_clock
			var chord := [110.0, 146.83, 164.81, 130.81][int(t / 3.0) % 4]
			music_phase = fposmod(music_phase + TAU * chord / AUDIO_RATE, TAU)
			var pad := sin(music_phase) * 0.035 + sin(music_phase * 2.0) * 0.014
			var pulse := sin(TAU * (chord * 2.0) * t) * 0.012
			var music_sample := pad + pulse
			music_playback.push_frame(Vector2(music_sample, music_sample))
			music_clock += 1.0 / AUDIO_RATE


func _build_traffic() -> void:
	var paints := [Color("#c5c8cb"), Color("#293c52"), Color("#8d3b2c"), Color("#b8a37e")]
	for i in range(4):
		var car := Node3D.new()
		car.name = "Ambient_Traffic_%02d" % i
		car.position = Vector3(-4.2 + float(i % 2) * 8.4, 0.0, -45.0 - float(i) * 38.0)
		var body := MeshInstance3D.new()
		var body_mesh := BoxMesh.new()
		body_mesh.size = Vector3(1.8, 0.62, 3.8)
		body.mesh = body_mesh
		var body_mat := StandardMaterial3D.new()
		body_mat.albedo_color = paints[i]
		body_mat.metallic = 0.48
		body_mat.roughness = 0.3
		body.material_override = body_mat
		body.position.y = 0.68
		car.add_child(body)
		var cabin := MeshInstance3D.new()
		var cabin_mesh := BoxMesh.new()
		cabin_mesh.size = Vector3(1.35, 0.62, 1.75)
		cabin.mesh = cabin_mesh
		var glass := StandardMaterial3D.new()
		glass.albedo_color = Color("#142b3a")
		glass.metallic = 0.35
		cabin.material_override = glass
		cabin.position = Vector3(0, 1.24, 0.15)
		car.add_child(cabin)
		for side in [-1.0, 1.0]:
			for axle in [-1.15, 1.15]:
				var wheel := MeshInstance3D.new()
				var wheel_mesh := CylinderMesh.new()
				wheel_mesh.top_radius = 0.34
				wheel_mesh.bottom_radius = 0.34
				wheel_mesh.height = 0.22
				wheel.mesh = wheel_mesh
				wheel.rotation.z = PI / 2.0
				wheel.position = Vector3(side * 0.9, 0.38, axle)
				var tire := StandardMaterial3D.new()
				tire.albedo_color = Color("#101216")
				wheel.material_override = tire
				car.add_child(wheel)
		add_child(car)
		traffic_cars.append(car)


func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.035, 0.075, 0.15)
	sky_material.sky_horizon_color = Color(0.86, 0.39, 0.19)
	sky_material.ground_bottom_color = Color(0.035, 0.045, 0.06)
	sky_material.ground_horizon_color = Color(0.2, 0.16, 0.14)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.55, 0.62, 0.72)
	var user_config := ConfigFile.new()
	user_config.load("user://road_of_persia.cfg")
	var quality_level := clampi(int(user_config.get_value("graphics", "quality", 1)), 0, 2)
	environment.ambient_light_energy = 0.58 if quality_level == 0 else (0.82 if quality_level == 2 else 0.72)
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = environment
	add_child(world)

	day_light = DirectionalLight3D.new()
	day_light.rotation_degrees = Vector3(-35, -25, 0)
	day_light.light_color = Color(1.0, 0.78, 0.61)
	day_light.shadow_enabled = quality_level > 0
	add_child(day_light)


func _build_osm_world() -> bool:
	var map_builder_script := load("res://scripts/osm_world_builder.gd")
	if map_builder_script == null or not FileAccess.file_exists("res://data/tehran_alborz.geojson"):
		return false
	var map_builder := Node3D.new()
	map_builder.name = "OpenStreetMap_Tehran_Alborz"
	map_builder.set_script(map_builder_script)
	add_child(map_builder)
	if int(map_builder.get("loaded_feature_count")) <= 0:
		map_builder.queue_free()
		return false
	return true

func _build_test_road() -> void:
	_add_static_box("Road_Surface", Vector3(0, -0.18, -65), Vector3(18, 0.35, 220), Color(0.045, 0.052, 0.064))
	var asphalt := MeshInstance3D.new()
	asphalt.name = "Procedural_Asphalt_Surface"
	var asphalt_mesh := PlaneMesh.new()
	asphalt_mesh.size = Vector2(18, 220)
	asphalt.mesh = asphalt_mesh
	asphalt.position = Vector3(0, 0.006, -65)
	var asphalt_shader := Shader.new()
	asphalt_shader.code = "shader_type spatial;\nvoid fragment(){ vec2 p = UV * vec2(82.0, 520.0); float n = fract(sin(dot(floor(p), vec2(127.1, 311.7))) * 43758.5453); float grain = (n - 0.5) * 0.035; ALBEDO = vec3(0.052, 0.058, 0.067) + vec3(grain); ROUGHNESS = 0.96; }"
	var asphalt_mat := ShaderMaterial.new()
	asphalt_mat.shader = asphalt_shader
	asphalt.material_override = asphalt_mat
	add_child(asphalt)

	_add_static_box("Left_Shoulder", Vector3(-10, -0.1, -65), Vector3(2, 0.5, 220), Color(0.22, 0.19, 0.16))
	_add_static_box("Right_Shoulder", Vector3(10, -0.1, -65), Vector3(2, 0.5, 220), Color(0.22, 0.19, 0.16))
	for z in range(-165, 35, 12):
		_add_visual_box("Lane_Mark", Vector3(0, 0.015, z), Vector3(0.18, 0.025, 5.5), Color(0.88, 0.83, 0.7))
	for side in [-1.0, 1.0]:
		for i in range(12):
			var z_pos := -i * 18.0
			var height := 12.0 + float((i * 7) % 17)
			_add_visual_box("Alborz_Ridge", Vector3(side * (22.0 + float(i % 3) * 7.0), height * 0.5 - 1.0, z_pos), Vector3(18, height, 24), Color(0.12, 0.16, 0.2))
	# Roadside lights and low barriers give the first route a stronger sense of scale.
	for side in [-1.0, 1.0]:
		for i in range(10):
			var z := -i * 21.0 - 8.0
			_add_visual_box("Road_Barrier", Vector3(side * 9.6, 0.42, z), Vector3(0.28, 0.8, 13.0), Color(0.3, 0.32, 0.34))
			_add_visual_box("Lamp_Post", Vector3(side * 11.0, 3.0, z), Vector3(0.16, 6.0, 0.16), Color(0.16, 0.18, 0.2))
			_add_visual_box("Lamp_Head", Vector3(side * 11.0, 6.0, z), Vector3(0.8, 0.12, 0.35), Color(1.0, 0.68, 0.36))

	# Tehran-Alborz approach: layered low-rise blocks, balconies and lit windows.
	_build_roadside_city()
	_build_mountain_backdrop()
	_build_landscape_details()

func _build_landscape_details() -> void:
	# Wide terrain shelves and scattered rock formations frame the highway.
	for side in [-1.0, 1.0]:
		var terrain := MeshInstance3D.new()
		terrain.name = "Alborz_Desert_Terrain"
		var terrain_mesh := PlaneMesh.new()
		terrain_mesh.size = Vector2(52, 230)
		terrain.mesh = terrain_mesh
		var terrain_mat := StandardMaterial3D.new()
		terrain_mat.albedo_color = Color("#554b40") if side < 0 else Color("#48453f")
		terrain_mat.roughness = 1.0
		terrain.material_override = terrain_mat
		terrain.position = Vector3(side * 36.0, -0.22, -70.0)
		add_child(terrain)
		for rock_index in range(30):
			var z := -float(rock_index) * 7.2 - float((rock_index * 13) % 5)
			var rock := MeshInstance3D.new()
			rock.name = "Alborz_Roadside_Boulder"
			var rock_mesh := SphereMesh.new()
			rock_mesh.radius = 1.0
			rock_mesh.height = 1.5
			rock.mesh = rock_mesh
			rock.scale = Vector3(1.0 + float(rock_index % 3) * 0.45, 0.55 + float(rock_index % 2) * 0.35, 0.8 + float(rock_index % 4) * 0.25)
			rock.position = Vector3(side * (14.0 + float((rock_index * 7) % 17)), -0.05, z)
			var rock_mat := StandardMaterial3D.new()
			rock_mat.albedo_color = Color("#655b50") if rock_index % 2 == 0 else Color("#777064")
			rock_mat.roughness = 1.0
			rock.material_override = rock_mat
			add_child(rock)
	# Road reflectors and continuous edge lines improve readability at speed.
	for side in [-1.0, 1.0]:
		_add_visual_box("Road_Edge_Line", Vector3(side * 8.35, 0.012, -65), Vector3(0.12, 0.025, 220), Color("#d9c9a7"))
		for marker_index in range(36):
			_add_visual_box("Reflective_Road_Stud", Vector3(side * 8.0, 0.035, -float(marker_index) * 6.0 - 4.0), Vector3(0.16, 0.04, 0.28), Color("#d9a56b"))
	# A small grove of mountain pines gives the approach a more natural silhouette.
	for tree_index in range(18):
		var side := -1.0 if tree_index % 2 == 0 else 1.0
		var z := -float(tree_index) * 10.5 - 16.0
		var x := side * (13.0 + float((tree_index * 9) % 9))
		var trunk := MeshInstance3D.new()
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.12
		trunk_mesh.bottom_radius = 0.22
		trunk_mesh.height = 2.4
		trunk.mesh = trunk_mesh
		trunk.position = Vector3(x, 1.1, z)
		var trunk_mat := StandardMaterial3D.new()
		trunk_mat.albedo_color = Color("#49382c")
		trunk.material_override = trunk_mat
		add_child(trunk)
		for crown_index in range(3):
			var crown := MeshInstance3D.new()
			var crown_mesh := SphereMesh.new()
			crown_mesh.radius = 1.0
			crown_mesh.height = 1.8
			crown.mesh = crown_mesh
			crown.scale = Vector3(0.9 - crown_index * 0.12, 0.8, 0.9 - crown_index * 0.12)
			crown.position = Vector3(x, 2.0 + crown_index * 0.72, z)
			var crown_mat := StandardMaterial3D.new()
			crown_mat.albedo_color = Color("#34483c") if crown_index % 2 == 0 else Color("#405344")
			crown_mat.roughness = 1.0
			crown.material_override = crown_mat
			add_child(crown)


func _build_roadside_city() -> void:
	var facade_colors := [Color("#55545a"), Color("#6b6258"), Color("#454f59"), Color("#786b5c")]
	for side in [-1.0, 1.0]:
		for block in range(7):
			var z := -18.0 - float(block) * 25.0
			var width := 9.0 + float(block % 3) * 2.0
			var height := 11.0 + float((block * 7) % 4) * 3.0
			var x := side * (18.0 + float(block % 2) * 4.0)
			var tint: Color = facade_colors[block % facade_colors.size()]
			_add_visual_box("Tehran_Block", Vector3(x, height * 0.5 - 0.1, z), Vector3(width, height, 13.0), tint)
			_add_visual_box("Roof_Cornice", Vector3(x, height - 0.05, z), Vector3(width + 0.35, 0.28, 13.3), Color("#33383e"))
			for floor_index in range(1, int(height / 3.0)):
				for window_index in range(3):
					var wx := x - width * 0.32 + float(window_index) * width * 0.32
					var wy := 1.5 + float(floor_index) * 2.7
					_add_visual_box("Warm_Window", Vector3(wx, wy, z - 6.57), Vector3(1.15, 1.35, 0.06), Color(1.0, 0.66, 0.34))
			# Ground-floor storefront and a narrow illuminated sign.
			_add_visual_box("Shopfront", Vector3(x, 1.2, z - 6.62), Vector3(width * 0.72, 2.0, 0.08), Color("#17242b"))
			_add_visual_box("Persian_Street_Sign", Vector3(x, height - 1.0, z - 6.7), Vector3(width * 0.48, 0.42, 0.08), Color("#c28b48"))

func _build_mountain_backdrop() -> void:
	# Layered angular mountain ridges replace the flat dark skyline.
	for side in [-1.0, 1.0]:
		for ridge in range(8):
			var z := -float(ridge) * 29.0 - 30.0
			var peak_height := 19.0 + float((ridge * 11) % 17)
			var peak_width := 23.0 + float(ridge % 3) * 8.0
			var peak := MeshInstance3D.new()
			peak.name = "Alborz_Faceted_Peak"
			var prism := PrismMesh.new()
			prism.size = Vector3(peak_width, peak_height, 28.0)
			peak.mesh = prism
			var stone := StandardMaterial3D.new()
			stone.albedo_color = Color("#202b38") if ridge % 2 == 0 else Color("#30323b")
			stone.roughness = 1.0
			peak.material_override = stone
			peak.position = Vector3(side * (31.0 + float(ridge % 3) * 8.0), peak_height * 0.5 - 2.0, z)
			add_child(peak)

func _add_static_box(label: String, pos: Vector3, dimensions: Vector3, tint: Color) -> void:
	var body := StaticBody3D.new()
	body.name = label
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mesh_instance.material_override = mat
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	body.position = pos
	add_child(body)

func _add_visual_box(label: String, pos: Vector3, dimensions: Vector3, tint: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mesh_instance.material_override = mat
	mesh_instance.position = pos
	add_child(mesh_instance)

func _spawn_player() -> void:
	player = PLAYER_CAR.new() as CharacterBody3D
	player.name = "R01_CHEETAH"
	player.position = Vector3(0, 0.05, 0)
	add_child(player)

	camera_rig = Node3D.new()
	camera_rig.name = "CameraRig"
	player.add_child(camera_rig)
	camera = Camera3D.new()
	camera.current = true
	camera_rig.add_child(camera)
	_apply_camera_mode()

func _apply_camera_mode() -> void:
	if not camera or camera_modes.is_empty():
		return
	var mode: Dictionary = camera_modes[camera_index]
	camera.position = mode.position
	camera.rotation_degrees = Vector3(-12, 0, 0)
	camera.fov = mode.fov

func _cycle_camera() -> void:
	camera_index = (camera_index + 1) % camera_modes.size()
	_apply_camera_mode()

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "MobileHUD"
	add_child(layer)

	var top_panel := PanelContainer.new()
	top_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	top_panel.offset_left = 22
	top_panel.offset_top = 18
	top_panel.offset_right = 250
	top_panel.offset_bottom = 132
	layer.add_child(top_panel)
	var column := VBoxContainer.new()
	top_panel.add_child(column)
	speed_label = Label.new()
	speed_label.text = "000 KM/H"
	speed_label.add_theme_font_size_override("font_size", 31)
	column.add_child(speed_label)
	nitro_label = Label.new()
	nitro_label.text = "NITRO  100%"
	nitro_label.add_theme_font_size_override("font_size", 18)
	column.add_child(nitro_label)
	map_source_label = Label.new()
	map_source_label.name = "MapSourceStatus"
	map_source_label.text = "OSM MAP ACTIVE" if osm_map_active else "TEST TRACK  •  MAP DATA MISSING"
	map_source_label.add_theme_font_size_override("font_size", 11)
	map_source_label.add_theme_color_override("font_color", Color("#8fd1a2") if osm_map_active else Color("#e5b16d"))
	column.add_child(map_source_label)

	var camera_button := _make_hud_button("CAMERA", Vector2(-142, 18), Vector2(-22, 68), true)
	camera_button.pressed.connect(_cycle_camera)
	layer.add_child(camera_button)

	# LEFT: steering cluster
	_add_touch_button(layer, "◀", "steer_left", false, 24, 24, 148, 148)
	_add_touch_button(layer, "▶", "steer_right", false, 162, 24, 286, 148)
	# RIGHT: pedals and nitro
	_add_touch_button(layer, "BRAKE", "brake", true, -326, 24, -168, 148)
	_add_touch_button(layer, "GAS", "accelerate", true, -158, 24, -8, 148)
	_add_touch_button(layer, "NITRO  BOOST", "nitro", true, -158, 160, -8, 238)

	var hint := Label.new()
	hint.text = "HOLD TO DRIVE  •  SWIPE NOT REQUIRED"
	hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint.offset_left = -150
	hint.offset_top = -34
	hint.offset_right = 150
	hint.offset_bottom = -12
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color(0.82, 0.86, 0.9, 0.72))
	layer.add_child(hint)

func _make_hud_button(caption: String, left: Vector2, right: Vector2, right_anchored: bool) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(right.x - left.x, right.y - left.y)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 13)
	button.add_theme_color_override("font_color", Color("#fff4e7"))
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.09, 0.13, 0.82)
	style.border_color = Color("#d18b55")
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", style)
	if right_anchored:
		button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	else:
		button.set_anchors_preset(Control.PRESET_TOP_LEFT)
	button.offset_left = left.x
	button.offset_top = left.y
	button.offset_right = right.x
	button.offset_bottom = right.y
	return button

func _add_touch_button(layer: CanvasLayer, caption: String, action: String, right_side: bool, left: float, top: float, right: float, bottom: float) -> void:
	var button := Button.new()
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(right - left, bottom - top)
	button.add_theme_font_size_override("font_size", 38 if caption == "◀" or caption == "▶" else 22)
	button.add_theme_color_override("font_color", Color("#fff7ee"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.04, 0.08, 0.12, 0.72)
	normal.border_color = Color(0.85, 0.55, 0.32, 0.92)
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(22)
	button.add_theme_stylebox_override("normal", normal)
	var pressed := normal.duplicate()
	pressed.bg_color = Color(0.62, 0.22, 0.1, 0.92)
	button.add_theme_stylebox_override("pressed", pressed)
	if right_side:
		button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	else:
		button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	button.offset_left = left
	button.offset_top = -bottom
	button.offset_right = right
	button.offset_bottom = -top
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	layer.add_child(button)
	touch_buttons.append(button)
