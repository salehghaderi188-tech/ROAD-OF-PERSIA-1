extends Node3D

const CARS = preload("res://scripts/car_catalog.gd")
const PLAYER_SCRIPT = preload("res://scripts/player_car.gd")

var selected_car_index := 0
var player: PlayerCar
var ui_layer: CanvasLayer
var ui_root: Control
var garage_model: Node3D
var garage_viewport: SubViewport
var garage_rotation := 0.0
var speed_label: Label
var nitro_label: Label
var is_mobile := false
var current_screen := "menu"
var body_color := Color(0.72, 0.12, 0.055)
var tuning_power := 1.0
var tuning_handling := 1.0

func _ready() -> void:
	is_mobile = OS.has_feature("mobile") or OS.get_name() == "Android" or OS.get_name() == "iOS"
	_setup_input()
	_create_ui()
	_show_main_menu()

func _process(delta: float) -> void:
	if garage_model != null and is_instance_valid(garage_model):
		garage_rotation += delta * 0.35
		garage_model.rotation.y = garage_rotation
	if player != null and is_instance_valid(player) and speed_label != null:
		speed_label.text = "%03d KM/H" % int(absf(player.speed_value) * 3.6)
		nitro_label.text = "نیترو  %d%%" % int(player.nitro_amount)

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

func _create_ui() -> void:
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	ui_root = Control.new()
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(ui_root)

func _clear_ui() -> void:
	for child in ui_root.get_children():
		child.queue_free()
	garage_model = null
	garage_viewport = null
	speed_label = null
	nitro_label = null

func _show_main_menu() -> void:
	_remove_world()
	current_screen = "menu"
	_clear_ui()
	var background := ColorRect.new()
	background.color = Color(0.018, 0.03, 0.048, 0.96)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(background)

	var column := VBoxContainer.new()
	column.anchor_left = 0.5
	column.anchor_right = 0.5
	column.anchor_top = 0.5
	column.anchor_bottom = 0.5
	column.offset_left = -235
	column.offset_right = 235
	column.offset_top = -220
	column.offset_bottom = 220
	column.add_theme_constant_override("separation", 18)
	ui_root.add_child(column)

	var title := _label("ROAD OF PERSIA", 38, Color(0.92, 0.82, 0.64))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var subtitle := _label("جاده‌های پارس  |  نبض آسفالت", 23, Color(0.83, 0.87, 0.91))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(subtitle)
	var gap := Control.new()
	gap.custom_minimum_size.y = 14
	column.add_child(gap)

	_add_menu_button(column, "شروع مسابقه", func(): _start_race())
	_add_menu_button(column, "انتخاب خودرو و مشخصات", func(): _show_car_list())
	_add_menu_button(column, "گاراژ سه‌بعدی و تیونینگ", func(): _show_garage())
	_add_menu_button(column, "راهنمای کنترل", func(): _show_controls_help())

func _show_car_list() -> void:
	_remove_world()
	current_screen = "cars"
	_clear_ui()
	var panel := _screen_panel("انتخاب خودرو و مشخصات")
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 10)
	scroll.add_child(list)

	for i in range(CARS.CARS.size()):
		var car: Dictionary = CARS.get_car(i)
		var row := PanelContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list.add_child(row)
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 12)
		row.add_child(line)
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(details)
		details.add_child(_label(str(car.name) + "  |  " + str(car["class"]), 22))
		details.add_child(_label("قدرت: %s اسب‌بخار   سرعت: %s km/h   شتاب: %s ثانیه   هندلینگ: %s" % [car.hp, car.top_speed, car.accel, car.handling], 15, Color(0.73, 0.79, 0.85)))
		var idx := i
		var choose := _button("انتخاب", 17, Vector2(120, 58))
		choose.pressed.connect(func():
			selected_car_index = idx
			_show_garage()
		)
		line.add_child(choose)

	var back := _button("بازگشت", 18, Vector2(150, 58))
	back.pressed.connect(_show_main_menu)
	panel.add_child(back)

