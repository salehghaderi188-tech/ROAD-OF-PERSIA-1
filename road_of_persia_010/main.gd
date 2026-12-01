extends Node3D

# ROAD OF PERSIA 0.10 — direct-to-drive mobile prototype
# All meshes are generated procedurally; no external model or map assets required.

var car: Node3D
var car_visual: Node3D
var camera_rig: Camera3D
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
var hud_message: Label
var touch_controls: CanvasLayer
var _font: Font

const MAX_SPEED := 185.0
const ACCEL := 58.0
const BRAKE := 105.0
const DRAG := 24.0
const ROAD_LENGTH := 190.0

func _ready() -> void:
	_font = ThemeDB.fallback_font
	_build_world()
	_build_car()
	_build_camera()
	_build_hud()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _build_world() -> void:
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.055, 0.12, 0.22)
	sky_mat.sky_horizon_color = Color(0.92, 0.43, 0.20)
	sky_mat.ground_bottom_color = Color(0.055, 0.065, 0.075)
	sky_mat.ground_horizon_color = Color(0.30, 0.22, 0.18)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.66, 0.74)
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env_node.environment = env
	add_child(env_node)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38.0, -25.0, 0.0)
	sun.light_color = Color(1.0, 0.72, 0.50)
	sun.light_energy = 1.25
	add_child(sun)

	_add_box("Road", Vector3(0,-0.12,-75), Vector3(15,0.24,190), Color(0.045,0.052,0.064))
	_add_box("Left shoulder", Vector3(-8.2,-0.05,-75), Vector3(1.4,0.16,190), Color(0.22,0.19,0.15))
	_add_box("Right shoulder", Vector3(8.2,-0.05,-75), Vector3(1.4,0.16,190), Color(0.22,0.19,0.15))
	_add_box("Left terrain", Vector3(-27,-0.35,-75), Vector3(36,0.3,190), Color(0.16,0.19,0.17))
	_add_box("Right terrain", Vector3(27,-0.35,-75), Vector3(36,0.3,190), Color(0.16,0.19,0.17))

	for i in range(24):
		var z := -float(i)*7.5-2.0
		var mark := _add_box("Lane dash", Vector3(0,0.012,z), Vector3(0.16,0.025,3.3), Color(0.88,0.87,0.78))
		road_objects.append(mark)
		if i % 2 == 0:
			var side := -1.0 if i % 4 == 0 else 1.0
			var rock := _add_box("Roadside rock", Vector3(side*(12.0+float(i%3)*2.0),0.8,z-3.0), Vector3(4.0,1.6,5.0), Color(0.20,0.22,0.22))
			road_objects.append(rock)
	for i in range(12):
		var z := -float(i)*15.0-8.0
		var left_building := _add_box("Distant block", Vector3(-19,2.4,z), Vector3(8,4.8,8), Color(0.20,0.22,0.24))
		var right_building := _add_box("Distant block", Vector3(19,2.8,z-6.0), Vector3(9,5.6,10), Color(0.17,0.20,0.23))
		road_objects.append(left_building)
		road_objects.append(right_building)
	# Far mountain silhouettes.
	for i in range(9):
		var mountain := MeshInstance3D.new()
		var mesh := PrismMesh.new()
		mesh.size = Vector3(22.0, 14.0+float(i%3)*4.0, 9.0)
		mountain.mesh = mesh
		mountain.position = Vector3(-65.0+float(i)*16.0, 6.0, -145.0-float(i%2)*12.0)
		mountain.material_override = _mat(Color(0.12,0.16,0.20))
		add_child(mountain)

