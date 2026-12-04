extends Node3D

const CAR = preload("res://scripts/player_car.gd")
const MENU = preload("res://scripts/game_menu.gd")
const AUDIO = preload("res://scripts/audio_manager.gd")

var player: PlayerCar
var menu: RoadOfPersiaMenu
var audio: Node
var sun: DirectionalLight3D
var world_env: WorldEnvironment
var rig: Node3D
var cam: Camera3D
var speed_label: Label
var nitro_label: Label
var day_cycle_enabled := true
var clock := 0.28

func _ready() -> void:
	_setup_input()
	_build_environment()
	_build_world()
	_spawn_car()
	_build_hud()
	audio = AUDIO.new()
	add_child(audio)
	menu = MENU.new()
	add_child(menu)
	menu.setup(self, player, rig, cam, sun, world_env.environment, audio)

func _process(delta: float) -> void:
	if day_cycle_enabled:
		clock = fposmod(clock + delta * 0.0011, 1.0)
	var angle := clock * TAU
	sun.rotation.x = angle
	sun.light_energy = clampf(0.18 + maxf(0.0, sin(angle)) * 1.35, 0.12, 1.5)
	if player:
		speed_label.text = "%03d KM/H" % int(absf(player.speed_value) * 3.6)
		nitro_label.text = "NITRO  %d%%" % int(player.nitro_amount)
		audio.set_engine_speed(absf(player.speed_value) / player.max_speed)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_open_menu()

func _setup_input() -> void:
	var binds := {
		"accelerate": [KEY_W, KEY_UP],
		"brake": [KEY_S, KEY_DOWN],
		"steer_left": [KEY_A, KEY_LEFT],
		"steer_right": [KEY_D, KEY_RIGHT],
		"nitro": [KEY_SPACE],
		"handbrake": [KEY_SHIFT]
	}
	for action in binds:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for keycode in binds[action]:
			var event := InputEventKey.new()
			event.physical_keycode = keycode
			InputMap.action_add_event(action, event)

func _build_environment() -> void:
	world_env = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.045, 0.095, 0.17)
	sky_material.sky_horizon_color = Color(0.86, 0.52, 0.34)
	sky_material.ground_bottom_color = Color(0.075, 0.085, 0.095)
	sky_material.ground_horizon_color = Color(0.32, 0.27, 0.23)
	sky.sky_material = sky_material
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.76, 0.84)
	env.ambient_light_energy = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.12
	env.fog_enabled = true
	env.fog_density = 0.00085
	env.fog_light_color = Color(0.64, 0.55, 0.46)
	env.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	world_env.environment = env
	add_child(world_env)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-34, -24, 0)
	sun.light_color = Color(1.0, 0.86, 0.72)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 120.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	add_child(sun)

func _build_world() -> void:
	# Asphalt road, shoulders, raised sidewalks and curbs.
	_static_box("Road_Asphalt", Vector3(0, -0.22, -235), Vector3(19.0, 0.42, 520.0), Color(0.075, 0.082, 0.088), 0.94)
	_static_box("Sidewalk_Left", Vector3(-11.0, -0.04, -235), Vector3(3.0, 0.32, 520.0), Color(0.34, 0.35, 0.34), 0.88)
	_static_box("Sidewalk_Right", Vector3(11.0, -0.04, -235), Vector3(3.0, 0.32, 520.0), Color(0.34, 0.35, 0.34), 0.88)
	_static_box("Curb_Left", Vector3(-9.48, 0.12, -235), Vector3(0.18, 0.32, 520.0), Color(0.56, 0.55, 0.51), 0.78)
	_static_box("Curb_Right", Vector3(9.48, 0.12, -235), Vector3(0.18, 0.32, 520.0), Color(0.56, 0.55, 0.51), 0.78)
	for z in range(-490, 25, 10):
		_visual_box("Lane_Dash", Vector3(0, 0.012, z), Vector3(0.16, 0.025, 4.5), Color(0.92, 0.87, 0.73), 0.72)
	for side in [-1.0, 1.0]:
		_visual_box("Road_Edge_Line", Vector3(side * 8.75, 0.015, -235), Vector3(0.13, 0.025, 520), Color(0.86, 0.84, 0.76), 0.75)

	# Distant Alborz-like mountain silhouettes.
	for i in range(34):
		var side := -1.0 if i % 2 == 0 else 1.0
		var height := 24.0 + float((i * 17) % 38)
		var mountain := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 1.0
		cone.height = height
		cone.radial_segments = 6
		mountain.mesh = cone
		mountain.position = Vector3(side * (45.0 + float(i % 5) * 9.0), height * 0.43 - 1.0, -float(i) * 19.0 - 25.0)
		mountain.scale = Vector3(height * 0.78, 1.0, height * 0.88)
		var mountain_mat := StandardMaterial3D.new()
		mountain_mat.albedo_color = Color(0.20, 0.24, 0.27) if i % 3 else Color(0.29, 0.29, 0.27)
		mountain_mat.roughness = 1.0
		mountain.material_override = mountain_mat
		add_child(mountain)

	# City blocks with layered facades, windows, balconies and roof silhouettes.
	for side in [-1.0, 1.0]:
		for i in range(17):
			var width := 8.0 + float((i * 7) % 9)
			var depth := 13.0 + float((i * 5) % 10)
			var height := 11.0 + float((i * 13) % 24)
			var center_x := side * (17.5 + width * 0.5 + float(i % 2) * 2.0)
			var center_z := -float(i) * 29.0 - 18.0
			_build_city_building(center_x, center_z, width, depth, height, i, side)

	# Street lamps, traffic poles and reflective heads.
	for z in range(-470, 5, 38):
		for side in [-1.0, 1.0]:
			_build_street_light(side, float(z))
	# Sparse roadside trees and shrubs to break the block silhouette.
	for z in range(-440, 0, 54):
		for side in [-1.0, 1.0]:
			_build_roadside_tree(side * 13.5, float(z))

