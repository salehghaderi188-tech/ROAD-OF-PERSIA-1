extends Node3D

const PLAYER_CAR = preload("res://scripts/player_car.gd")
const ENV_NAMES := ["ALBORZ MOUNTAIN PASS", "TEHRAN RING ROAD", "DASH-E KAVIR DESERT"]
const ROAD_LENGTH := 520.0

var player: PlayerCar
var speed_label: Label
var nitro_label: Label
var environment_root: Node3D
var day_light: DirectionalLight3D
var time_of_day := 0.28
var selected_environment := 0
var camera_nodes: Array[Camera3D] = []
var camera_index := 0
var environment_label: Label

func _ready() -> void:
	_setup_input()
	_build_environment(selected_environment)
	_spawn_player()
	_build_hud()

func _process(delta: float) -> void:
	time_of_day = fposmod(time_of_day + delta * 0.0015, 1.0)
	if is_instance_valid(day_light):
		var sun_angle := time_of_day * TAU
		day_light.rotation.x = sun_angle
		day_light.light_energy = clampf(0.22 + maxf(0.0, sin(sun_angle)) * 1.15, 0.12, 1.35)
	if is_instance_valid(player):
		speed_label.text = "%03d KM/H" % int(absf(player.speed_value) * 3.6)
		nitro_label.text = "NITRO  %d%%" % int(player.nitro_amount)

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
	InputMap.action_add_event(action_name, event)

func _build_environment(index: int) -> void:
	if is_instance_valid(environment_root):
		environment_root.queue_free()
	environment_root = Node3D.new()
	environment_root.name = "Environment_" + str(index)
	add_child(environment_root)
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = [Color(0.055,0.12,0.22), Color(0.08,0.16,0.28), Color(0.12,0.19,0.31)][index]
	sky_mat.sky_horizon_color = [Color(0.72,0.42,0.25), Color(0.62,0.68,0.73), Color(0.88,0.58,0.31)][index]
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.58, 0.62, 0.68)
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = env
	environment_root.add_child(world)
	day_light = DirectionalLight3D.new()
	day_light.rotation_degrees = Vector3(-32, -25, 0)
	day_light.light_color = Color(1.0, 0.84, 0.7)
	day_light.shadow_enabled = true
	day_light.directional_shadow_max_distance = 110.0
	environment_root.add_child(day_light)
	_build_road()
	match index:
		0: _build_alborz()
		1: _build_tehran()
		2: _build_desert()

func _build_road() -> void:
	_add_box("Asphalt", Vector3(0,-0.2,-ROAD_LENGTH * 0.5), Vector3(19,0.4,ROAD_LENGTH), Color(0.065,0.073,0.08), true)
	_add_box("LeftShoulder", Vector3(-10,-0.12,-ROAD_LENGTH * 0.5), Vector3(2,0.35,ROAD_LENGTH), Color(0.28,0.25,0.2), true)
	_add_box("RightShoulder", Vector3(10,-0.12,-ROAD_LENGTH * 0.5), Vector3(2,0.35,ROAD_LENGTH), Color(0.28,0.25,0.2), true)
	for z in range(-500, 20, 14):
		_add_box("LaneDash", Vector3(0,0.012,float(z)), Vector3(0.16,0.025,6.0), Color(0.86,0.82,0.68), false)
	for side in [-1.0,1.0]:
		_add_box("RoadBarrier", Vector3(side*9.65,0.5,-ROAD_LENGTH*0.5), Vector3(0.22,0.9,ROAD_LENGTH), Color(0.38,0.41,0.42), true)
		_add_box("EdgeLine", Vector3(side*8.75,0.025,-ROAD_LENGTH*0.5), Vector3(0.16,0.035,ROAD_LENGTH), Color(0.92,0.88,0.72), false)
		for z in range(-490, 0, 28):
			_add_box("Reflector", Vector3(side*9.48,0.82,float(z)), Vector3(0.035,0.12,0.18), Color(0.9,0.72,0.35), false)
	for z in range(-470, -20, 90):
		_add_sign(Vector3(11.0,0.0,float(z)))