func _show_garage() -> void:
	_remove_world()
	current_screen = "garage"
	_clear_ui()
	var panel := _screen_panel("گاراژ | نمایش سه‌بعدی و شخصی‌سازی")
	var car: Dictionary = CARS.get_car(selected_car_index)

	var viewport_box := SubViewportContainer.new()
	viewport_box.custom_minimum_size = Vector2(0, 300)
	viewport_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	viewport_box.stretch = true
	panel.add_child(viewport_box)

	garage_viewport = SubViewport.new()
	garage_viewport.size = Vector2i(960, 540)
	garage_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_box.add_child(garage_viewport)
	var garage_world := Node3D.new()
	garage_viewport.add_child(garage_world)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 2.5, 7.5)
	camera.look_at(Vector3(0, 0.8, 0), Vector3.UP)
	camera.current = true
	garage_world.add_child(camera)
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-35, -25, 0)
	key_light.light_energy = 1.7
	key_light.shadow_enabled = true
	garage_world.add_child(key_light)
	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(-4, 2, 2)
	fill_light.light_energy = 2.2
	fill_light.omni_range = 12
	garage_world.add_child(fill_light)
	var floor := MeshInstance3D.new()
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(20, 20)
	floor.mesh = floor_mesh
	floor.rotation.x = 0
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.055, 0.065, 0.078)
	floor_mat.metallic = 0.25
	floor_mat.roughness = 0.42
	floor.material_override = floor_mat
	floor.position.y = -0.08
	garage_world.add_child(floor)

	var packed := load(str(car.path)) as PackedScene
	if packed != null:
		garage_model = packed.instantiate()
		garage_model.scale = Vector3.ONE * _model_fit_scale(garage_model, float(car.scale))
		garage_model.position.y = 0.0
		garage_world.add_child(garage_model)
		_apply_color_recursive(garage_model, body_color)
	else:
		var fallback := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(2, 0.8, 4)
		fallback.mesh = mesh
		fallback.position.y = 0.7
		garage_world.add_child(fallback)
		garage_model = fallback

	var name_label := _label("%s  |  %s" % [car.name, car["class"]], 22)
	panel.add_child(name_label)
	panel.add_child(_label("قدرت %s اسب‌بخار  •  سرعت %s km/h  •  شتاب %s ثانیه  •  هندلینگ %s" % [car.hp, car.top_speed, car.accel, car.handling], 15, Color(0.78, 0.83, 0.88)))

	var colors := HBoxContainer.new()
	colors.add_theme_constant_override("separation", 10)
	panel.add_child(_label("رنگ بدنه", 18))
	panel.add_child(colors)
	_add_color_button(colors, "قرمز", Color(0.72, 0.12, 0.055))
	_add_color_button(colors, "آبی", Color(0.035, 0.22, 0.62))
	_add_color_button(colors, "مشکی", Color(0.025, 0.03, 0.04))
	_add_color_button(colors, "نقره‌ای", Color(0.55, 0.61, 0.68))

	panel.add_child(_label("تیونینگ موتور", 17))
	var power_slider := HSlider.new()
	power_slider.min_value = 0.8
	power_slider.max_value = 1.35
	power_slider.step = 0.05
	power_slider.value = tuning_power
	power_slider.value_changed.connect(func(v: float): tuning_power = v)
	panel.add_child(power_slider)
	panel.add_child(_label("تیونینگ هندلینگ و تعلیق", 17))
	var handling_slider := HSlider.new()
	handling_slider.min_value = 0.8
	handling_slider.max_value = 1.3
	handling_slider.step = 0.05
	handling_slider.value = tuning_handling
	handling_slider.value_changed.connect(func(v: float): tuning_handling = v)
	panel.add_child(handling_slider)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	panel.add_child(buttons)
	var race := _button("رانندگی با این خودرو", 18, Vector2(230, 60))
	race.pressed.connect(_start_race)
	buttons.add_child(race)
	var back := _button("فهرست خودروها", 18, Vector2(180, 60))
	back.pressed.connect(_show_car_list)
	buttons.add_child(back)
	var home := _button("منوی اصلی", 18, Vector2(150, 60))
	home.pressed.connect(_show_main_menu)
	buttons.add_child(home)

func _add_color_button(parent: HBoxContainer, caption: String, color: Color) -> void:
	var button := _button(caption, 15, Vector2(95, 48))
	button.pressed.connect(func():
		body_color = color
		if garage_model != null:
			_apply_color_recursive(garage_model, color)
	)
	parent.add_child(button)

func _apply_color_recursive(node: Node, color: Color) -> void:
	if node is MeshInstance3D:
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh != null:
			for surface in range(mesh_node.mesh.get_surface_count()):
				var source := mesh_node.get_active_material(surface)
				if source is StandardMaterial3D:
					var material := (source as StandardMaterial3D).duplicate() as StandardMaterial3D
					var base := material.albedo_color
					var brightness := (base.r + base.g + base.b) / 3.0
					if brightness > 0.22 and base.a > 0.5:
						material.albedo_color = Color(color.r, color.g, color.b, base.a)
						mesh_node.set_surface_override_material(surface, material)
	for child in node.get_children():
		_apply_color_recursive(child, color)

