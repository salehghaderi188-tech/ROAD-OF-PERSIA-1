extends Node3D

const STEERING_WHEEL_CONTROL = preload("res://scripts/steering_wheel.gd")
const OSM_MAP_BUILDER = preload("res://scripts/osm_map_builder.gd")
const CAR_CATALOG = preload("res://scripts/car_catalog.gd")

var car: CharacterBody3D
var follow_camera: Camera3D
var hud: Label
var speed: Label
var status: Label
var countdown_label: Label
var elapsed := 0.0
var drift_score := 0.0
var checkpoint_score := 0
var crew_score := 0
var pursuit_heat := 0.0
var race_started := false
var race_finished := false
var player_caught := false
var next_checkpoint := 0
var best_lap := 0.0
var ai_cars: Array[CharacterBody3D] = []
var checkpoint_z := [-70.0, -160.0, -250.0, -340.0, -430.0]
var lang := "fa"
var finish_overlay: Control
var used_shortcuts: Array[String] = []
var osm_data_counts := {"roads": 0, "buildings": 0, "waterways": 0}
var steering_wheel: Control
var steering_value := 0.0
var camera_button: Button
var world_environment: WorldEnvironment
var world_env: Environment
var sky_material: ProceduralSkyMaterial
var sun_light: DirectionalLight3D
var precipitation: CPUParticles3D
var precipitation_quad: QuadMesh
var weather_index := 0
var weather_names := ["clear", "rain", "fog", "snow"]
var day_phase := 0.28
var engine_player: AudioStreamPlayer
var radio_player: AudioStreamPlayer
var ambience_player: AudioStreamPlayer
var engine_playback: AudioStreamGeneratorPlayback
var radio_playback: AudioStreamGeneratorPlayback
var ambience_playback: AudioStreamGeneratorPlayback
var engine_phase := 0.0
var radio_phase := 0.0
var audio_clock := 0.0
var radio_enabled := true
var cinematic_active := false
var cinematic_skip_requested := false
var cinematic_camera: Camera3D
var cinematic_actors: Array[Node3D] = []
var story_campfire: OmniLight3D
var driver_roster := [
	{"name_fa": "رها | سایه", "name_en": "RAHA | SHADOW", "style": "precise", "speed": 17.0, "color": Color(0.12, 0.72, 0.86)},
	{"name_fa": "کاوه | آهن", "name_en": "KAVEH | IRON", "style": "blocker", "speed": 16.0, "color": Color(0.9, 0.24, 0.14)},
	{"name_fa": "آذر | شراره", "name_en": "AZAR | SPARK", "style": "aggressive", "speed": 19.0, "color": Color(1.0, 0.57, 0.12)},
	{"name_fa": "باران | موج", "name_en": "BARAN | WAVE", "style": "drifter", "speed": 15.5, "color": Color(0.34, 0.8, 0.4)},
	{"name_fa": "نادر | رعد", "name_en": "NADER | THUNDER", "style": "aggressive", "speed": 18.0, "color": Color(0.69, 0.39, 0.9)},
	{"name_fa": "پلیس ویژه", "name_en": "HIGHWAY UNIT", "style": "pursuit", "speed": 21.0, "color": Color(0.08, 0.16, 0.3)}
]

func _ready():
	lang = GameManager.language
	input_setup()
	world_setup()
	apply_device_settings()
	car_setup()
	hud_setup()
	audio_setup()
	start_countdown()

func t(fa: String, en: String) -> String:
	return fa if lang == "fa" else en