func _build_car() -> void:
	car = Node3D.new()
	car.position = Vector3(0,0.05,0)
	add_child(car)
	car_visual = Node3D.new()
	car.add_child(car_visual)
	var body_mat := _mat(Color(0.82,0.22,0.055),0.35,0.25)
	var dark_mat := _mat(Color(0.025,0.045,0.065),0.15,0.2)
	var glass_mat := _mat(Color(0.035,0.12,0.17),0.15,0.12)
	var gold_mat := _mat(Color(1.0,0.63,0.16),0.3,0.25)
	_add_car_box("Lower chassis",Vector3(0,0.55,0),Vector3(2.0,0.48,4.25),body_mat)
	_add_car_box("Hood",Vector3(0,0.84,-1.25),Vector3(1.88,0.22,1.45),body_mat)
	_add_car_box("Cabin",Vector3(0,1.13,0.10),Vector3(1.48,0.70,1.85),glass_mat)
	_add_car_box("Roof",Vector3(0,1.50,0.12),Vector3(1.30,0.13,1.42),body_mat)
	_add_car_box("Front splitter",Vector3(0,0.34,-2.12),Vector3(2.12,0.12,0.28),dark_mat)
	_add_car_box("Rear wing",Vector3(0,1.12,1.92),Vector3(2.0,0.10,0.34),dark_mat)
	_add_car_box("R emblem",Vector3(0,0.90,-2.18),Vector3(0.36,0.18,0.035),gold_mat)
	for x in [-1.02,1.02]:
		for z in [-1.35,1.38]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.39
			wheel_mesh.bottom_radius = 0.39
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.rotation_degrees.z = 90.0
			wheel.position = Vector3(x,0.42,z)
			wheel.material_override = dark_mat
			car_visual.add_child(wheel)
			var hub := MeshInstance3D.new()
			var hub_mesh := CylinderMesh.new()
			hub_mesh.top_radius = 0.17
			hub_mesh.bottom_radius = 0.17
			hub_mesh.height = 0.235
			hub.mesh = hub_mesh
			hub.rotation_degrees.z = 90.0
			hub.position = Vector3(x*1.01,0.42,z)
			hub.material_override = gold_mat
			car_visual.add_child(hub)
	for x in [-0.68,0.68]:
		_add_car_box("Headlight",Vector3(x,0.76,-2.19),Vector3(0.42,0.10,0.04),_mat(Color(0.35,0.82,1.0),0.1,0.1))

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
	camera_rig.position = Vector3(0,4.4,8.8)
	camera_rig.rotation_degrees = Vector3(-13.0,0,0)
	camera_rig.current = true
	add_child(camera_rig)
	camera_rig.look_at(Vector3(0,0.9,-7.0),Vector3.UP)

func _build_hud() -> void:
	touch_controls = CanvasLayer.new()
	add_child(touch_controls)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	touch_controls.add_child(root)

	hud_speed = _label(root,"000 KM/H",Vector2(0.76,0.025),Vector2(0.22,0.08),30,Color.WHITE,HORIZONTAL_ALIGNMENT_RIGHT)
	hud_nitro = _label(root,"NITRO 100%",Vector2(0.77,0.105),Vector2(0.21,0.05),17,Color(1.0,0.73,0.28),HORIZONTAL_ALIGNMENT_RIGHT)
	hud_distance = _label(root,"DIST 000.0 KM",Vector2(0.77,0.155),Vector2(0.21,0.04),14,Color(0.82,0.87,0.91),HORIZONTAL_ALIGNMENT_RIGHT)
	hud_message = _label(root,"ROAD OF PERSIA  •  R-01 YUZ",Vector2(0.02,0.025),Vector2(0.48,0.05),16,Color(1.0,0.78,0.34),HORIZONTAL_ALIGNMENT_LEFT)

	_make_button(root,"◀",Vector2(0.035,0.72),Vector2(0.105,0.18),"left")
	_make_button(root,"▶",Vector2(0.155,0.72),Vector2(0.105,0.18),"right")
	_make_button(root,"BRAKE",Vector2(0.70,0.76),Vector2(0.12,0.16),"brake")
	_make_button(root,"GAS",Vector2(0.84,0.69),Vector2(0.13,0.23),"gas")
	_make_button(root,"NITRO",Vector2(0.70,0.58),Vector2(0.12,0.12),"nitro")
	_make_button(root,"CAM",Vector2(0.035,0.06),Vector2(0.10,0.09),"camera")
	_make_button(root,"RESET",Vector2(0.15,0.06),Vector2(0.11,0.09),"reset")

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
	b.add_theme_font_size_override("font_size",18 if caption.length()<5 else 14)
	b.add_theme_color_override("font_color",Color.WHITE)
	b.add_theme_stylebox_override("normal",_button_style(Color(0.08,0.12,0.16,0.88),Color(0.9,0.62,0.22)))
	b.add_theme_stylebox_override("hover",_button_style(Color(0.17,0.21,0.24,0.95),Color(1.0,0.77,0.35)))
	b.add_theme_stylebox_override("pressed",_button_style(Color(0.45,0.18,0.06,0.95),Color(1.0,0.78,0.3)))
	parent.add_child(b)
	if action == "camera" or action == "reset":
		b.pressed.connect(_on_tap_action.bind(action))
	else:
		b.button_down.connect(_set_action.bind(action,true))
		b.button_up.connect(_set_action.bind(action,false))