func _show_controls_help() -> void:
	_remove_world()
	current_screen = "help"
	_clear_ui()
	var panel := _screen_panel("راهنمای کنترل")
	panel.add_child(_label("موبایل: دکمه‌های لمسی فقط روی Android و iOS نمایش داده می‌شوند.", 19))
	panel.add_child(_label("گاز: حرکت رو به جلو     ترمز: کاهش سرعت و سپس دنده عقب", 17))
	panel.add_child(_label("چپ و راست: فرمان     نیترو: افزایش شتاب     دریفت: ترمز دستی و لغزش", 17))
	panel.add_child(_label("وب و دسکتاپ: W یا ↑ گاز | S یا ↓ ترمز/عقب | A/D فرمان | Space نیترو | Shift دریفت", 16))
	var back := _button("بازگشت", 18, Vector2(150, 58))
	back.pressed.connect(_show_main_menu)
	panel.add_child(back)

func _screen_panel(heading: String) -> VBoxContainer:
	var outer := PanelContainer.new()
	outer.anchor_left = 0.06
	outer.anchor_right = 0.94
	outer.anchor_top = 0.05
	outer.anchor_bottom = 0.95
	ui_root.add_child(outer)
	var panel := VBoxContainer.new()
	panel.add_theme_constant_override("separation", 12)
	outer.add_child(panel)
	var title := _label(heading, 27, Color(0.94, 0.82, 0.62))
	panel.add_child(title)
	return panel

func _label(caption: String, font_size: int, color := Color(0.92, 0.94, 0.97)) -> Label:
	var label := Label.new()
	label.text = caption
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _button(caption: String, font_size: int, minimum: Vector2) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = minimum
	button.add_theme_font_size_override("font_size", font_size)
	return button

func _add_menu_button(parent: VBoxContainer, caption: String, callback: Callable) -> void:
	var button := _button(caption, 22, Vector2(0, 66))
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(callback)
	parent.add_child(button)

func _start_race() -> void:
	current_screen = "race"
	_clear_ui()
	_remove_world()
	_build_environment()
	_build_road_and_scenery()
	_spawn_player()
	_build_race_hud()

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.035, 0.09, 0.17)
	sky_material.sky_horizon_color = Color(0.72, 0.48, 0.31)
	sky_material.ground_bottom_color = Color(0.12, 0.105, 0.09)
	sky_material.ground_horizon_color = Color(0.42, 0.32, 0.24)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.58, 0.64, 0.72)
	environment.ambient_light_energy = 0.8
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = environment
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -28, 0)
	sun.light_color = Color(1.0, 0.84, 0.69)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	add_child(sun)

func _build_road_and_scenery() -> void:
	var road := MeshInstance3D.new()
	var road_mesh := PlaneMesh.new()
	road_mesh.size = Vector2(18, 260)
	road.mesh = road_mesh
	road.position = Vector3(0, 0.0, -115)
	var asphalt := StandardMaterial3D.new()
	asphalt.albedo_color = Color(0.105, 0.115, 0.125)
	asphalt.roughness = 0.96
	var noise := FastNoiseLite.new()
	noise.frequency = 0.09
	var noise_texture := NoiseTexture2D.new()
	noise_texture.width = 256
	noise_texture.height = 256
	noise_texture.noise = noise
	asphalt.albedo_texture = noise_texture
	road.material_override = asphalt
	add_child(road)

	var ground := MeshInstance3D.new()
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(500, 500)
	ground.mesh = ground_mesh
	ground.position = Vector3(0, -0.24, -110)
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color(0.24, 0.22, 0.18)
	ground_mat.roughness = 1.0
	ground.material_override = ground_mat
	add_child(ground)

	for z in range(-240, 10, 14):
		_add_road_box("Lane_Dash", Vector3(0, 0.025, z), Vector3(0.16, 0.025, 6.0), Color(0.88, 0.84, 0.72), false)
	for side in [-1.0, 1.0]:
		_add_road_box("Road_Edge", Vector3(side * 8.7, 0.03, -115), Vector3(0.12, 0.035, 260), Color(0.72, 0.69, 0.61), false)
		_add_road_box("Guardrail", Vector3(side * 10.2, 0.65, -115), Vector3(0.22, 0.42, 250), Color(0.42, 0.46, 0.49), true)
		for i in range(16):
			var z := -i * 16.0 - 5.0
			var hill := MeshInstance3D.new()
			var hill_mesh := SphereMesh.new()
			hill_mesh.radius = 1.0
			hill_mesh.height = 2.0
			hill.mesh = hill_mesh
			hill.position = Vector3(side * (23.0 + float(i % 4) * 5.0), 3.0 + float((i * 7) % 9), z)
			hill.scale = Vector3(10.0 + float(i % 3) * 3.0, 7.0 + float(i % 5), 15.0 + float(i % 4) * 2.0)
			var hill_mat := StandardMaterial3D.new()
			hill_mat.albedo_color = Color(0.22, 0.25, 0.24)
			hill_mat.roughness = 1.0
			hill.material_override = hill_mat
			add_child(hill)