func _build_alborz() -> void:
	for side in [-1.0,1.0]:
		for i in range(22):
			var z := -float(i)*24.0-10.0
			var height := 22.0 + float((i*13)%31)
			var width := 20.0 + float((i*7)%18)
			_add_mountain(Vector3(side*(23.0+float(i%3)*8.0),0,z), Vector3(width,height,width*0.72), Color(0.19+float(i%3)*0.025,0.23,0.25))
		for i in range(18):
			var z2 := -float(i)*29.0-15.0
			_add_pine(Vector3(side*(13.0+float(i%4)*2.3),0,z2), 4.5+float(i%3)*1.3)
	_build_lamp_rows(0.9, 34.0)

func _build_tehran() -> void:
	for side in [-1.0,1.0]:
		for i in range(34):
			var z := -float(i)*15.0-8.0
			var floors := 3 + ((i*7)%12)
			var height := float(floors)*2.6
			var width := 7.0 + float((i*3)%7)
			var depth := 10.0 + float((i*5)%9)
			var tint := Color(0.38+float(i%4)*0.035,0.39+float(i%3)*0.035,0.4+float(i%2)*0.04)
			_add_building(Vector3(side*(17.0+width*0.5),height*0.5-0.1,z),Vector3(width,height,depth),tint,i)
	_build_lamp_rows(1.0, 27.0)
	for z in range(-470, 0, 55):
		_add_box("MedianBlock",Vector3(0,0.35,float(z)),Vector3(0.32,0.7,18),Color(0.45,0.44,0.4),true)

func _build_desert() -> void:
	for side in [-1.0,1.0]:
		for i in range(24):
			var z := -float(i)*23.0-9.0
			var dune_height := 5.0+float((i*11)%13)
			var dune_width := 22.0+float((i*5)%16)
			_add_mountain(Vector3(side*(24.0+float(i%3)*8.0),-1.0,z),Vector3(dune_width,dune_height,dune_width*0.9),Color(0.55+float(i%3)*0.035,0.38,0.22))
		for i in range(18):
			var z2 := -float(i)*31.0-20.0
			_add_desert_shrub(Vector3(side*(12.0+float(i%5)*2.0),0,z2))
	_build_lamp_rows(0.55, 52.0)
	for z in range(-470,0,90):
		_add_sign(Vector3(11.0,0,float(z)))

func _add_box(label: String, pos: Vector3, dimensions: Vector3, tint: Color, collision: bool) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.88
	mesh_instance.material_override = material
	mesh_instance.position = pos
	environment_root.add_child(mesh_instance)
	if collision:
		var body := StaticBody3D.new()
		body.position = pos
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = dimensions
		shape.shape = box
		body.add_child(shape)
		environment_root.add_child(body)

func _add_mountain(pos: Vector3, dimensions: Vector3, tint: Color) -> void:
	var mountain := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 8
	mesh.rings = 4
	mountain.mesh = mesh
	mountain.position = pos + Vector3(0,dimensions.y*0.32,0)
	mountain.scale = dimensions*0.5
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 1.0
	mountain.material_override = material
	environment_root.add_child(mountain)

func _add_pine(pos: Vector3, height: float) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.12
	trunk_mesh.bottom_radius = 0.24
	trunk_mesh.height = height*0.48
	trunk.mesh = trunk_mesh
	trunk.position = pos+Vector3(0,height*0.24,0)
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.25,0.18,0.12)
	trunk.material_override = bark
	environment_root.add_child(trunk)
	for level in range(3):
		var crown := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = height*(0.23-float(level)*0.035)
		cone.height = height*0.42
		crown.mesh = cone
		crown.position = pos+Vector3(0,height*(0.42+float(level)*0.19),0)
		var leaves := StandardMaterial3D.new()
		leaves.albedo_color = Color(0.075,0.19+float(level)*0.025,0.12)
		crown.material_override = leaves
		environment_root.add_child(crown)