func input_setup():
	for action in ["accelerate", "brake", "reverse", "left", "right", "nitro", "drift"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	for pair in [["accelerate", KEY_W], ["brake", KEY_S], ["reverse", KEY_X], ["left", KEY_A], ["right", KEY_D], ["nitro", KEY_SHIFT], ["drift", KEY_SPACE]]:
		var event := InputEventKey.new()
		event.physical_keycode = pair[1]
		InputMap.action_add_event(pair[0], event)

func box(name: String, position: Vector3, size: Vector3, color: Color, solid := true) -> MeshInstance3D:
	var body := StaticBody3D.new()
	body.name = name + "Body"
	body.position = position
	add_child(body)
	var mesh := BoxMesh.new()
	mesh.size = size
	var visual := MeshInstance3D.new()
	visual.name = name
	visual.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	visual.material_override = material
	body.add_child(visual)
	if solid:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.add_child(collision)
	return visual

func world_setup():
	world_environment = WorldEnvironment.new()
	world_env = Environment.new()
	world_env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky_material = ProceduralSkyMaterial.new()
	sky.sky_material = sky_material
	world_env.sky = sky
	world_env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	world_env.ambient_light_energy = 0.7
	world_env.fog_enabled = true
	world_env.fog_light_color = Color(0.58, 0.66, 0.78)
	world_env.fog_density = 0.001
	world_environment.environment = world_env
	add_child(world_environment)
	sun_light = DirectionalLight3D.new()
	sun_light.rotation_degrees = Vector3(-42, -25, 0)
	sun_light.light_energy = 1.25
	add_child(sun_light)
	box("Terrain", Vector3(0, -1, -220), Vector3(240, 1, 600), Color(0.32, 0.29, 0.23))
	var asphalt := box("Asphalt", Vector3(0, -0.35, -220), Vector3(14, 0.25, 600), Color(0.055, 0.06, 0.065))
	asphalt.add_to_group("road_surface")
	for z in range(-500, 80, 12):
		box("LaneMark", Vector3(0, -0.19, z), Vector3(0.16, 0.04, 5), Color(0.94, 0.9, 0.78), false)
	for side in [-1, 1]:
		for z in range(-500, 50, 20):
			if side < 0 and z <= -105 and z >= -205:
				continue
			if side > 0 and z <= -285 and z >= -385:
				continue
			box("Barrier", Vector3(side * 8, 0.35, z), Vector3(0.18, 0.7, 18), Color(0.52, 0.55, 0.57))
		for i in range(14):
			var z := -i * 38.0 - 20
			if side < 0:
				box("RockSlope", Vector3(side * 27, 12, z), Vector3(26, 26, 42), Color(0.34, 0.32, 0.29))
			else:
				box("Building", Vector3(side * 24, 8, z), Vector3(12, 16, 16), Color(0.42, 0.43, 0.44))
	build_shortcuts()
	create_precipitation()
	create_road_lamps()
	if GameManager.selected_mode == "story":
		build_story_environment()
	add_sign(Vector3(-10, 0, -70), t("تهران ←   کرج →", "TEHRAN ←   KARAJ →"), t("پیچ خطرناک", "DANGEROUS CURVE"))
	add_sign(Vector3(10, 0, -230), t("خروجی بعدی", "NEXT EXIT"), t("محدودیت سرعت ۸۰", "SPEED LIMIT 80"))
	for i in checkpoint_z.size():
		var marker := MeshInstance3D.new()
		var ring := TorusMesh.new()
		ring.inner_radius = 6.5
		ring.outer_radius = 6.8
		marker.mesh = ring
		marker.position = Vector3(0, 1.2, checkpoint_z[i])
		marker.rotation_degrees.x = 90
		marker.name = "Checkpoint" + str(i)
		add_child(marker)
	var map_extent := 350.0 if GameManager.graphics_quality == "low" else 600.0
	osm_data_counts = OSM_MAP_BUILDER.load_file(self, "res://data/tehran_alborz.geojson", 35.72, 51.3, map_extent)

func add_road_segment(start: Vector3, finish: Vector3, width: float, color: Color):
	var delta := finish - start
	var segment := box("ShortcutRoad", (start + finish) * 0.5, Vector3(width, 0.28, delta.length()), color)
	segment.get_parent().rotation.y = atan2(delta.x, delta.z)
	segment.add_to_group("road_surface")

func build_shortcuts():
	var road_color := Color(0.075, 0.08, 0.085)
	add_road_segment(Vector3(0, -0.22, -105), Vector3(-12, -0.22, -140), 11, road_color)
	add_road_segment(Vector3(-12, -0.22, -140), Vector3(-12, -0.22, -185), 11, road_color)
	add_road_segment(Vector3(-12, -0.22, -185), Vector3(0, -0.22, -220), 11, road_color)
	box("MineRoof", Vector3(-12, 5.2, -162), Vector3(11.5, 0.8, 54), Color(0.16, 0.17, 0.18))
	for side in [-1, 1]:
		box("MinePillar", Vector3(-12 + side * 5.4, 2.2, -162), Vector3(0.7, 4.5, 0.8), Color(0.24, 0.22, 0.2))
	for z in [-140, -158, -176]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(-12, 4.4, z)
		lamp.light_color = Color(1.0, 0.48, 0.16)
		lamp.omni_range = 10
		lamp.light_energy = 0.7
		add_child(lamp)
	add_road_segment(Vector3(0, -0.22, -275), Vector3(12, 1.0, -310), 11, road_color)
	add_road_segment(Vector3(12, 1.0, -310), Vector3(12, 1.0, -360), 11, road_color)
	add_road_segment(Vector3(12, 1.0, -360), Vector3(0, -0.22, -395), 11, road_color)
	for side in [-1, 1]:
		box("BridgeRail", Vector3(12 + side * 5.3, 2.0, -340), Vector3(0.35, 1.5, 92), Color(0.43, 0.48, 0.52))
	for z in [-315, -340, -365]:
		for side in [-1, 1]:
			box("BridgeSupport", Vector3(12 + side * 10, -10, z), Vector3(1.4, 22, 1.4), Color(0.34, 0.34, 0.33))
	var river := box("RiverWater", Vector3(12, -8.0, -340), Vector3(42, 0.08, 86), Color(0.08, 0.23, 0.32), false)
	var water_material := StandardMaterial3D.new()
	water_material.albedo_color = Color(0.06, 0.21, 0.31, 0.82)
	water_material.roughness = 0.16
	water_material.metallic = 0.12
	water_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	river.material_override = water_material
	add_sign(Vector3(-4, 0, -108), t("ورودی معدن", "MINE ACCESS"), t("راه فرعی", "HIDDEN ROUTE"))
	add_sign(Vector3(4, 0, -278), t("پل دره", "CANYON BRIDGE"), t("میان‌بر", "SHORTCUT"))

func build_story_environment():
	for i in range(18):
		var side := -1 if i % 2 == 0 else 1
		var z := -45.0 - i * 24.0
		var x := side * (15.0 + (i % 5) * 3.5)
		var pine := MeshInstance3D.new()
		pine.name = "ForestPine" + str(i)
		var pine_mesh := CylinderMesh.new()
		pine_mesh.top_radius = 0.2
		pine_mesh.bottom_radius = 2.4
		pine_mesh.height = 7.5
		pine.mesh = pine_mesh
		pine.position = Vector3(x, 2.8, z)
		var pine_material := StandardMaterial3D.new()
		pine_material.albedo_color = Color(0.075, 0.14, 0.11)
		pine_material.roughness = 0.96
		pine.material_override = pine_material
		add_child(pine)
	for i in range(5):
		var mountain := MeshInstance3D.new()
		mountain.name = "DistantMountain" + str(i)
		var mountain_mesh := PrismMesh.new()
		mountain_mesh.size = Vector3(58.0, 32.0, 24.0)
		mountain.mesh = mountain_mesh
		mountain.position = Vector3(-76.0 + i * 38.0, 13.0, -220.0 - i * 18.0)
		mountain.rotation_degrees.z = 180
		var mountain_material := StandardMaterial3D.new()
		mountain_material.albedo_color = Color(0.18, 0.19, 0.21)
		mountain_material.roughness = 1.0
		mountain.material_override = mountain_material
		add_child(mountain)
	var tent := MeshInstance3D.new()
	tent.name = "MountainTent"
	var tent_mesh := PrismMesh.new()
	tent_mesh.size = Vector3(8.0, 4.5, 11.0)
	tent.mesh = tent_mesh
	tent.position = Vector3(-11.0, 1.8, -38.0)
	tent.rotation_degrees.y = 12
	var tent_material := StandardMaterial3D.new()
	tent_material.albedo_color = Color(0.48, 0.28, 0.16)
	tent_material.roughness = 0.92
	tent.material_override = tent_material
	add_child(tent)
	var campfire := MeshInstance3D.new()
	campfire.name = "Campfire"
	var fire_mesh := CylinderMesh.new()
	fire_mesh.top_radius = 0.9
	fire_mesh.bottom_radius = 1.2
	fire_mesh.height = 0.22
	campfire.mesh = fire_mesh
	campfire.position = Vector3(-5.0, -0.05, -42.0)
	var fire_material := StandardMaterial3D.new()
	fire_material.albedo_color = Color(1.0, 0.22, 0.04)
	fire_material.emission_enabled = true
	fire_material.emission = Color(1.0, 0.24, 0.02)
	fire_material.emission_energy_multiplier = 3.0
	campfire.material_override = fire_material
	add_child(campfire)
	story_campfire = OmniLight3D.new()
	story_campfire.name = "CampfireLight"
	story_campfire.position = Vector3(-5.0, 2.0, -42.0)
	story_campfire.light_color = Color(1.0, 0.38, 0.12)
	story_campfire.light_energy = 3.2
	story_campfire.omni_range = 18.0
	add_child(story_campfire)
	var flag := MeshInstance3D.new()
	flag.name = "StoryFlag"
	var flag_mesh := BoxMesh.new()
	flag_mesh.size = Vector3(3.8, 2.0, 0.12)
	flag.mesh = flag_mesh
	flag.position = Vector3(-14.0, 4.2, -38.0)
	var flag_material := StandardMaterial3D.new()
	flag_material.albedo_color = Color(0.73, 0.16, 0.1)
	flag.material_override = flag_material
	add_child(flag)

func create_precipitation():
	precipitation = CPUParticles3D.new()
	precipitation.name = "WeatherParticles"
	precipitation.amount = 350
	precipitation.lifetime = 1.2
	precipitation.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	precipitation.emission_box_extents = Vector3(18, 1, 24)
	precipitation.position = Vector3(0, 18, 0)
	precipitation.direction = Vector3(0.08, -1, 0)
	precipitation.spread = 8.0
	precipitation.initial_velocity_min = 22.0
	precipitation.initial_velocity_max = 34.0
	precipitation.gravity = Vector3(0, -3, 0)
	precipitation.color = Color(0.65, 0.78, 1.0, 0.52)
	var quad := QuadMesh.new()
	quad.size = Vector2(0.04, 0.7)
	precipitation_quad = quad
	var particle_material := StandardMaterial3D.new()
	particle_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	particle_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	particle_material.albedo_color = Color(0.7, 0.82, 1.0, 0.55)
	quad.material = particle_material
	precipitation.mesh = quad
	precipitation.emitting = false
	add_child(precipitation)

func create_road_lamps():
	var spacing := 160 if GameManager.graphics_quality == "low" else 80
	for z in range(-400, 1, spacing):
		for side in [-1, 1]:
			var x: float = float(side) * 7.3
			box("RoadLampPost", Vector3(x, 3.2, z), Vector3(0.16, 6.4, 0.16), Color(0.18, 0.2, 0.23))
			box("RoadLampArm", Vector3(x - side * 0.9, 6.25, z), Vector3(1.8, 0.12, 0.12), Color(0.18, 0.2, 0.23), false)
			var lamp := OmniLight3D.new()
			lamp.position = Vector3(x - side * 1.2, 6.0, z)
			lamp.light_color = Color(1.0, 0.72, 0.42)
			lamp.light_energy = 0.0
			lamp.omni_range = 14
			lamp.add_to_group("road_lamps")
			add_child(lamp)

func add_sign(position: Vector3, top: String, bottom: String):
	box("SignPost", position + Vector3(0, 2, 0), Vector3(0.15, 4, 0.15), Color(0.5, 0.5, 0.5))
	box("SignBoard", position + Vector3(0, 3.5, 0), Vector3(5, 1.6, 0.2), Color(0.02, 0.28, 0.16))
	var label := Label3D.new()
	label.text = top + "\n" + bottom
	label.font_size = 26
	label.pixel_size = 0.012
	label.position = position + Vector3(-2.3, 3.3, 0.12)
	add_child(label)

func car_setup():
	car = CharacterBody3D.new()
	car.name = "PlayerCar"
	car.position = Vector3(0, 1, 0)
	add_child(car)
	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(2, 1, 4)
	shape.shape = box_shape
	car.add_child(shape)
	var car_data := CAR_CATALOG.car(GameManager.selected_car)
	var has_vehicle_model := false
	if ResourceLoader.exists(car_data.path):
		var packed: Resource = load(car_data.path)
		if packed is PackedScene:
			var vehicle: Node = packed.instantiate()
			vehicle.scale = Vector3.ONE * 2.0
			car.add_child(vehicle)
			has_vehicle_model = true
	if not has_vehicle_model:
		var fallback := MeshInstance3D.new()
		fallback.mesh = BoxMesh.new()
		fallback.scale = Vector3(1.8, 0.8, 3.8)
		fallback.position.y = 0.1
		var fallback_material := StandardMaterial3D.new()
		fallback_material.albedo_color = Color(0.82, 0.28, 0.12)
		fallback.material_override = fallback_material
		car.add_child(fallback)
	follow_camera = Camera3D.new()
	follow_camera.position = Vector3(0, 5.2, 10.5)
	follow_camera.rotation_degrees = Vector3(-18, 0, 0)
	car.add_child(follow_camera)
	apply_camera_mode()

func apply_camera_mode():
	match GameManager.camera_mode:
		"hood":
			follow_camera.position = Vector3(0, 1.65, -1.2)
			follow_camera.rotation_degrees = Vector3(-1, 0, 0)
			follow_camera.fov = 78.0
		"cockpit":
			follow_camera.position = Vector3(0, 1.45, 0.35)
			follow_camera.rotation_degrees = Vector3(-2, 0, 0)
			follow_camera.fov = 74.0
		_:
			GameManager.camera_mode = "chase"
			follow_camera.position = Vector3(0, 5.2, 10.5)
			follow_camera.rotation_degrees = Vector3(-18, 0, 0)
			follow_camera.fov = 70.0
	follow_camera.current = true

func cycle_camera():
	var modes := ["chase", "hood", "cockpit"]
	var current_index := modes.find(GameManager.camera_mode)
	GameManager.camera_mode = modes[(current_index + 1) % modes.size()]
	apply_camera_mode()
	GameManager.save_profile()
	if camera_button:
		camera_button.text = camera_mode_label()

func camera_mode_label() -> String:
	var labels_fa := {"chase": "دوربین تعقیب", "hood": "دوربین کاپوت", "cockpit": "دوربین کابین"}
	var labels_en := {"chase": "CHASE CAM", "hood": "HOOD CAM", "cockpit": "COCKPIT CAM"}
	return labels_fa[GameManager.camera_mode] if lang == "fa" else labels_en[GameManager.camera_mode]

func apply_device_settings():
	var quality := GameManager.graphics_quality
	Engine.max_fps = 30 if quality == "low" else 60
	sun_light.shadow_enabled = quality == "high"
	world_env.glow_enabled = quality == "high"
	precipitation.amount = 140 if quality == "low" else (350 if quality == "high" else 240)

func hud_setup():
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(24, 18)
	hud.add_theme_font_size_override("font_size", 21)
	hud.text = GameManager.mode_name(lang == "fa")
	layer.add_child(hud)
	speed = Label.new()
	speed.position = Vector2(24, 52)
	speed.add_theme_font_size_override("font_size", 19)
	layer.add_child(speed)
	status = Label.new()
	status.position = Vector2(24, 82)
	status.add_theme_font_size_override("font_size", 16)
	layer.add_child(status)
	if int(osm_data_counts.roads) > 0:
		var map_info := Label.new()
		map_info.position = Vector2(24, 108)
		map_info.text = "OSM • %d roads • %d buildings" % [osm_data_counts.roads, osm_data_counts.buildings]
		map_info.add_theme_font_size_override("font_size", 14)
		layer.add_child(map_info)
	var environment_button := Button.new()
	environment_button.text = t("هوا: آفتابی", "WEATHER: CLEAR")
	environment_button.anchor_left = 1.0
	environment_button.anchor_right = 1.0
	environment_button.offset_left = -300
	environment_button.offset_right = -182
	environment_button.offset_top = 18
	environment_button.offset_bottom = 62
	environment_button.pressed.connect(cycle_weather)
	environment_button.add_to_group("environment_controls")
	layer.add_child(environment_button)
	var radio_button := Button.new()
	radio_button.text = t("رادیو: روشن", "RADIO: ON")
	radio_button.anchor_left = 1.0
	radio_button.anchor_right = 1.0
	radio_button.offset_left = -178
	radio_button.offset_right = -70
	radio_button.offset_top = 18
	radio_button.offset_bottom = 62
	radio_button.pressed.connect(toggle_radio)
	radio_button.add_to_group("radio_controls")
	layer.add_child(radio_button)
	camera_button = Button.new()
	camera_button.text = camera_mode_label()
	camera_button.anchor_left = 1.0
	camera_button.anchor_right = 1.0
	camera_button.offset_left = -300
	camera_button.offset_right = -182
	camera_button.offset_top = 70
	camera_button.offset_bottom = 114
	camera_button.pressed.connect(cycle_camera)
	layer.add_child(camera_button)
	countdown_label = Label.new()
	countdown_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	countdown_label.add_theme_font_size_override("font_size", 72)
	layer.add_child(countdown_label)
	var row := HBoxContainer.new()
	row.anchor_top = 1
	row.anchor_bottom = 1
	row.offset_top = -92
	row.offset_bottom = -18
	row.anchor_left = 0.05
	row.anchor_right = 0.95
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	layer.add_child(row)
	for item in [["◀", "left"], ["▶", "right"], ["ترمز", "brake"], ["گاز", "accelerate"], ["عقب", "reverse"], ["نیترو", "nitro"], ["دریفت", "drift"]]:
		if item[1] == "left" and GameManager.control_mode == "wheel":
			steering_wheel = STEERING_WHEEL_CONTROL.new()
			steering_wheel.custom_minimum_size = Vector2(152, 74)
			steering_wheel.steering_changed.connect(func(value: float): steering_value = value)
			row.add_child(steering_wheel)
			continue
		if item[1] == "right" and GameManager.control_mode == "wheel":
			continue
		var button := Button.new()
		button.text = item[0]
		button.custom_minimum_size = Vector2(94, 64)
		var action: String = item[1]
		button.button_down.connect(func(): Input.action_press(action))
		button.button_up.connect(func(): Input.action_release(action))
		row.add_child(button)
	var menu := Button.new()
	menu.text = "MENU"
	menu.anchor_left = 1.0
	menu.anchor_right = 1.0
	menu.offset_left = -112
	menu.offset_right = -20
	menu.offset_top = 70
	menu.offset_bottom = 114
	menu.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/menu.tscn"))
	layer.add_child(menu)
	update_weather_button(environment_button)

func update_weather_button(button: Button):
	var labels_fa := ["هوا: آفتابی", "هوا: بارانی", "هوا: مه‌آلود", "هوا: برفی"]
	var labels_en := ["WEATHER: CLEAR", "WEATHER: RAIN", "WEATHER: FOG", "WEATHER: SNOW"]
	button.text = labels_fa[weather_index] if lang == "fa" else labels_en[weather_index]

func cycle_weather():
	weather_index = (weather_index + 1) % weather_names.size()
	var weather: String = weather_names[weather_index]
	precipitation.emitting = weather in ["rain", "snow"]
	if weather == "snow":
		precipitation.direction = Vector3(0, -1, 0)
		precipitation.spread = 32
		precipitation.initial_velocity_min = 2.0
		precipitation.initial_velocity_max = 5.0
		precipitation.gravity = Vector3(0, -0.5, 0)
		precipitation.color = Color(0.92, 0.96, 1.0, 0.8)
		precipitation_quad.size = Vector2(0.18, 0.18)
	else:
		precipitation.direction = Vector3(0.08, -1, 0)
		precipitation.spread = 8.0
		precipitation.initial_velocity_min = 22.0
		precipitation.initial_velocity_max = 34.0
		precipitation.gravity = Vector3(0, -3, 0)
		precipitation.color = Color(0.65, 0.78, 1.0, 0.52)
		precipitation_quad.size = Vector2(0.04, 0.7)
	world_env.fog_density = [0.0007, 0.002, 0.009, 0.004][weather_index]
	world_env.fog_light_color = [Color(0.58, 0.66, 0.78), Color(0.38, 0.48, 0.62), Color(0.68, 0.72, 0.78), Color(0.8, 0.86, 0.95)][weather_index]
	for road in get_tree().get_nodes_in_group("road_surface"):
		var material := road.material_override as StandardMaterial3D
		if material:
			if not road.has_meta("base_color"):
				road.set_meta("base_color", material.albedo_color)
			var base_color: Color = road.get_meta("base_color")
			material.roughness = 0.23 if weather == "rain" else (0.82 if weather == "snow" else 0.68)
			material.metallic = 0.28 if weather == "rain" else 0.0
			material.albedo_color = Color(0.68, 0.72, 0.78) if weather == "snow" else (base_color.darkened(0.2) if weather == "rain" else base_color)
	var buttons := get_tree().get_nodes_in_group("environment_controls")
	if not buttons.is_empty():
		update_weather_button(buttons[0] as Button)

func toggle_radio():
	radio_enabled = not radio_enabled
	radio_player.stream_paused = not radio_enabled
	var buttons := get_tree().get_nodes_in_group("radio_controls")
	if not buttons.is_empty():
		(buttons[0] as Button).text = t("رادیو: روشن", "RADIO: ON") if radio_enabled else t("رادیو: خاموش", "RADIO: OFF")

func audio_setup():
	engine_player = create_generator_player("EngineAudio")
	radio_player = create_generator_player("RadioAudio")
	ambience_player = create_generator_player("AmbienceAudio")
	engine_playback = engine_player.get_stream_playback() as AudioStreamGeneratorPlayback
	radio_playback = radio_player.get_stream_playback() as AudioStreamGeneratorPlayback
	ambience_playback = ambience_player.get_stream_playback() as AudioStreamGeneratorPlayback

func create_generator_player(player_name: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = player_name
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = 22050
	generator.buffer_length = 0.25
	player.stream = generator
	add_child(player)
	player.play()
	return player

func _process(delta: float):
	update_day_cycle(delta)
	if story_campfire:
		story_campfire.light_energy = 3.2 + sin(audio_clock * 18.0) * 0.42 + sin(audio_clock * 31.0) * 0.18
	if precipitation.emitting and car != null:
		precipitation.global_position = car.global_position + Vector3(0, 17, 0)
	update_audio()

func update_day_cycle(delta: float):
	day_phase = fposmod(day_phase + delta / 360.0, 1.0)
	var sun_height := sin(day_phase * TAU)
	var daylight := clampf((sun_height + 0.08) / 0.82, 0.05, 1.0)
	var night := 1.0 - daylight
	sun_light.rotation_degrees = Vector3(day_phase * 360.0 - 90.0, -25.0, 0)
	sun_light.light_energy = lerpf(0.04, 1.35, daylight)
	sun_light.light_color = Color(1.0, 0.83, 0.62).lerp(Color(0.48, 0.6, 0.92), night)
	world_env.ambient_light_energy = lerpf(0.12, 0.85, daylight)
	sky_material.sky_top_color = Color(0.025, 0.045, 0.11).lerp(Color(0.22, 0.48, 0.82), daylight)
	sky_material.sky_horizon_color = Color(0.16, 0.2, 0.34).lerp(Color(0.78, 0.77, 0.68), daylight)
	for lamp in get_tree().get_nodes_in_group("road_lamps"):
		(lamp as OmniLight3D).light_energy = night * 1.6

func update_audio():
	if engine_playback == null or radio_playback == null or ambience_playback == null:
		return
	var sample_rate := 22050.0
	var speed_value := 0.0
	if car != null:
		speed_value = Vector2(car.velocity.x, car.velocity.z).length()
	var notes := [220.0, 261.63, 329.63, 293.66, 196.0, 246.94, 293.66, 261.63]
	var frame_count := engine_playback.get_frames_available()
	for frame in frame_count:
		var engine_frequency := 48.0 + speed_value * 3.2
		var engine_sample := sin(engine_phase) * 0.1 + sin(engine_phase * 2.0) * 0.035
		engine_playback.push_frame(Vector2(engine_sample, engine_sample))
		engine_phase = fposmod(engine_phase + TAU * engine_frequency / sample_rate, TAU)
		var note_index := int(audio_clock / 0.55) % notes.size()
		var note_progress := fposmod(audio_clock, 0.55) / 0.55
		var note_envelope := minf(minf(note_progress * 12.0, (1.0 - note_progress) * 7.0), 1.0)
		var radio_sample := sin(radio_phase) * 0.035 * note_envelope if radio_enabled else 0.0
		radio_playback.push_frame(Vector2(radio_sample, radio_sample))
		radio_phase = fposmod(radio_phase + TAU * notes[note_index] / sample_rate, TAU)
		var ambience_sample := sin(audio_clock * TAU * 47.0) * 0.008 + sin(audio_clock * TAU * 71.0) * 0.004
		if weather_names[weather_index] == "rain":
			ambience_sample += sin(audio_clock * TAU * 143.0) * 0.008
		ambience_playback.push_frame(Vector2(ambience_sample, ambience_sample))
		audio_clock += 1.0 / sample_rate

func start_countdown():
	if GameManager.selected_mode in ["sprint", "traffic", "crew", "pursuit", "story"]:
		spawn_ai()
	await play_race_cinematic()
	var countdown_timer := get_tree().create_timer(0.1)
	await countdown_timer.timeout
	for value in ["3", "2", "1", t("بزن بریم!", "GO!")]:
		countdown_label.text = value
		var delay := get_tree().create_timer(0.75)
		await delay.timeout
		if value == "3" or value == "2" or value == "1":
			continue
		race_started = true
	countdown_label.text = ""

func play_race_cinematic():
	cinematic_active = true
	cinematic_skip_requested = false
	cinematic_camera = Camera3D.new()
	cinematic_camera.name = "CinematicCamera"
	cinematic_camera.position = car.global_position + Vector3(0, 5, 15)
	add_child(cinematic_camera)
	cinematic_camera.look_at(car.global_position + Vector3(0, 1, 0))
	cinematic_camera.make_current()
	spawn_cinematic_actors()
	var camera_tween := create_tween()
	camera_tween.set_parallel(true)
	camera_tween.tween_property(cinematic_camera, "position", car.global_position + Vector3(7, 3.2, 8), 3.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	camera_tween.tween_property(cinematic_camera, "fov", 54.0, 3.2)
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var top_bar := ColorRect.new()
	top_bar.color = Color(0.01, 0.015, 0.025, 0.95)
	top_bar.anchor_right = 1.0
	top_bar.offset_bottom = 72
	layer.add_child(top_bar)
	var bottom_bar := ColorRect.new()
	bottom_bar.color = Color(0.01, 0.015, 0.025, 0.95)
	bottom_bar.anchor_top = 1.0
	bottom_bar.anchor_right = 1.0
	bottom_bar.offset_top = -126
	layer.add_child(bottom_bar)
	var speaker := Label.new()
	speaker.position = Vector2(32, 616)
	speaker.add_theme_font_size_override("font_size", 18)
	speaker.add_theme_color_override("font_color", Color(0.98, 0.58, 0.28))
	layer.add_child(speaker)
	var dialogue := Label.new()
	dialogue.position = Vector2(32, 650)
	dialogue.size = Vector2(900, 58)
	dialogue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue.add_theme_font_size_override("font_size", 21)
	layer.add_child(dialogue)
	var skip := Button.new()
	skip.text = t("رد شدن", "SKIP")
	skip.anchor_left = 1.0
	skip.anchor_right = 1.0
	skip.offset_left = -132
	skip.offset_right = -24
	skip.offset_top = 634
	skip.offset_bottom = 680
	skip.pressed.connect(func(): cinematic_skip_requested = true)
	layer.add_child(skip)
	var lines := cinematic_lines()
	for line in lines:
		speaker.text = line[0]
		dialogue.text = line[1]
		var remaining := 1.5
		while remaining > 0.0 and not cinematic_skip_requested:
			await get_tree().process_frame
			remaining -= get_process_delta_time()
		if cinematic_skip_requested:
			break
	camera_tween.kill()
	cinematic_camera.queue_free()
	layer.queue_free()
	for actor in cinematic_actors:
		actor.queue_free()
	cinematic_actors.clear()
	cinematic_active = false
	follow_camera.make_current()

func spawn_cinematic_actors():
	var cast := [
		{"name": "ARIANA", "role": t("مهندس خودرو", "VEHICLE ENGINEER"), "color": Color(0.9, 0.38, 0.18), "position": Vector3(-3.2, 0, -2.0)},
		{"name": "NIKA", "role": t("دیده‌بان مسیر", "ROUTE SCOUT"), "color": Color(0.12, 0.58, 0.76), "position": Vector3(3.2, 0, -2.0)}
	]
	if GameManager.selected_mode == "crew":
		cast[1].name = "ARASH"
		cast[1].role = t("راننده رقیب", "RIVAL DRIVER")
		cast[1].color = Color(0.62, 0.2, 0.17)
	for character in cast:
		var actor := Node3D.new()
		actor.name = str(character.name)
		actor.position = character.position
		add_child(actor)
		var body := MeshInstance3D.new()
		var body_mesh := CapsuleMesh.new()
		body_mesh.radius = 0.42
		body_mesh.height = 1.65
		body.mesh = body_mesh
		body.position.y = 0.9
		var body_material := StandardMaterial3D.new()
		body_material.albedo_color = character.color
		body_material.roughness = 0.82
		body.material_override = body_material
		actor.add_child(body)
		var head := MeshInstance3D.new()
		var head_mesh := SphereMesh.new()
		head_mesh.radius = 0.27
		head_mesh.height = 0.54
		head.mesh = head_mesh
		head.position.y = 1.95
		var head_material := StandardMaterial3D.new()
		head_material.albedo_color = Color(0.72, 0.53, 0.4)
		head.material_override = head_material
		actor.add_child(head)
		var tag := Label3D.new()
		tag.text = str(character.name) + "\n" + str(character.role)
		tag.font_size = 22
		tag.pixel_size = 0.01
		tag.position.y = 2.35
		actor.add_child(tag)
		var idle := actor.create_tween().set_loops()
		idle.tween_property(actor, "rotation:y", 0.12, 0.8)
		idle.tween_property(actor, "rotation:y", -0.12, 0.8)
		cinematic_actors.append(actor)

func cinematic_lines() -> Array:
	if GameManager.selected_mode == "pursuit":
		return [
			[t("نیکا | دیده‌بان", "NIKA | SCOUT"), t("واحد بزرگراه پشت سرت است؛ مسیر معدن هنوز باز است.", "Highway units are behind you. The mine passage is still open.")],
			[t("آریانا | گاراژ", "ARIANA | GARAGE"), t("گاز را نگه دار؛ از پیچ بعدی راه پل را پیدا می‌کنی.", "Keep moving. The bridge route is just past the next bend.")]
		]
	if GameManager.selected_mode == "crew":
		return [
			[t("آرش | رقیب", "ARASH | RIVAL"), t("گروه من تا آخرین پیچ جلو می‌ماند؛ ببین گروه تو دوام می‌آورد یا نه.", "My crew holds the lead to the last turn. Let's see if yours can keep up.")],
			[t("نیکا | دیده‌بان", "NIKA | SCOUT"), t("دو هم‌تیمی همراهت هستند؛ چک‌پوینت‌ها امتیاز گروه را بالا می‌برند.", "Two crew drivers are with you. Checkpoints build your team score.")]
		]
	if GameManager.selected_mode == "story":
		return [
			[t("آریانا | مهندس", "ARIANA | ENGINEER"), t("گرگ‌ومیش در جنگل می‌پیچد؛ آتش کمپ مرز جاده است، نه پایان راه.", "Twilight folds through the forest. The campfire marks the road, not the finish.")],
			[t("نیکا | دیده‌بان", "NIKA | SCOUT"), t("جلگه پشت سرت، قله جلو تو. پلنگ باید مسیر را با نگاه و خودرو بخواند.", "The plain is behind you, the summit ahead. Read the road with instinct and machine.")],
			[t("شبح | پیام ناشناس", "THE GHOST | UNKNOWN"), t("قدرت یک ماشین را می‌سازد؛ ظرافت کاربر، جاده را به یاد می‌سپارد.", "Power builds a machine. Precision makes the road unforgettable.")]
		]
	return [
		[t("نیکا | دیده‌بان", "NIKA | SCOUT"), t("مسیر را بررسی کردم؛ تونل معدن یک میان‌بر پنهان دارد.", "I checked the route. The mine tunnel hides a shortcut.")],
		[t("آریانا | مهندس", "ARIANA | ENGINEER"), t("ماشین آماده است. این جاده را با سبک خودت فتح کن.", "Your car is ready. Make this road yours.")]
	]

func spawn_ai():
	var count := 5 if GameManager.selected_mode == "sprint" else 8
	if GameManager.selected_mode == "crew":
		count = 6
	elif GameManager.selected_mode == "pursuit":
		count = 2
	elif GameManager.selected_mode == "traffic":
		count = 8
	for i in count:
		var rival := CharacterBody3D.new()
		var profile: Dictionary = driver_roster[mini(i, driver_roster.size() - 1)]
		var is_police := GameManager.selected_mode == "pursuit"
		var is_crew := GameManager.selected_mode == "crew" and i < 2
		rival.name = "Pursuer" + str(i) if is_police else str(profile.name_en).replace(" ", "") + str(i)
		rival.set_meta("profile", profile)
		rival.set_meta("police", is_police)
		rival.set_meta("crew", is_crew)
		rival.set_meta("traffic", GameManager.selected_mode == "traffic")
		rival.position = Vector3(-4.0 + (i % 2) * 8.0, 1.0, (34.0 if is_police else 18.0) + i * 9.0)
		add_child(rival)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(1.8, 1, 3.8)
		collision.shape = shape
		rival.add_child(collision)
		var visual := MeshInstance3D.new()
		visual.mesh = BoxMesh.new()
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.12, 0.72, 0.38) if is_crew else (Color(0.08, 0.16, 0.3) if is_police else profile.color)
		visual.material_override = material
		rival.add_child(visual)
		var tag := Label3D.new()
		if is_crew:
			tag.text = t("هم‌تیمی", "CREW")
		elif is_police:
			tag.text = t("واحد بزرگراه", "HIGHWAY UNIT")
		else:
			tag.text = profile.name_fa if lang == "fa" else profile.name_en
		tag.font_size = 24
		tag.pixel_size = 0.01
		tag.position = Vector3(0, 1.5, 0)
		rival.add_child(tag)
		ai_cars.append(rival)

func update_ai(delta: float):
	for rival in ai_cars:
		if bool(rival.get_meta("police", false)):
			update_pursuer(rival, delta)
		else:
			var profile: Dictionary = rival.get_meta("profile")
			var crew_speed := 22.0 if bool(rival.get_meta("crew", false)) else float(profile.speed)
			var traffic_speed := 9.0 if bool(rival.get_meta("traffic", false)) else crew_speed
			rival.position.z -= traffic_speed * delta
			var style: String = profile.style
			var weave := 1.4 if style == "precise" else (5.5 if style == "drifter" else 3.2)
			var frequency := 0.0008 if style == "drifter" else 0.0004
			var target_x := sin(Time.get_ticks_msec() * frequency + rival.position.z * 0.02) * weave
			if style == "blocker" and car != null:
				target_x = lerpf(target_x, car.position.x * 0.65, 0.4)
			rival.position.x = lerpf(rival.position.x, target_x, delta * 0.35)
			if rival.position.z < -510:
				rival.position.z = 60
				rival.position.x = randf_range(-5.0, 5.0)

func update_pursuer(pursuer: CharacterBody3D, delta: float):
	if car == null:
		return
	var to_player := car.global_position - pursuer.global_position
	var target_speed := 25.0 if pursuit_heat < 6.0 else 28.0
	pursuer.position.x = move_toward(pursuer.position.x, car.position.x, delta * (2.5 + pursuit_heat * 0.15))
	pursuer.position.z = move_toward(pursuer.position.z, car.position.z + 3.0, target_speed * delta)
	pursuer.position.x = clamp(pursuer.position.x, -15.0, 15.0)
	if to_player.length() < 8.5:
		pursuit_heat = minf(pursuit_heat + delta * 1.5, 10.0)

func _physics_process(delta):
	if car == null:
		return
	if not race_started or race_finished:
		car.velocity = Vector3.ZERO
		return
	if race_started and not race_finished:
		elapsed += delta
		update_ai(delta)
		update_race(delta)
		update_shortcuts()
		if GameManager.selected_mode == "pursuit":
			pursuit_heat = maxf(pursuit_heat - delta * 0.18, 0.0)
			status.text = t("خطر تعقیب: ", "PURSUIT HEAT: ") + str(int(pursuit_heat * 10)) + "%"
			if pursuit_heat >= 10.0:
				player_caught = true
				finish_race()
	var throttle := Input.get_action_strength("accelerate") - Input.get_action_strength("reverse")
	var braking := Input.get_action_strength("brake")
	var steer := read_steering_value()
	var boost := 1.0 + 0.45 * Input.get_action_strength("nitro")
	var drift_strength := Input.get_action_strength("drift")
	car.rotate_y(-steer * (1.15 + drift_strength * 0.65) * delta)
	var forward := -car.global_transform.basis.z
	var target := forward * throttle * 24.0 * boost
	car.velocity.x = move_toward(car.velocity.x, target.x, 20.0 * delta)
	car.velocity.z = move_toward(car.velocity.z, target.z, 20.0 * delta)
	if braking > 0:
		car.velocity.x = move_toward(car.velocity.x, 0, 32.0 * delta)
		car.velocity.z = move_toward(car.velocity.z, 0, 32.0 * delta)
	car.velocity.y -= 22.0 * delta
	car.move_and_slide()
	car.position.x = clamp(car.position.x, -18.0, 18.0)
	speed.text = t("سرعت: ", "SPEED: ") + str(int(Vector2(car.velocity.x, car.velocity.z).length() * 3.6)) + " km/h"
	update_drift(delta)

func read_steering_value() -> float:
	var steer := Input.get_action_strength("right") - Input.get_action_strength("left")
	if GameManager.control_mode == "wheel" and steering_wheel:
		return steering_value if absf(steering_value) > 0.01 else steer
	if GameManager.control_mode == "tilt":
		var gravity := Input.get_gravity()
		if gravity.length() > 6.0:
			var tilt_value := clampf((gravity.x - GameManager.gyro_center_x) * GameManager.gyro_sensitivity / 4.5, -1.0, 1.0)
			if absf(tilt_value) > 0.06:
				steer = tilt_value
	return steer

func update_shortcuts():
	var route_name := ""
	if car.position.z <= -125 and car.position.z >= -200 and car.position.x < -8.0:
		route_name = "mine"
	elif car.position.z <= -305 and car.position.z >= -380 and car.position.x > 8.0:
		route_name = "bridge"
	if route_name.is_empty() or used_shortcuts.has(route_name):
		return
	used_shortcuts.append(route_name)
	checkpoint_score += 250
	status.text = t("میان‌بر کشف شد! +۲۵۰", "HIDDEN ROUTE FOUND! +250")
	car.velocity *= 1.08

func update_drift(delta: float):
	if GameManager.selected_mode != "drift" or not race_started:
		return
	if Input.is_action_pressed("drift"):
		var velocity := Vector2(car.velocity.x, car.velocity.z).length()
		if velocity > 8:
			drift_score += velocity * delta * 12.0

func update_race(_delta: float):
	if next_checkpoint < checkpoint_z.size():
		if car.position.z <= checkpoint_z[next_checkpoint]:
			next_checkpoint += 1
			var checkpoint_reward := 100
			if GameManager.selected_mode == "checkpoint":
				checkpoint_score += checkpoint_reward
				status.text = t("امتیاز: ", "SCORE: ") + str(checkpoint_score) + "  |  " + t("چک‌پوینت ", "CHECKPOINT ") + str(next_checkpoint + 1)
			elif GameManager.selected_mode == "crew":
				crew_score += 1
				for rival in ai_cars:
					if bool(rival.get_meta("crew", false)) and rival.position.z <= checkpoint_z[next_checkpoint - 1]:
						crew_score += 1
				status.text = t("امتیاز گروهی: ", "CREW SCORE: ") + str(crew_score)
			else:
				status.text = t("چک‌پوینت ", "CHECKPOINT ") + str(next_checkpoint) + "/" + str(checkpoint_z.size())
			if next_checkpoint == checkpoint_z.size():
				finish_race()

func finish_race():
	if race_finished:
		return
	race_finished = true
	race_started = false
	var reward := 0
	var title := ""
	if GameManager.selected_mode == "pursuit":
		title = t("نتیجه تعقیب", "PURSUIT RESULT")
		if player_caught:
			title = t("گرفته شدی", "BUSTED")
			reward = 0
		else:
			title = t("از تعقیب فرار کردی", "ESCAPED")
			reward = 600
	elif GameManager.selected_mode == "drift":
		title = t("امتیاز دریفت", "DRIFT SCORE")
		reward = int(max(drift_score * 0.05, 100))
	elif GameManager.selected_mode == "checkpoint":
		title = t("امتیاز مسیر", "ROUTE SCORE")
		reward = int(max(checkpoint_score * 0.35, 100))
	elif GameManager.selected_mode == "crew":
		title = t("امتیاز گروه", "CREW SCORE")
		reward = int(max(crew_score * 45, 100))
	else:
		title = t("زمان مسیر", "ROUTE TIME")
		reward = int(max(800 - elapsed * 8, 150))
		best_lap = elapsed
		var key := GameManager.selected_mode
		var previous := float(GameManager.best_times.get(key, 0.0))
		if previous <= 0 or elapsed < previous:
			GameManager.best_times[key] = elapsed
	GameManager.credits += reward
	GameManager.save_profile()
	show_finish(title, reward)

func show_finish(title: String, reward: int):
	finish_overlay = Control.new()
	finish_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	finish_overlay.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	finish_overlay.add_child(center)
	var panel := VBoxContainer.new()
	panel.custom_minimum_size = Vector2(520, 0)
	center.add_child(panel)
	var heading := Label.new()
	heading.text = t("مسیر کامل شد", "FINISH")
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 44)
	panel.add_child(heading)
	var result := Label.new()
	if GameManager.selected_mode == "drift":
		result.text = title + ": " + str(int(drift_score))
	elif GameManager.selected_mode == "checkpoint":
		result.text = title + ": " + str(checkpoint_score)
	elif GameManager.selected_mode == "crew":
		result.text = title + ": " + str(crew_score)
	else:
		result.text = title + ("" if player_caught else ": " + format_time(elapsed))
	result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result.add_theme_font_size_override("font_size", 24)
	panel.add_child(result)
	var credits := Label.new()
	credits.text = t("پاداش", "REWARD") + ": +" + str(reward)
	credits.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(credits)
	var again := Button.new()
	again.text = t("دوباره", "RACE AGAIN")
	again.pressed.connect(func(): get_tree().reload_current_scene())
	panel.add_child(again)
	var menu := Button.new()
	menu.text = t("منوی اصلی", "MAIN MENU")
	menu.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/menu.tscn"))
	panel.add_child(menu)
	add_child(finish_overlay)

func format_time(value: float) -> String:
	var minutes := int(value) / 60
	var seconds := int(value) % 60
	var millis := int((value - int(value)) * 1000)
	return "%02d:%02d.%03d" % [minutes, seconds, millis]
