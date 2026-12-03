extends Node3D

const PLAYER_CAR = preload("res://scripts/player_car.gd")
const GAME_MENU = preload("res://scripts/game_menu.gd")

var player: PlayerCar
var speed_label: Label
var nitro_label: Label
var day_light: DirectionalLight3D
var world_environment: WorldEnvironment
var camera_rig: Node3D
var active_camera: Camera3D
var game_menu: CanvasLayer
var day_cycle_enabled := true
var time_of_day := 0.28

func _ready() -> void:
	_setup_input()
	_build_environment()
	_build_test_road()
	_spawn_player()
	_build_hud()
	game_menu = GAME_MENU.new()
	add_child(game_menu)
	game_menu.setup(self, player, camera_rig, active_camera, day_light, world_environment.environment)

func _process(delta: float) -> void:
	if day_cycle_enabled:
		time_of_day = fposmod(time_of_day + delta * 0.002, 1.0)
	if day_light:
		var sun_angle := time_of_day * TAU
		day_light.rotation.x = sun_angle
		day_light.light_energy = clampf(0.18 + maxf(0.0, sin(sun_angle)) * 1.25, 0.12, 1.4)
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

func _add_key_action(action_name: String, keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	InputMap.action_add_event(action_name, event)

func _build_environment() -> void:
	world_environment = WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.055, 0.12, 0.22)
	sky_material.sky_horizon_color = Color(0.72, 0.42, 0.25)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.55, 0.62, 0.72)
	environment.ambient_light_energy = 0.65
	world_environment.environment = environment
	add_child(world_environment)

	day_light = DirectionalLight3D.new()
	day_light.rotation_degrees = Vector3(-35, -25, 0)
	day_light.light_color = Color(1.0, 0.82, 0.65)
	day_light.shadow_enabled = true
	add_child(day_light)

func _build_test_road() -> void:
	_add_static_box("Road_Surface", Vector3(0, -0.18, -65), Vector3(18, 0.35, 220), Color(0.075, 0.085, 0.095))
	_add_static_box("Left_Shoulder", Vector3(-10, -0.1, -65), Vector3(2, 0.5, 220), Color(0.28, 0.25, 0.2))
	_add_static_box("Right_Shoulder", Vector3(10, -0.1, -65), Vector3(2, 0.5, 220), Color(0.28, 0.25, 0.2))
	for z in range(-165, 35, 12):
		_add_visual_box("Lane_Mark", Vector3(0, 0.015, z), Vector3(0.18, 0.025, 5.5), Color(0.85, 0.82, 0.68))
	for side in [-1.0, 1.0]:
		for i in range(12):
			var z_pos := -i * 18.0
			var height := 12.0 + float((i * 7) % 17)
			_add_visual_box("Alborz_Ridge", Vector3(side * (22.0 + float(i % 3) * 7.0), height * 0.5 - 1.0, z_pos), Vector3(18, height, 24), Color(0.16, 0.2, 0.22))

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
	player = PlayerCar.new()
	player.name = "R01_CHEETAH"
	player.position = Vector3(0, 1.2, 0)
	add_child(player)

	camera_rig = Node3D.new()
	camera_rig.name = "ChaseCameraRig"
	player.add_child(camera_rig)
	camera_rig.position = Vector3(0, 3.5, 8.5)
	active_camera = Camera3D.new()
	active_camera.position = Vector3(0, 0.4, 0)
	active_camera.rotation_degrees = Vector3(-12, 0, 0)
	active_camera.current = true
	active_camera.fov = 72
	camera_rig.add_child(active_camera)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(24, 20)
	panel.custom_minimum_size = Vector2(230, 84)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	speed_label = Label.new()
	speed_label.text = "000 KM/H"
	speed_label.add_theme_font_size_override("font_size", 28)
	column.add_child(speed_label)
	nitro_label = Label.new()
	nitro_label.text = "NITRO  100%"
	column.add_child(nitro_label)
	var menu_button := Button.new()
	menu_button.text = "MENU"
	menu_button.custom_minimum_size = Vector2(104, 54)
	menu_button.anchor_left = 1.0
	menu_button.anchor_right = 1.0
	menu_button.anchor_top = 0.0
	menu_button.anchor_bottom = 0.0
	menu_button.position = Vector2(-128, 20)
	menu_button.pressed.connect(_open_menu)
	layer.add_child(menu_button)

	_add_touch_button(layer, "◀", Vector2(28, -110), "steer_left")
	_add_touch_button(layer, "▶", Vector2(118, -110), "steer_right")
	_add_touch_button(layer, "BRAKE", Vector2(-218, -110), "brake")
	_add_touch_button(layer, "GAS", Vector2(-118, -110), "accelerate")
	_add_touch_button(layer, "NITRO", Vector2(-118, -205), "nitro")

func _add_touch_button(layer: CanvasLayer, caption: String, offset: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(82, 72)
	button.anchor_left = 0.0 if offset.x >= 0 else 1.0
	button.anchor_right = button.anchor_left
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = offset
	button.modulate = Color(1, 1, 1, 0.82)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	layer.add_child(button)

func _open_menu() -> void:
	if game_menu:
		game_menu.visible = true
		game_menu.call("_build_main_menu")