func _add_building(pos: Vector3, dimensions: Vector3, tint: Color, seed_value: int) -> void:
	_add_box("CityBuilding",pos,dimensions,tint,false)
	var window_material := StandardMaterial3D.new()
	window_material.albedo_color = Color(0.12,0.22,0.28)
	window_material.metallic = 0.25
	window_material.roughness = 0.3
	for floor_index in range(int(dimensions.y/3.0)):
		for column in range(2):
			var window := MeshInstance3D.new()
			var window_mesh := BoxMesh.new()
			window_mesh.size = Vector3(0.85,0.9,0.07)
			window.mesh = window_mesh
			window.material_override = window_material
			var x := pos.x + (-1.0 if column==0 else 1.0)*dimensions.x*0.24
			var y := 1.0+float(floor_index)*2.6
			window.position = Vector3(x,y,pos.z-dimensions.z*0.5-0.045)
			environment_root.add_child(window)

func _add_desert_shrub(pos: Vector3) -> void:
	var shrub := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.65
	mesh.height = 0.8
	shrub.mesh = mesh
	shrub.position = pos+Vector3(0,0.35,0)
	shrub.scale = Vector3(1.4,0.6,1.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.25,0.25,0.12)
	shrub.material_override = mat
	environment_root.add_child(shrub)

func _add_sign(pos: Vector3) -> void:
	_add_box("RoadSignPost",pos+Vector3(0,2.0,0),Vector3(0.14,4.0,0.14),Color(0.55,0.56,0.54),false)
	_add_box("RoadSignBoard",pos+Vector3(0,3.5,0),Vector3(2.8,1.35,0.18),Color(0.055,0.25,0.16),false)
	var sign_text := Label3D.new()
	sign_text.name = "BilingualRoadSign"
	sign_text.text = "تهران | کرج\nTEHRAN | KARAJ"
	sign_text.font_size = 30
	sign_text.pixel_size = 0.012
	sign_text.position = pos + Vector3(0,3.5,0.105)
	sign_text.modulate = Color(0.96,0.97,0.88)
	sign_text.outline_size = 6
	environment_root.add_child(sign_text)
	_add_box("SpeedLimitPost",pos+Vector3(3.2,1.45,0),Vector3(0.1,2.8,0.1),Color(0.55,0.56,0.54),false)
	var speed_sign := MeshInstance3D.new()
	var speed_mesh := CylinderMesh.new()
	speed_mesh.top_radius = 0.72
	speed_mesh.bottom_radius = 0.72
	speed_mesh.height = 0.12
	speed_mesh.radial_segments = 32
	speed_sign.mesh = speed_mesh
	speed_sign.rotation_degrees = Vector3(90,0,0)
	speed_sign.position = pos + Vector3(3.2,2.75,0)
	var speed_mat := StandardMaterial3D.new()
	speed_mat.albedo_color = Color(0.9,0.9,0.86)
	speed_mat.roughness = 0.6
	speed_sign.material_override = speed_mat
	environment_root.add_child(speed_sign)
	var speed_text := Label3D.new()
	speed_text.text = "60"
	speed_text.font_size = 48
	speed_text.pixel_size = 0.012
	speed_text.position = pos + Vector3(3.2,2.75,0.08)
	speed_text.modulate = Color(0.8,0.05,0.04)
	environment_root.add_child(speed_text)

func _build_lamp_rows(energy: float, spacing: float) -> void:
	for side in [-1.0,1.0]:
		for i in range(14):
			var z := -float(i)*spacing-8.0
			_add_box("LampPole",Vector3(side*11.0,3.2,z),Vector3(0.12,6.4,0.12),Color(0.18,0.2,0.21),false)
			_add_box("LampArm",Vector3(side*10.55,6.25,z),Vector3(1.0,0.12,0.12),Color(0.18,0.2,0.21),false)
			var lamp := OmniLight3D.new()
			lamp.position = Vector3(side*10.1,6.1,z)
			lamp.light_color = Color(1.0,0.76,0.53)
			lamp.light_energy = energy
			lamp.omni_range = 10.0
			lamp.shadow_enabled = false
			environment_root.add_child(lamp)