func _build_city_building(x: float, z: float, width: float, depth: float, height: float, index: int, side: float) -> void:
	var body := MeshInstance3D.new()
	body.name = "City_Block_%02d" % index
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(width, height, depth)
	body.mesh = body_mesh
	body.position = Vector3(x, height * 0.5 - 0.1, z)
	var wall := StandardMaterial3D.new()
	var palettes := [
		Color(0.43, 0.39, 0.34), Color(0.31, 0.35, 0.38),
		Color(0.53, 0.48, 0.40), Color(0.34, 0.33, 0.31)
	]
	wall.albedo_color = palettes[index % palettes.size()]
	wall.roughness = 0.88
	body.material_override = wall
	add_child(body)

	# Windows face the road; each facade has a simple recessed frame.
	var floor_count := maxi(2, int(height / 3.1))
	var window_count := maxi(2, int(width / 2.6))
	var facade_x := side * (absf(x) - width * 0.5 - 0.07)
	for floor_index in range(floor_count):
		for window_index in range(window_count):
			var window := MeshInstance3D.new()
			var window_mesh := BoxMesh.new()
			window_mesh.size = Vector3(0.055, 1.05, 1.35)
			window.mesh = window_mesh
			var window_z := z - depth * 0.38 + float(window_index) * (depth * 0.76 / maxf(1.0, float(window_count - 1)))
			window.position = Vector3(facade_x, 1.55 + float(floor_index) * 3.0, window_z)
			var glass := StandardMaterial3D.new()
			glass.albedo_color = Color(0.045, 0.09, 0.13) if (window_index + floor_index + index) % 4 else Color(0.44, 0.31, 0.18)
			glass.metallic = 0.32
			glass.roughness = 0.2
			if (window_index + floor_index + index) % 4 == 0:
				glass.emission_enabled = true
				glass.emission = Color(0.32, 0.18, 0.07)
				glass.emission_energy_multiplier = 0.35
			window.material_override = glass
			add_child(window)
	# Roof lip and ground-level storefront strip.
	_visual_box("Roof_Ledge", Vector3(x, height - 0.1, z), Vector3(width + 0.35, 0.25, depth + 0.35), Color(0.22, 0.23, 0.23), 0.8)
	_visual_box("Storefront", Vector3(facade_x, 1.0, z), Vector3(0.08, 1.65, depth * 0.72), Color(0.11, 0.16, 0.18), 0.38)

func _build_street_light(side: float, z: float) -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.045
	pole_mesh.bottom_radius = 0.09
	pole_mesh.height = 7.2
	pole.mesh = pole_mesh
	pole.position = Vector3(side * 10.7, 3.6, z)
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.18, 0.20, 0.22)
	metal.metallic = 0.72
	metal.roughness = 0.35
	pole.material_override = metal
	add_child(pole)
	var arm := MeshInstance3D.new()
	var arm_mesh := BoxMesh.new()
	arm_mesh.size = Vector3(0.95, 0.08, 0.1)
	arm.mesh = arm_mesh
	arm.position = Vector3(side * 10.28, 7.12, z)
	arm.material_override = metal
	add_child(arm)
	var lamp := MeshInstance3D.new()
	var lamp_mesh := BoxMesh.new()
	lamp_mesh.size = Vector3(0.48, 0.13, 0.32)
	lamp.mesh = lamp_mesh
	lamp.position = Vector3(side * 9.9, 7.05, z)
	var lamp_material := StandardMaterial3D.new()
	lamp_material.albedo_color = Color(1.0, 0.78, 0.47)
	lamp_material.emission_enabled = true
	lamp_material.emission = Color(0.8, 0.48, 0.18)
	lamp_material.emission_energy_multiplier = 1.2
	lamp.material_override = lamp_material
	add_child(lamp)

func _build_roadside_tree(x: float, z: float) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.12
	trunk_mesh.bottom_radius = 0.18
	trunk_mesh.height = 2.2
	trunk.mesh = trunk_mesh
	trunk.position = Vector3(x, 1.0, z)
	var trunk_mat := StandardMaterial3D.new()
	trunk_mat.albedo_color = Color(0.22, 0.15, 0.1)
	trunk.material_override = trunk_mat
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.15
	crown_mesh.height = 2.2
	crown.mesh = crown_mesh
	crown.position = Vector3(x, 2.65, z)
	var crown_mat := StandardMaterial3D.new()
	crown_mat.albedo_color = Color(0.13, 0.22, 0.15)
	crown_mat.roughness = 0.94
	crown.material_override = crown_mat
	add_child(crown)

