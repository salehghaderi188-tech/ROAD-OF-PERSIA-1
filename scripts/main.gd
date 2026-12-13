extends Node3D
const CAR = preload("res://scripts/player_car.gd")
const MENU = preload("res://scripts/game_menu.gd")
const AUDIO = preload("res://scripts/audio_manager.gd")
var player: CAR
var menu: MENU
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
	var regional_world: Node3D = preload("res://world/tehran_alborz/tehran_alborz_world.gd").new()
	regional_world.name = "Season01_Tehran_Alborz"
	add_child(regional_world)
	regional_world.call("build_world")
	var detail_pack: Node3D = preload("res://world/tehran_alborz/tehran_alborz_detail_pack.gd").new()
	detail_pack.name = "Season01_Tehran_Alborz_Details"
	add_child(detail_pack)
	detail_pack.call("build_detail_pack")
	var route_expansion: Node3D = preload("res://world/tehran_alborz/season01_route_expansion.gd").new()
	route_expansion.name = "Season01_Routes_B1_And_Hidden_Roads"
	add_child(route_expansion)
	route_expansion.call("build_expansion")
	_spawn_car()
	_build_hud()
	var cinematic: CanvasLayer = preload("res://scripts/cinematic_director.gd").new()
	cinematic.name = "CinematicDirector"
	add_child(cinematic)
	cinematic.call("configure", rig, cam)
	var race_events: Node = preload("res://scripts/race_event_manager.gd").new()
	race_events.name = "RaceEventManager"
	add_child(race_events)
	race_events.call("configure", player, get_node("GameplayHUD"), cinematic)
	audio = AUDIO.new()
	audio.name = "RoadAudioManager"
	add_child(audio)
	menu = MENU.new()
	add_child(menu)
	menu.setup(self, player, rig, cam, sun, world_env.environment, audio)

func _process(delta: float) -> void:
	if day_cycle_enabled:
		clock = fposmod(clock + delta * 0.0015, 1.0)
	var angle := clock * TAU
	sun.rotation.x = angle
	sun.light_energy = clampf(0.12 + maxf(0.0, sin(angle)) * 1.25, 0.08, 1.4)
	if player:
		speed_label.text = "%03d KM/H" % int(absf(player.speed_value) * 3.6)
		nitro_label.text = "NITRO  %d%%" % int(player.nitro_amount)
		audio.set_engine_speed(absf(player.speed_value) / player.max_speed)

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_open_menu()

func _setup_input() -> void:
	var binds := {"accelerate":[KEY_W,KEY_UP],"brake":[KEY_S,KEY_DOWN],"steer_left":[KEY_A,KEY_LEFT],"steer_right":[KEY_D,KEY_RIGHT],"nitro":[KEY_SPACE],"handbrake":[KEY_SHIFT]}
	for action in binds:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for key in binds[action]:
			var e := InputEventKey.new()
			e.physical_keycode = key
			InputMap.action_add_event(action,e)

func _build_environment() -> void:
	world_env = WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.035,0.085,0.16)
	sm.sky_horizon_color = Color(0.82,0.48,0.29)
	sm.ground_bottom_color = Color(0.09,0.105,0.12)
	sm.ground_horizon_color = Color(0.28,0.23,0.2)
	sky.sky_material = sm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55,0.62,0.72)
	env.ambient_light_energy = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.15
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_density = 0.0010
	env.fog_light_color = Color(0.55,0.48,0.42)
	world_env.environment = env
	add_child(world_env)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35,-25,0)
	sun.light_color = Color(1.0,0.82,0.65)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 110.0
	add_child(sun)

