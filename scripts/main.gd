extends Node3D

const PLAYER_CAR = preload("res://scripts/player_car.gd")
var player
var speed_label: Label
var nitro_label: Label
var day_light: DirectionalLight3D
var time_of_day := 0.28

func _ready() -> void:
	_setup_input()
	_build_environment()
	_build_world()
	_spawn_player()
	_build_hud()
	_build_navigation()

func _process(delta: float) -> void:
	time_of_day = fposmod(time_of_day + delta * 0.0012, 1.0)
	if day_light:
		var sun_angle := time_of_day * TAU
		day_light.rotation.x = sun_angle
		day_light.light_energy = clampf(0.12 + maxf(0.0, sin(sun_angle)) * 1.35, 0.12, 1.5)
	if player and speed_label:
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
	_add_key_action("handbrake", KEY_SHIFT)

func _add_key_action(action_name: String, keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	InputMap.action_add_event(action_name, event)

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.035, 0.085, 0.16)
	sky_material.sky_horizon_color = Color(0.72, 0.43, 0.27)
	sky_material.ground_bottom_color = Color(0.10, 0.095, 0.08)
	sky_material.ground_horizon_color = Color(0.32, 0.25, 0.19)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.58, 0.64, 0.74)
	environment.ambient_light_energy = 0.72
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.05
	environment.ssao_enabled = true
	environment.ssil_enabled = true
	world.environment = environment
	add_child(world)
	day_light = DirectionalLight3D.new()
	day_light.rotation_degrees = Vector3(-34, -25, 0)
	day_light.light_color = Color(1.0, 0.82, 0.68)
	day_light.shadow_enabled = true
	add_child(day_light)

func _build_world() -> void:
	_add_static_box("Asphalt_Road", Vector3(0, -0.22, -95), Vector3(19, 0.4, 310), Color(0.055, 0.062, 0.07))
	_add_static_box("Left_Roadside", Vector3(-11, -0.12, -95), Vector3(3, 0.25, 310), Color(0.30, 0.26, 0.20))
	_add_static_box("Right_Roadside", Vector3(11, -0.12, -95), Vector3(3, 0.25, 310), Color(0.30, 0.26, 0.20))
	for z in range(-240, 45, 11):
		_add_visual_box("Lane_Dash", Vector3(0, 0.012, z), Vector3(0.18, 0.025, 5.0), Color(0.88, 0.83, 0.70))
	for side in [-1.0, 1.0]:
		for i in range(16):
			var z := -float(i) * 19.0
			var base_x := side * (16.0 + float(i % 3) * 5.0)
			var building_h := 7.0 + float((i * 13) % 18)
			_add_visual_box("Tehran_Block", Vector3(base_x, building_h * 0.5 - 0.15, z), Vector3(8.0 + float(i % 2) * 4.0, building_h, 9.0), Color(0.30, 0.31, 0.30))
			_add_building_windows(base_x, building_h, z, side)
			if i % 2 == 0:
				_add_tree(Vector3(side * 13.0, 0, z - 6.0))
	for side in [-1.0, 1.0]:
		for i in range(18):
			var ridge_h := 15.0 + float((i * 11) % 28)
			_add_visual_box("Alborz_Ridge", Vector3(side * (38.0 + float(i % 4) * 8.0), ridge_h * 0.5 - 1.0, -float(i) * 17.0 - 8.0), Vector3(23, ridge_h, 27), Color(0.17, 0.20, 0.22))

func _add_building_windows(x: float, h: float, z: float, side: float) -> void:
	for floor_i in range(int(h / 3.0)):
		for col in range(2):
			var wx := x + (float(col) - 0.5) * 2.4
			_add_visual_box("Window", Vector3(wx, float(floor_i) * 3.0 + 1.3, z - side * 4.56), Vector3(1.0, 1.25, 0.035), Color(0.12, 0.22, 0.29))

func _add_tree(pos: Vector3) -> void:
	_add_visual_box("Tree_Trunk", pos + Vector3(0, 1.0, 0), Vector3(0.35, 2.0, 0.35), Color(0.22, 0.13, 0.08))
	var crown := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 1.25
	mesh.height = 2.5
	crown.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.22, 0.14)
	crown.material_override = mat
	crown.position = pos + Vector3(0, 2.7, 0)
	add_child(crown)

func _add_static_box(label: String, pos: Vector3, dimensions: Vector3, tint: Color) -> void:
	var body := StaticBody3D.new()
	body.name = label
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.92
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
	mat.roughness = 0.88
	mesh_instance.material_override = mat
	mesh_instance.position = pos
	add_child(mesh_instance)

func _spawn_player() -> void:
	player = PLAYER_CAR.new()
	player.name = "YUZ_SPORT"
	player.vehicle_model_path = "res:// یوز اسپرت .glb"
	player.position = Vector3(0, 0.25, 0)
	add_child(player)
	var rig := Node3D.new()
	rig.name = "ChaseCameraRig"
	rig.position = Vector3(0, 3.6, 8.2)
	player.add_child(rig)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 0.3, 0)
	camera.rotation_degrees = Vector3(-13, 0, 0)
	camera.current = true
	camera.fov = 72
	rig.add_child(camera)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "GameHUD"
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(22, 18)
	panel.custom_minimum_size = Vector2(250, 92)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	speed_label = Label.new()
	speed_label.text = "000 KM/H"
	speed_label.add_theme_font_size_override("font_size", 32)
	column.add_child(speed_label)
	nitro_label = Label.new()
	nitro_label.text = "NITRO  100%"
	nitro_label.add_theme_font_size_override("font_size", 18)
	column.add_child(nitro_label)
	if not OS.has_feature("web") and (OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()):
		_build_mobile_controls(layer)

func _build_mobile_controls(layer: CanvasLayer) -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	_touch_button(root, "◀", Vector2(24, -112), Vector2(100, 88), "steer_left", false)
	_touch_button(root, "▶", Vector2(136, -112), Vector2(100, 88), "steer_right", false)
	_touch_button(root, "گاز", Vector2(-118, -112), Vector2(104, 92), "accelerate", true)
	_touch_button(root, "ترمز / عقب", Vector2(-238, -112), Vector2(108, 92), "brake", true)
	_touch_button(root, "نیترو", Vector2(-118, -220), Vector2(104, 82), "nitro", true)
	_touch_button(root, "دریفت", Vector2(-238, -220), Vector2(108, 82), "handbrake", true)

func _touch_button(root: Control, caption: String, offset: Vector2, dimensions: Vector2, action: String, right_side: bool) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = dimensions
	button.add_theme_font_size_override("font_size", 20)
	button.anchor_left = 1.0 if right_side else 0.0
	button.anchor_right = button.anchor_left
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = offset
	button.modulate = Color(1, 1, 1, 0.88)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	root.add_child(button)

func _build_navigation() -> void:
	var layer := get_node("GameHUD") as CanvasLayer
	var garage := Button.new()
	garage.text = "GARAGE"
	garage.position = Vector2(22, 126)
	garage.custom_minimum_size = Vector2(150, 52)
	garage.add_theme_font_size_override("font_size", 19)
	garage.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/garage.tscn"))
	layer.add_child(garage)