func _static_box(label: String, pos: Vector3, size: Vector3, color: Color, roughness: float = 0.82) -> void:
	var body := StaticBody3D.new()
	body.name = label
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	if label == "Road_Asphalt":
		var road_shader := Shader.new()
		road_shader.code = """
shader_type spatial;
uniform vec3 asphalt_color : source_color = vec3(0.075, 0.082, 0.088);
float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}
float noise2d(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}
void fragment() {
	vec2 road_uv = UV * vec2(72.0, 640.0);
	float coarse = noise2d(road_uv * 0.32);
	float grain = hash21(road_uv * 37.0);
	float variation = 0.86 + coarse * 0.12 + grain * 0.035;
	ALBEDO = asphalt_color * variation;
	ROUGHNESS = 0.96;
	METALLIC = 0.015;
}
"""
		var road_material := ShaderMaterial.new()
		road_material.shader = road_shader
		mesh.material_override = road_material
	else:
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = roughness
		mesh.material_override = material
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	body.position = pos
	add_child(body)

func _visual_box(label: String, pos: Vector3, size: Vector3, color: Color, roughness: float = 0.8) -> void:
	var node := MeshInstance3D.new()
	node.name = label
	var box := BoxMesh.new()
	box.size = size
	node.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	node.material_override = material
	node.position = pos
	add_child(node)

func _spawn_car() -> void:
	player = CAR.new()
	player.name = "PLAYER_VEHICLE"
	player.position = Vector3(0, 0.12, 0)
	add_child(player)
	rig = Node3D.new()
	rig.name = "CameraRig"
	rig.position = Vector3(0, 2.55, 4.7)
	player.add_child(rig)
	cam = Camera3D.new()
	cam.position = Vector3(0, 0.35, 0)
	cam.rotation_degrees = Vector3(-10, 0, 0)
	cam.current = true
	cam.fov = 58
	rig.add_child(cam)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(20, 18)
	panel.custom_minimum_size = Vector2(270, 104)
	layer.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	speed_label = Label.new()
	speed_label.text = "000 KM/H"
	speed_label.add_theme_font_size_override("font_size", 34)
	stack.add_child(speed_label)
	nitro_label = Label.new()
	nitro_label.text = "NITRO 100%"
	nitro_label.add_theme_font_size_override("font_size", 21)
	stack.add_child(nitro_label)
	var menu_button := Button.new()
	menu_button.text = "Ⅱ  MENU"
	menu_button.custom_minimum_size = Vector2(142, 62)
	menu_button.add_theme_font_size_override("font_size", 20)
	menu_button.anchor_left = 1.0
	menu_button.anchor_right = 1.0
	menu_button.position = Vector2(-160, 18)
	menu_button.pressed.connect(_open_menu)
	layer.add_child(menu_button)

	# On-screen driving controls are intentionally Android/iOS only.
	if OS.has_feature("mobile"):
		_build_mobile_controls(layer)

func _build_mobile_controls(layer: CanvasLayer) -> void:
	var left_cluster := HBoxContainer.new()
	left_cluster.anchor_left = 0.0
	left_cluster.anchor_right = 0.0
	left_cluster.anchor_top = 1.0
	left_cluster.anchor_bottom = 1.0
	left_cluster.position = Vector2(22, -132)
	left_cluster.add_theme_constant_override("separation", 12)
	layer.add_child(left_cluster)
	_control_button(left_cluster, "◀", "steer_left", Vector2(108, 98), 30)
	_control_button(left_cluster, "▶", "steer_right", Vector2(108, 98), 30)

	var right_cluster := GridContainer.new()
	right_cluster.columns = 2
	right_cluster.anchor_left = 1.0
	right_cluster.anchor_right = 1.0
	right_cluster.anchor_top = 1.0
	right_cluster.anchor_bottom = 1.0
	right_cluster.position = Vector2(-252, -220)
	right_cluster.add_theme_constant_override("h_separation", 10)
	right_cluster.add_theme_constant_override("v_separation", 10)
	layer.add_child(right_cluster)
	_control_button(right_cluster, "GAS", "accelerate", Vector2(116, 92), 22)
	_control_button(right_cluster, "BRAKE / REV", "brake", Vector2(116, 92), 18)
	_control_button(right_cluster, "NITRO", "nitro", Vector2(116, 92), 21)
	_control_button(right_cluster, "DRIFT / HANDBRAKE", "handbrake", Vector2(116, 92), 15)

func _control_button(parent: Node, caption: String, action: String, button_size: Vector2, font_size: int) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = button_size
	button.add_theme_font_size_override("font_size", font_size)
	button.focus_mode = Control.FOCUS_NONE
	button.modulate = Color(1.0, 1.0, 1.0, 0.88)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	parent.add_child(button)

func _open_menu() -> void:
	if menu:
		menu.visible = true
		menu.call("_build_main_menu")