func _build_world() -> void:
	# Asphalt with procedural surface variation instead of a flat black slab.
	var road_body := StaticBody3D.new()
	road_body.name = "TehranUrbanHighway"
	var road_mesh := MeshInstance3D.new()
	var road_box := BoxMesh.new()
	road_box.size = Vector3(20.0, 0.34, 560.0)
	road_mesh.mesh = road_box
	var asphalt_noise := FastNoiseLite.new()
	asphalt_noise.frequency = 0.045
	asphalt_noise.fractal_octaves = 3
	var asphalt_texture := NoiseTexture2D.new()
	asphalt_texture.noise = asphalt_noise
	asphalt_texture.width = 512
	asphalt_texture.height = 512
	asphalt_texture.seamless = true
	var asphalt := StandardMaterial3D.new()
	asphalt.albedo_color = Color(0.29, 0.30, 0.30)
	asphalt.albedo_texture = asphalt_texture
	asphalt.roughness = 0.94
	road_mesh.material_override = asphalt
	road_body.add_child(road_mesh)
	var road_collision := CollisionShape3D.new()
	var road_shape := BoxShape3D.new()
	road_shape.size = road_box.size
	road_collision.shape = road_shape
	road_body.add_child(road_collision)
	road_body.position = Vector3(0, -0.18, -250)
	add_child(road_body)

	# Curbs, sidewalks and drainage strips.
	for side in [-1.0, 1.0]:
		_static_box("ConcreteSidewalk", Vector3(side * 11.9, -0.03, -250), Vector3(3.8, 0.34, 560), Color(0.43, 0.44, 0.43))
		_static_box("RaisedCurb", Vector3(side * 9.95, 0.04, -250), Vector3(0.24, 0.28, 560), Color(0.68, 0.66, 0.59))
		_static_box("Drainage", Vector3(side * 9.68, 0.012, -250), Vector3(0.16, 0.035, 560), Color(0.13, 0.15, 0.16))
		_visual_box("RoadEdgeLine", Vector3(side * 8.95, 0.012, -250), Vector3(0.13, 0.025, 560), Color(0.91, 0.87, 0.73))
	for z in range(-540, 20, 13):
		_visual_box("DashedLaneLine", Vector3(0, 0.015, z), Vector3(0.16, 0.026, 5.8), Color(0.94, 0.88, 0.73))
	for side in [-1.0, 1.0]:
		for z in range(-540, 20, 42):
			_visual_box("LaneReflector", Vector3(side * 4.5, 0.022, z), Vector3(0.08, 0.035, 0.55), Color(0.95, 0.77, 0.39))

	# Tehran-style mid-rise blocks: varied heights, facade bands, windows and balconies.
	for i in range(10):
		var z := -i * 34.0 - 12.0
		_build_city_building(-1.0, z, i)
		_build_city_building(1.0, z - 9.0, i + 7)

	# Street trees and planted islands.
	for z in range(-510, 0, 58):
		for side in [-1.0, 1.0]:
			_build_street_tree(side * 14.1, z)
			_build_street_lamp(side * 9.2, z - 12.0)

	# Distant Alborz silhouette, kept outside the playable road corridor.
	for i in range(18):
		var side := -1.0 if i % 2 == 0 else 1.0
		var height := 28.0 + float((i * 17) % 32)
		var peak := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 1.0
		cone.height = height
		cone.radial_segments = 7
		peak.mesh = cone
		peak.scale = Vector3(height * 0.72, 1.0, height * 0.95)
		peak.position = Vector3(side * (115.0 + float(i % 4) * 13.0), height * 0.45 - 2.0, -i * 39.0 - 35.0)
		var rock := StandardMaterial3D.new()
		rock.albedo_color = Color(0.25, 0.28, 0.29) if i % 3 else Color(0.35, 0.32, 0.28)
		rock.roughness = 1.0
		peak.material_override = rock
		add_child(peak)