func _button_style(bg: Color, border_color: Color) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border_color
	st.set_border_width_all(2)
	st.set_corner_radius_all(12)
	st.content_margin_left = 5
	st.content_margin_right = 5
	st.content_margin_top = 5
	st.content_margin_bottom = 5
	return st

func _set_action(action: String, pressed: bool) -> void:
	match action:
		"left": left_on = pressed
		"right": right_on = pressed
		"gas": gas_on = pressed
		"brake": brake_on = pressed
		"nitro": nitro_on = pressed

func _on_tap_action(action: String) -> void:
	if action == "camera":
		camera_mode = (camera_mode+1)%3
	elif action == "reset":
		car.position = Vector3(0,0.05,0)
		speed = 0.0
		steer = 0.0
		car_visual.rotation = Vector3.ZERO

func _process(delta: float) -> void:
	var steer_input := 0.0
	if left_on: steer_input -= 1.0
	if right_on: steer_input += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): steer_input -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): steer_input += 1.0
	if gas_on or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		speed = minf(MAX_SPEED,speed+ACCEL*delta)
	elif brake_on or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		speed = maxf(0.0,speed-BRAKE*delta)
	else:
		speed = maxf(0.0,speed-DRAG*delta)
	if nitro_on and nitro > 0.0 and speed > 10.0:
		speed = minf(MAX_SPEED+35.0,speed+ACCEL*1.35*delta)
		nitro = maxf(0.0,nitro-24.0*delta)
	else:
		nitro = minf(100.0,nitro+5.0*delta)
	steer = move_toward(steer,steer_input,delta*4.5)
	var steering_power := clampf(speed/75.0,0.18,1.0)
	car.position.x = clampf(car.position.x+steer*steering_power*5.2*delta,-5.2,5.2)
	car_visual.rotation.z = lerpf(car_visual.rotation.z,-steer*0.12,delta*4.0)
	car_visual.rotation.y = lerpf(car_visual.rotation.y,-steer*0.08,delta*3.0)
	distance_m += speed/3.6*delta
	for obj in road_objects:
		obj.position.z += speed/3.6*delta
		if obj.position.z > 12.0:
			obj.position.z -= ROAD_LENGTH
	_update_camera(delta)
	hud_speed.text = "%03d KM/H" % int(speed)
	hud_nitro.text = "NITRO %d%%" % int(nitro)
	hud_distance.text = "DIST %.2f KM" % (distance_m/1000.0)

func _update_camera(delta: float) -> void:
	var target := Vector3(car.position.x,4.4,8.8)
	if camera_mode == 1:
		target = Vector3(car.position.x,2.1,2.0)
	elif camera_mode == 2:
		target = Vector3(car.position.x+7.0,3.2,5.0)
	camera_rig.position = camera_rig.position.lerp(target,delta*3.0)
	camera_rig.look_at(car.position+Vector3(0,0.9,-7.0),Vector3.UP)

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
