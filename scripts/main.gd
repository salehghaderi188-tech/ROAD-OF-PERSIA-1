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
	env.ambient_light_energy = 0.86
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_density = 0.0012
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
	_static_box("Road",Vector3(0,-0.18,-235),Vector3(19,0.35,520),Color(0.055,0.063,0.07))
	_static_box("ShoulderL",Vector3(-10.5,-0.1,-235),Vector3(2,0.5,520),Color(0.31,0.27,0.21))
	_static_box("ShoulderR",Vector3(10.5,-0.1,-235),Vector3(2,0.5,520),Color(0.31,0.27,0.21))
	_static_box("BarrierL",Vector3(-9.45,0.55,-235),Vector3(0.22,1.1,520),Color(0.48,0.49,0.47))
	_static_box("BarrierR",Vector3(9.45,0.55,-235),Vector3(0.22,1.1,520),Color(0.48,0.49,0.47))
	for z in range(-490,30,12):
		_visual_box("LaneMark",Vector3(0,0.015,z),Vector3(0.18,0.025,5.5),Color(0.92,0.86,0.68))
		_visual_box("EdgeL",Vector3(-8.7,0.015,z),Vector3(0.12,0.025,5.5),Color(0.88,0.82,0.65))
		_visual_box("EdgeR",Vector3(8.7,0.015,z),Vector3(0.12,0.025,5.5),Color(0.88,0.82,0.65))
	for i in range(24):
		var side := -1.0 if i % 2 == 0 else 1.0
		var h := 22.0 + float((i*13)%27)
		var mountain := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 1.0
		cone.height = h
		cone.radial_segments = 5
		mountain.mesh = cone
		mountain.position = Vector3(side*(35.0+float(i%4)*7.0),h*0.42,-i*22.0-15.0)
		mountain.scale = Vector3(h*0.62,1.0,h*0.72)
		var mm := StandardMaterial3D.new()
		mm.albedo_color = Color(0.19,0.23,0.25) if i%3 else Color(0.28,0.29,0.27)
		mountain.material_override = mm
		add_child(mountain)
	for side in [-1.0,1.0]:
		for i in range(18):
			var w := 7.0+float((i*5)%7)
			var h := 8.0+float((i*11)%23)
			var b := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(w,h,10.0+float(i%3)*4.0)
			b.mesh = bm
			b.position = Vector3(side*(17.0+w*0.55),h*0.5-0.1,-i*27.0-10.0)
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.38,0.34,0.29) if i%2==0 else Color(0.28,0.31,0.32)
			b.material_override = mat
			add_child(b)
	for z in range(-480,10,48):
		for side in [-1.0,1.0]:
			var pole := MeshInstance3D.new()
			var pm := CylinderMesh.new()
			pm.top_radius=0.07
			pm.bottom_radius=0.11
			pm.height=7.0
			pole.mesh=pm
			pole.position=Vector3(side*10.8,3.5,z)
			add_child(pole)
			var lamp := MeshInstance3D.new()
			var lm := BoxMesh.new()
			lm.size=Vector3(0.65,0.12,0.32)
			lamp.mesh=lm
			lamp.position=Vector3(side*10.45,7.0,z)
			var glow := StandardMaterial3D.new()
			glow.albedo_color=Color(0.95,0.72,0.4)
			glow.emission_enabled=true
			glow.emission=Color(0.65,0.38,0.14)
			lamp.material_override=glow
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
	player.position=Vector3(0,0.12,0)
	add_child(player)
	rig=Node3D.new()
	rig.name="CameraRig"
	rig.position=Vector3(0,2.85,6.15)
	player.add_child(rig)
	cam=Camera3D.new()
	cam.position=Vector3(0,0.4,0)
	cam.rotation_degrees=Vector3(-10,0,0)
	cam.current=true
	cam.fov=64
	rig.add_child(cam)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer=2
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position=Vector2(22,18)
	panel.custom_minimum_size=Vector2(220,82)
	layer.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	speed_label=Label.new()
	speed_label.text="000 KM/H"
	speed_label.add_theme_font_size_override("font_size",27)
	stack.add_child(speed_label)
	nitro_label=Label.new()
	nitro_label.text="NITRO 100%"
	stack.add_child(nitro_label)
	var menu_btn := Button.new()
	menu_btn.text="Ⅱ  MENU"
	menu_btn.custom_minimum_size=Vector2(112,54)
	menu_btn.anchor_left=1.0
	menu_btn.anchor_right=1.0
	menu_btn.position=Vector2(-132,18)
	menu_btn.pressed.connect(_open_menu)
	layer.add_child(menu_btn)
	_touch_button(layer,"◀",Vector2(24,-128),"steer_left",false)
	_touch_button(layer,"▶",Vector2(142,-128),"steer_right",false)
	_touch_button(layer,"BRAKE",Vector2(-270,-125),"brake",true)
	_touch_button(layer,"GAS",Vector2(-142,-125),"accelerate",true)
	_touch_button(layer,"NITRO",Vector2(-142,-238),"nitro",true)

func _touch_button(layer: CanvasLayer,caption: String,offset: Vector2,action: String,right_side: bool) -> void:
	var button := Button.new()
	button.text=caption
	button.custom_minimum_size=Vector2(112,94)
	button.add_theme_font_size_override("font_size",19)
	button.anchor_left=1.0 if right_side else 0.0
	button.anchor_right=button.anchor_left
	button.anchor_top=1.0
	button.anchor_bottom=1.0
	button.position=offset
	button.modulate=Color(1,1,1,0.78)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	layer.add_child(button)

func _open_menu() -> void:
	if menu:
		menu.visible=true
		menu.call("_build_main_menu")