func _build_city_building(side: float, z: float, index: int) -> void:
	var width := 8.0 + float((index * 7) % 6)
	var depth := 17.0 + float((index * 11) % 8)
	var floors := 3 + (index % 5)
	var height := float(floors) * 3.15
	var center_x := side * (16.0 + width * 0.5)
	var palette := [
		Color(0.55, 0.49, 0.41), Color(0.39, 0.43, 0.46),
		Color(0.61, 0.57, 0.49), Color(0.34, 0.37, 0.39)
	]
	var facade := StandardMaterial3D.new()
	facade.albedo_color = palette[index % palette.size()]
	facade.roughness = 0.88
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(width, height, depth)
	body.mesh = body_mesh
	body.material_override = facade
	body.position = Vector3(center_x, height * 0.5, z)
	add_child(body)

	var window_material := StandardMaterial3D.new()
	window_material.albedo_color = Color(0.075, 0.12, 0.16)
	window_material.metallic = 0.32
	window_material.roughness = 0.2
	var balcony_material := StandardMaterial3D.new()
	balcony_material.albedo_color = Color(0.67, 0.64, 0.57)
	balcony_material.roughness = 0.8
	var front_x := side * 16.0
	for floor_index in range(floors):
		var y := 1.35 + float(floor_index) * 3.15
		for window_index in range(2):
			var offset_z := (float(window_index) - 0.5) * (depth * 0.34)
			var window := MeshInstance3D.new()
			var pane := BoxMesh.new()
			pane.size = Vector3(0.10, 1.25, 1.55)
			window.mesh = pane
			window.material_override = window_material
			window.position = Vector3(front_x + side * 0.065, y, z + offset_z)
			add_child(window)
			var sill := MeshInstance3D.new()
			var sill_mesh := BoxMesh.new()
			sill_mesh.size = Vector3(0.32, 0.10, 1.85)
			sill.mesh = sill_mesh
			sill.material_override = balcony_material
			sill.position = Vector3(front_x + side * 0.16, y - 0.72, z + offset_z)
			add_child(sill)
	# Ground-floor shopfront and a simple roof parapet.
	var shop := MeshInstance3D.new()
	var shop_mesh := BoxMesh.new()
	shop_mesh.size = Vector3(0.12, 2.15, depth * 0.72)
	shop.mesh = shop_mesh
	shop.material_override = window_material
	shop.position = Vector3(front_x + side * 0.08, 1.12, z)
	add_child(shop)
	_static_box("RoofParapet", Vector3(center_x, height + 0.28, z), Vector3(width + 0.2, 0.55, depth + 0.2), facade.albedo_color.darkened(0.18))

func _build_street_tree(x: float, z: float) -> void:
	var planter := MeshInstance3D.new()
	var planter_mesh := CylinderMesh.new()
	planter_mesh.top_radius = 0.75
	planter_mesh.bottom_radius = 0.82
	planter_mesh.height = 0.34
	planter.mesh = planter_mesh
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.34, 0.35, 0.33)
	planter.material_override = stone
	planter.position = Vector3(x, 0.12, z)
	add_child(planter)
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.13
	trunk_mesh.bottom_radius = 0.2
	trunk_mesh.height = 2.8
	trunk.mesh = trunk_mesh
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.25, 0.17, 0.12)
	trunk.material_override = bark
	trunk.position = Vector3(x, 1.55, z)
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.25
	crown_mesh.height = 2.3
	crown.mesh = crown_mesh
	var leaves := StandardMaterial3D.new()
	leaves.albedo_color = Color(0.12, 0.25, 0.16)
	leaves.roughness = 0.95
	crown.material_override = leaves
	crown.position = Vector3(x, 3.0, z)
	add_child(crown)

func _build_street_lamp(x: float, z: float) -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.045
	pole_mesh.bottom_radius = 0.09
	pole_mesh.height = 7.2
	pole.mesh = pole_mesh
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.16, 0.18, 0.20)
	metal.metallic = 0.72
	metal.roughness = 0.38
	pole.material_override = metal
	pole.position = Vector3(x, 3.6, z)
	add_child(pole)
	var arm := MeshInstance3D.new()
	var arm_mesh := BoxMesh.new()
	arm_mesh.size = Vector3(1.15, 0.09, 0.12)
	arm.mesh = arm_mesh
	arm.material_override = metal
	arm.position = Vector3(x - signf(x) * 0.52, 7.0, z)
	add_child(arm)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.73, 0.43)
	lamp.light_energy = 0.75
	lamp.omni_range = 12.0
	lamp.position = Vector3(x - signf(x) * 0.95, 6.85, z)
	add_child(lamp)