func _spawn_player() -> void:
	player = PLAYER_CAR.new()
	player.name = "R01_CHEETAH"
	player.position = Vector3(0,1.2,-4)
	add_child(player)
	_add_camera("CHASE",Vector3(0,3.7,9.0),Vector3(-15,0,0),72.0)
	_add_camera("HOOD",Vector3(0,1.55,-1.1),Vector3(-4,0,0),78.0)
	_add_camera("COCKPIT",Vector3(0,1.45,0.25),Vector3(-2,0,0),82.0)

func _add_camera(label: String, position_value: Vector3, rotation_value: Vector3, fov_value: float) -> void:
	var camera := Camera3D.new()
	camera.name = label
	camera.position = position_value
	camera.rotation_degrees = rotation_value
	camera.fov = fov_value
	camera.current = camera_nodes.is_empty()
	player.add_child(camera)
	camera_nodes.append(camera)

func _cycle_camera() -> void:
	if camera_nodes.is_empty():
		return
	camera_index = (camera_index+1)%camera_nodes.size()
	for i in range(camera_nodes.size()):
		camera_nodes[i].current = i==camera_index

func _select_environment(index: int) -> void:
	selected_environment = clampi(index,0,ENV_NAMES.size()-1)
	_build_environment(selected_environment)
	environment_label.text = ENV_NAMES[selected_environment]

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var info := PanelContainer.new()
	info.position = Vector2(18,16)
	info.custom_minimum_size = Vector2(220,82)
	layer.add_child(info)
	var stack := VBoxContainer.new()
	info.add_child(stack)
	speed_label = Label.new()
	speed_label.text = "000 KM/H"
	speed_label.add_theme_font_size_override("font_size",27)
	stack.add_child(speed_label)
	nitro_label = Label.new()
	nitro_label.text = "NITRO 100%"
	stack.add_child(nitro_label)
	environment_label = Label.new()
	environment_label.text = ENV_NAMES[selected_environment]
	environment_label.position = Vector2(18,108)
	environment_label.add_theme_font_size_override("font_size",15)
	layer.add_child(environment_label)
	_add_touch_button(layer,"◀",Vector2(26,-108),"steer_left")
	_add_touch_button(layer,"▶",Vector2(118,-108),"steer_right")
	_add_touch_button(layer,"BRAKE",Vector2(-214,-108),"brake")
	_add_touch_button(layer,"GAS",Vector2(-118,-108),"accelerate")
	_add_touch_button(layer,"NITRO",Vector2(-118,-194),"nitro")
	_add_ui_button(layer,"CAM",Vector2(-94,20),Vector2(74,46),_cycle_camera)
	_add_ui_button(layer,"ALBORZ",Vector2(18,158),Vector2(104,42),func(): _select_environment(0))
	_add_ui_button(layer,"TEHRAN",Vector2(130,158),Vector2(104,42),func(): _select_environment(1))
	_add_ui_button(layer,"DESERT",Vector2(242,158),Vector2(104,42),func(): _select_environment(2))

func _add_touch_button(layer: CanvasLayer, caption: String, offset: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(82,72)
	button.anchor_left = 0.0 if offset.x>=0 else 1.0
	button.anchor_right = button.anchor_left
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = offset
	button.modulate = Color(1,1,1,0.84)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	layer.add_child(button)

func _add_ui_button(layer: CanvasLayer, caption: String, offset: Vector2, dimensions: Vector2, action: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = dimensions
	button.anchor_left = 1.0 if offset.x<0 else 0.0
	button.anchor_right = button.anchor_left
	button.anchor_top = 0.0
	button.anchor_bottom = 0.0
	button.position = offset
	button.pressed.connect(action)
	layer.add_child(button)