func _add_road_box(label: String, pos: Vector3, dimensions: Vector3, tint: Color, collision: bool) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.metallic = 0.25 if collision else 0.0
	material.roughness = 0.72
	mesh_instance.material_override = material
	mesh_instance.position = pos
	add_child(mesh_instance)
	if collision:
		var body := StaticBody3D.new()
		body.position = pos
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = dimensions
		shape.shape = box
		body.add_child(shape)
		add_child(body)

func _spawn_player() -> void:
	var car: Dictionary = CARS.get_car(selected_car_index)
	player = PLAYER_SCRIPT.new()
	player.name = "PlayerVehicle"
	player.model_path = str(car.path)
	player.model_scale = float(car.scale)
	player.max_speed = float(car.top_speed) / 3.6
	player.acceleration *= tuning_power
	player.steering_strength *= tuning_handling
	add_child(player)
	player.position = Vector3(0, 0.7, 0)

	var rig := Node3D.new()
	rig.name = "ChaseCameraRig"
	rig.position = Vector3(0, 3.4, 8.5)
	player.add_child(rig)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 0.25, 0)
	camera.rotation_degrees = Vector3(-11, 0, 0)
	camera.current = true
	camera.fov = 72
	rig.add_child(camera)

func _build_race_hud() -> void:
	var hud := Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(hud)
	var top := PanelContainer.new()
	top.position = Vector2(22, 18)
	top.custom_minimum_size = Vector2(230, 82)
	hud.add_child(top)
	var labels := VBoxContainer.new()
	top.add_child(labels)
	speed_label = _label("000 KM/H", 28)
	nitro_label = _label("نیترو  100%", 18, Color(0.38, 0.83, 1.0))
	labels.add_child(speed_label)
	labels.add_child(nitro_label)

	var menu_button := _button("مکث / منو", 16, Vector2(120, 54))
	menu_button.anchor_left = 1
	menu_button.anchor_right = 1
	menu_button.offset_left = -145
	menu_button.offset_right = -20
	menu_button.offset_top = 18
	menu_button.offset_bottom = 72
	menu_button.pressed.connect(_show_pause_menu)
	hud.add_child(menu_button)

	if is_mobile:
		_add_touch_button(hud, "◀", Vector2(26, -116), "steer_left", false)
		_add_touch_button(hud, "▶", Vector2(126, -116), "steer_right", false)
		_add_touch_button(hud, "گاز", Vector2(-230, -116), "accelerate", true)
		_add_touch_button(hud, "ترمز / عقب", Vector2(-125, -116), "brake", true)
		_add_touch_button(hud, "نیترو", Vector2(-230, -218), "nitro", true)
		_add_touch_button(hud, "دریفت", Vector2(-125, -218), "handbrake", true)

func _add_touch_button(parent: Control, caption: String, offset: Vector2, action: String, right_side: bool) -> void:
	var button := _button(caption, 19, Vector2(94, 86))
	button.anchor_left = 1.0 if right_side else 0.0
	button.anchor_right = button.anchor_left
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x
	button.offset_right = offset.x + 96
	button.offset_top = offset.y
	button.offset_bottom = offset.y + 88
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	parent.add_child(button)

func _show_pause_menu() -> void:
	_clear_ui()
	var panel := _screen_panel("مسابقه متوقف شد")
	var resume := _button("ادامه مسابقه", 20, Vector2(210, 64))
	resume.pressed.connect(func():
		_clear_ui()
		_build_race_hud()
	)
	panel.add_child(resume)
	var garage := _button("گاراژ", 20, Vector2(210, 64))
	garage.pressed.connect(_show_garage)
	panel.add_child(garage)
	var home := _button("منوی اصلی", 20, Vector2(210, 64))
	home.pressed.connect(_show_main_menu)
	panel.add_child(home)

func _remove_world() -> void:
	for child in get_children():
		if child != ui_layer:
			child.queue_free()
	player = null

func _model_fit_scale(root: Node, base_scale: float) -> float:
	var mesh_node := _find_first_mesh(root)
	if mesh_node == null or mesh_node.mesh == null:
		return base_scale
	var bounds := mesh_node.get_aabb()
	var horizontal_length := maxf(bounds.size.x, bounds.size.z)
	if horizontal_length <= 0.001:
		return base_scale
	return base_scale * clampf(4.2 / horizontal_length, 0.03, 80.0)

func _find_first_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		return node as MeshInstance3D
	for child in node.get_children():
		var found := _find_first_mesh(child)
		if found != null:
			return found
	return null