func _static_box(label: String,pos: Vector3,size: Vector3,color: Color) -> void:
	var body := StaticBody3D.new()
	body.name=label
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size=size
	mesh.mesh=box
	var mat := StandardMaterial3D.new()
	mat.albedo_color=color
	mat.roughness=0.9
	mesh.material_override=mat
	body.add_child(mesh)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size=size
	col.shape=shape
	body.add_child(col)
	body.position=pos
	add_child(body)

func _visual_box(label: String,pos: Vector3,size: Vector3,color: Color) -> void:
	var node := MeshInstance3D.new()
	node.name=label
	var box := BoxMesh.new()
	box.size=size
	node.mesh=box
	var mat := StandardMaterial3D.new()
	mat.albedo_color=color
	node.material_override=mat
	node.position=pos
	add_child(node)

func _spawn_car() -> void:
	player=CAR.new()
	player.name="R01_CHEETAH"
	player.position=Vector3(0,0.08,0)
	add_child(player)
	rig=Node3D.new()
	rig.name="CameraRig"
	rig.position=Vector3(0,2.45,5.45)
	player.add_child(rig)
	cam=Camera3D.new()
	cam.position=Vector3(0,0.4,0)
	cam.rotation_degrees=Vector3(-10,0,0)
	cam.current=true
	cam.fov=68
	rig.add_child(cam)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "GameplayHUD"
	layer.layer = 2
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(22, 18)
	panel.custom_minimum_size = Vector2(220, 82)
	layer.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	speed_label = Label.new()
	speed_label.text = "000 KM/H"
	speed_label.add_theme_font_size_override("font_size", 30)
	stack.add_child(speed_label)
	nitro_label = Label.new()
	nitro_label.text = "NITRO 100%"
	nitro_label.add_theme_font_size_override("font_size", 19)
	stack.add_child(nitro_label)
	var menu_btn := Button.new()
	menu_btn.text = "Ⅱ  MENU"
	menu_btn.custom_minimum_size = Vector2(128, 60)
	menu_btn.add_theme_font_size_override("font_size", 21)
	menu_btn.anchor_left = 1.0
	menu_btn.anchor_right = 1.0
	menu_btn.position = Vector2(-150, 18)
	menu_btn.pressed.connect(_open_menu)
	layer.add_child(menu_btn)

	# ROAD OF PERSIA is mobile-first: always create touch controls.
	# This also keeps the controls visible when Android feature tags differ
	# between editor previews and exported APK builds.
	_touch_button(layer, "◀", Vector2(26, -122), "steer_left", false, Vector2(118, 104))
	_touch_button(layer, "▶", Vector2(158, -122), "steer_right", false, Vector2(118, 104))
	_touch_button(layer, "DRIFT / HANDBRAKE", Vector2(92, -238), "handbrake", false, Vector2(150, 92))
	_touch_button(layer, "BRAKE / REVERSE", Vector2(-278, -122), "brake", true, Vector2(142, 104))
	_touch_button(layer, "GAS", Vector2(-128, -122), "accelerate", true, Vector2(118, 104))
	_touch_button(layer, "NITRO", Vector2(-142, -238), "nitro", true, Vector2(126, 92))

func _touch_button(layer: CanvasLayer, caption: String, offset: Vector2, action: String, right_side: bool, button_size: Vector2) -> void:
	var button := Button.new()
	button.name = "TouchControl_" + action
	button.text = caption
	button.custom_minimum_size = button_size
	button.add_theme_font_size_override("font_size", 21)
	button.anchor_left = 1.0 if right_side else 0.0
	button.anchor_right = button.anchor_left
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = offset
	button.modulate = Color(1, 1, 1, 0.86)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	layer.add_child(button)

func _open_menu() -> void:
	if menu:
		menu.visible=true
		menu.call("_build_main_menu")
