extends CanvasLayer
class_name RoadOfPersiaMenu

const MODEL_LOADER = preload("res://scripts/runtime_model_loader.gd")
var game: Node
var player: PlayerCar
var rig: Node3D
var camera: Camera3D
var sun: DirectionalLight3D
var environment: Environment
var audio_manager: Node
var day_cycle := true
var gyro := false
var control_mode := "Touch"
var camera_mode := "Chase"
var weather := "Clear"
var config := ConfigFile.new()
var page: VBoxContainer
var garage_entries: Array[Dictionary] = []
var garage_index := 0
var garage_preview_model: Node3D
var garage_preview_root: Node3D
var garage_preview_viewport: SubViewport
var garage_status_label: Label
var garage_paint_index := 0
var garage_paint_colors: Array[Color] = [Color(0.72, 0.045, 0.025), Color(0.035, 0.12, 0.28), Color(0.72, 0.72, 0.68), Color(0.08, 0.085, 0.09), Color(0.68, 0.42, 0.06)]
var garage_paint_names: Array[String] = ["Racing Red", "Midnight Blue", "Pearl Silver", "Graphite", "Desert Gold"]
var garage_tuning := {"power": 100.0, "brakes": 100.0, "handling": 100.0, "top_speed": 100.0}
var intro_sequence_active := false
var intro_model: Node3D

func _ready() -> void:
	layer = 10
	config.load("user://road_of_persia.cfg")
	day_cycle=bool(config.get_value("world","day_cycle",true))
	gyro=bool(config.get_value("controls","gyro",false))
	control_mode=str(config.get_value("controls","mode","Touch"))
	camera_mode=str(config.get_value("camera","mode","Chase"))
	weather=str(config.get_value("world","weather","Clear"))

func setup(g: Node,car: PlayerCar,camera_rig: Node3D,active_camera: Camera3D,light: DirectionalLight3D,env: Environment,audio: Node) -> void:
	game=g
	player=car
	rig=camera_rig
	camera=active_camera
	sun=light
	environment=env
	audio_manager=audio
	if player:
		player.set("gyro_enabled",gyro)
		player.set("gyro_sensitivity",float(config.get_value("controls","sensitivity",55.0))/100.0)
		player.set("steering_mode",control_mode)
	if game:
		game.set("day_cycle_enabled",day_cycle)
	_apply_camera()
	_apply_weather()
	_apply_audio()
	_build_intro_sequence()

func _process(delta: float) -> void:
	if visible and is_instance_valid(garage_preview_model):
		garage_preview_model.rotate_y(delta * 0.42)

func _clear() -> void:
	intro_sequence_active = false
	for child in get_children():
		remove_child(child)
		child.queue_free()

func _backdrop() -> void:
	var bg := ColorRect.new()
	bg.color=Color(0.012,0.025,0.045,0.95)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

func _build_intro_sequence() -> void:
	_clear()
	intro_sequence_active = true
	_backdrop()
	var viewport_container := SubViewportContainer.new()
	viewport_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport_container.stretch = true
	add_child(viewport_container)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_container.add_child(viewport)

	var world := Node3D.new()
	viewport.add_child(world)
	var world_environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.12, 0.16, 0.23)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.82, 0.86, 0.96)
	env.ambient_light_energy = 1.6
	env.fog_enabled = true
	env.fog_density = 0.008
	env.fog_light_color = Color(0.48, 0.39, 0.34)
	world_environment.environment = env
	world.add_child(world_environment)

	var road := MeshInstance3D.new()
	var road_mesh := BoxMesh.new()
	road_mesh.size = Vector3(15.0, 0.24, 110.0)
	road.mesh = road_mesh
	road.position = Vector3(0.0, -0.13, -36.0)
	var road_material := StandardMaterial3D.new()
	road_material.albedo_color = Color(0.055, 0.065, 0.078)
	road_material.roughness = 0.94
	road.material_override = road_material
	world.add_child(road)
	for lane_x in [-2.5, 2.5]:
		for z in range(-82, 12, 12):
			var stripe := MeshInstance3D.new()
			var stripe_mesh := BoxMesh.new()
			stripe_mesh.size = Vector3(0.13, 0.025, 5.0)
			stripe.mesh = stripe_mesh
			stripe.position = Vector3(lane_x, 0.01, float(z))
			var stripe_mat := StandardMaterial3D.new()
			stripe_mat.albedo_color = Color(0.92, 0.88, 0.76)
			stripe.material_override = stripe_mat
			world.add_child(stripe)

	for side in [-1.0, 1.0]:
		for i in range(5):
			var z := -float(i) * 19.0 - 12.0
			var building := MeshInstance3D.new()
			var building_mesh := BoxMesh.new()
			building_mesh.size = Vector3(10.0 + float(i % 2) * 2.0, 13.0 + float(i % 3) * 3.0, 13.0)
			building.mesh = building_mesh
			building.position = Vector3(side * 12.5, building_mesh.size.y * 0.5 - 0.1, z)
			var facade := StandardMaterial3D.new()
			facade.albedo_color = [Color(0.42,0.43,0.44),Color(0.53,0.46,0.38),Color(0.35,0.40,0.45)][i % 3]
			facade.roughness = 0.9
			building.material_override = facade
			world.add_child(building)
			for floor_index in range(3):
				for window_index in range(2):
					var window := MeshInstance3D.new()
					var window_mesh := BoxMesh.new()
					window_mesh.size = Vector3(1.5, 1.2, 0.08)
					window.mesh = window_mesh
					window.position = building.position + Vector3(-2.2 + float(window_index) * 4.4, -4.0 + float(floor_index) * 3.0, 6.56)
					var glass := StandardMaterial3D.new()
					glass.albedo_color = Color(0.055,0.12,0.17)
					glass.metallic = 0.25
					glass.roughness = 0.22
					window.material_override = glass
					world.add_child(window)

	var mountain_material := StandardMaterial3D.new()
	mountain_material.albedo_color = Color(0.22, 0.25, 0.30)
	mountain_material.roughness = 1.0
	for i in range(7):
		var mountain := MeshInstance3D.new()
		var mountain_mesh := SphereMesh.new()
		mountain_mesh.radius = 1.0
		mountain_mesh.height = 1.8
		mountain.mesh = mountain_mesh
		mountain.scale = Vector3(12.0 + float(i % 3) * 5.0, 9.0 + float(i % 2) * 4.0, 5.0)
		mountain.position = Vector3(-42.0 + float(i) * 14.0, 3.5, -104.0 - float(i % 2) * 4.0)
		mountain.material_override = mountain_material
		world.add_child(mountain)

	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 2.5, 8.5)
	camera.fov = 48.0
	camera.current = true
	camera.look_at(Vector3(0.0, 0.9, -7.0), Vector3.UP)
	world.add_child(camera)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-28.0, -24.0, 0.0)
	sun.light_energy = 2.7
	sun.light_color = Color(1.0, 0.79, 0.62)
	sun.shadow_enabled = true
	world.add_child(sun)
	var fill := OmniLight3D.new()
	fill.position = Vector3(-4.0, 4.0, 5.0)
	fill.light_energy = 2.2
	fill.omni_range = 24.0
	fill.light_color = Color(0.55, 0.68, 1.0)
	world.add_child(fill)

	var source := "res:// یوز اسپرت .glb"
	if not FileAccess.file_exists(source):
		source = "res://yuz.js"
	intro_model = MODEL_LOADER.load_module_model(source, "intro_yuz")
	if intro_model != null:
		MODEL_LOADER.repair_missing_materials(intro_model)
		MODEL_LOADER.fit_model_to_length(intro_model, 4.8)
		intro_model.position = Vector3(0.0, 0.02, 0.0)
		world.add_child(intro_model)

	var shade := ColorRect.new()
	shade.color = Color(0.01, 0.02, 0.035, 0.28)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var studio := Label.new()
	studio.text = "R-YUZ.game"
	studio.position = Vector2(34, 28)
	studio.add_theme_font_size_override("font_size", 30)
	add_child(studio)
	var title := Label.new()
	title.text = "ROAD OF PERSIA"
	title.anchor_left = 0.0
	title.anchor_right = 1.0
	title.anchor_top = 0.72
	title.anchor_bottom = 0.72
	title.offset_left = 20
	title.offset_right = -20
	title.offset_top = -18
	title.offset_bottom = 50
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	add_child(title)
	var subtitle := Label.new()
	subtitle.text = "TEHRAN  →  ALBORZ     •     THE ROAD IS YOURS"
	subtitle.anchor_left = 0.0
	subtitle.anchor_right = 1.0
	subtitle.anchor_top = 0.82
	subtitle.anchor_bottom = 0.82
	subtitle.offset_left = 20
	subtitle.offset_right = -20
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 22)
	add_child(subtitle)

	var camera_tween := create_tween()
	camera_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	camera_tween.tween_property(camera, "position", Vector3(2.2, 1.9, 5.2), 2.2)
	camera_tween.tween_property(camera, "position", Vector3(-1.7, 2.1, 4.4), 2.0)
	await get_tree().create_timer(4.5).timeout
	if intro_sequence_active and is_inside_tree():
		_build_main_menu()

func _build_main_menu() -> void:
	_clear()
	_backdrop()
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 20)
	margin.add_child(split)

	var menu_panel := PanelContainer.new()
	menu_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	menu_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	menu_panel.size_flags_stretch_ratio = 0.92
	split.add_child(menu_panel)
	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 12)
	menu_panel.add_child(stack)
	var studio := Label.new()
	studio.text = "R-YUZ.game"
	studio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	studio.add_theme_font_size_override("font_size", 22)
	stack.add_child(studio)
	var title := Label.new()
	title.text = "ROAD OF PERSIA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 40)
	stack.add_child(title)
	var sub := Label.new()
	sub.text = "THE PULSE OF THE ASPHALT  •  SEASON 1"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 18)
	stack.add_child(sub)
	_button(stack, "شروع مسابقه  /  START RACE", _start)
	_button(stack, "گاراژ و انتخاب خودرو  /  GARAGE", _garage)
	_button(stack, "نقشه و داستان  /  STORY MAP", _story)
	_button(stack, "تنظیمات  /  SETTINGS", _settings)
	_button(stack, "راهنمای بازی  /  GAME GUIDE", _guide)
	_button(stack, "خروج از نسخه آزمایشی", func(): get_tree().quit())

	var hero_panel := PanelContainer.new()
	hero_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hero_panel.size_flags_stretch_ratio = 1.08
	split.add_child(hero_panel)
	var hero_stack := VBoxContainer.new()
	hero_panel.add_child(hero_stack)
	var hero_title := Label.new()
	hero_title.text = "TEHRAN  →  ALBORZ"
	hero_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hero_title.add_theme_font_size_override("font_size", 26)
	hero_stack.add_child(hero_title)
	var hero_view := SubViewportContainer.new()
	hero_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hero_view.stretch = true
	hero_stack.add_child(hero_view)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(960, 720)
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	hero_view.add_child(viewport)
	var preview_world := Node3D.new()
	viewport.add_child(preview_world)
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.035, 0.055, 0.085)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.78, 0.83, 0.94)
	env.ambient_light_energy = 1.7
	world_env.environment = env
	preview_world.add_child(world_env)
	var preview_camera := Camera3D.new()
	preview_camera.position = Vector3(0, 2.0, 7.0)
	preview_camera.current = true
	preview_camera.fov = 43.0
	preview_camera.look_at(Vector3(0, 0.78, 0), Vector3.UP)
	preview_world.add_child(preview_camera)
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-42, -28, 0)
	key_light.light_energy = 2.5
	key_light.shadow_enabled = false
	preview_world.add_child(key_light)
	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(-3.0, 3.0, 3.0)
	fill_light.light_energy = 2.1
	fill_light.omni_range = 14.0
	fill_light.light_color = Color(0.45, 0.65, 1.0)
	preview_world.add_child(fill_light)
	var floor := MeshInstance3D.new()
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(16, 16)
	floor.mesh = floor_mesh
	floor.position.y = -0.04
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.09, 0.11, 0.14)
	floor_material.roughness = 0.32
	floor.material_override = floor_material
	preview_world.add_child(floor)
	var hero_model := MODEL_LOADER.load_module_model("res:// یوز اسپرت .glb", "menu_hero_yuz")
	if hero_model:
		MODEL_LOADER.repair_missing_materials(hero_model)
		MODEL_LOADER.fit_model_to_length(hero_model, 5.0)
		preview_world.add_child(hero_model)
	var caption := Label.new()
	caption.text = "OPEN ROADS  •  REAL CARS  •  PERSIAN LANDSCAPES"
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size", 19)
	hero_stack.add_child(caption)

func _page(title_text: String) -> VBoxContainer:
	_clear()
	_backdrop()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size=Vector2(minf(700.0, get_viewport().get_visible_rect().size.x * 0.94),0)
	center.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size=Vector2(minf(700.0, get_viewport().get_visible_rect().size.x * 0.94), minf(680.0, get_viewport().get_visible_rect().size.y * 0.82))
	panel.add_child(scroll)
	page=VBoxContainer.new()
	page.add_theme_constant_override("separation",9)
	scroll.add_child(page)
	var header := HBoxContainer.new()
	page.add_child(header)
	var title := Label.new()
	title.text=title_text
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size",27)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	_button(header, "منوی اصلی", _build_main_menu)
	return page

func _button(parent: Node,label: String,action: Callable) -> void:
	var b := Button.new()
	b.text=label
	b.custom_minimum_size=Vector2(0,64)
	b.add_theme_font_size_override("font_size", 22)
	b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	b.pressed.connect(action)
	parent.add_child(b)

func _option(parent: Node,label: String,choices: Array,selected: String,callback: Callable) -> void:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var l := Label.new()
	l.text=label
	l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var o := OptionButton.new()
	for choice in choices:
		o.add_item(str(choice))
	o.select(maxi(0,choices.find(selected)))
	o.item_selected.connect(_on_option_selected.bind(o, callback))
	row.add_child(o)

func _on_option_selected(index: int, option: OptionButton, callback: Callable) -> void:
	callback.call(option.get_item_text(index))

func _slider(parent: Node,label: String,initial: float,callback: Callable) -> void:
	var l := Label.new()
	l.text=label
	parent.add_child(l)
	var s := HSlider.new()
	s.min_value=0
	s.max_value=100
	s.value=initial
	s.custom_minimum_size=Vector2(0,28)
	s.value_changed.connect(callback)
	parent.add_child(s)

func _settings() -> void:
	var root := _page("SETTINGS / تنظیمات")
	_option(root,"Control scheme",["Touch","Tilt / Gyroscope","Steering wheel","Hybrid"],control_mode,func(v: String):
		control_mode=v
		gyro=v=="Tilt / Gyroscope" or v=="Hybrid"
		if player:
			player.set("gyro_enabled",gyro)
			player.set("steering_mode",control_mode)
		_save())
	_option(root,"Camera view",["Chase","Close chase","Hood","Cockpit"],camera_mode,func(v: String):
		camera_mode=v
		_apply_camera()
		_save())
	_slider(root,"Steering sensitivity",float(config.get_value("controls","sensitivity",55.0)),func(v: float):
		config.set_value("controls","sensitivity",v)
		if player: player.set("gyro_sensitivity",v/100.0)
		_save())
	_slider(root,"Master volume",float(config.get_value("audio","master",80.0)),func(v: float):
		_volume("Master",v)
		config.set_value("audio","master",v)
		_save())
	_slider(root,"Music volume",float(config.get_value("audio","music",65.0)),func(v: float):
		_volume("Music",v)
		config.set_value("audio","music",v)
		_save())
	_slider(root,"Engine / SFX volume",float(config.get_value("audio","sfx",85.0)),func(v: float):
		_volume("SFX",v)
		config.set_value("audio","sfx",v)
		_save())
	_option(root,"Weather / آب‌وهوا",["Clear","Cloudy","Fog"],weather,func(v: String):
		weather=v
		_apply_weather()
		_save())
	var day := CheckButton.new()
	day.text="Dynamic day / night cycle"
	day.button_pressed=day_cycle
	day.toggled.connect(func(v: bool):
		day_cycle=v
		if game: game.set("day_cycle_enabled",v)
		_save())
	root.add_child(day)
	_button(root,"BACK TO MAIN MENU",_build_main_menu)
	_apply_audio()

func _garage() -> void:
	_load_vehicle_manifest()
	var root := _page("VEHICLE COLLECTION / فهرست خودروها")
	var intro := Label.new()
	intro.text = "انتخاب خودرو بر اساس کلاس و مشخصات | برای مشاهده مدل سه‌بعدی، کارت خودرو را لمس کن"
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.add_theme_font_size_override("font_size", 20)
	root.add_child(intro)
	if garage_entries.is_empty():
		var empty := Label.new()
		empty.text = "هیچ مدل سه‌بعدی قابل بارگذاری پیدا نشد. فایل‌های GLB را بررسی کن."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		root.add_child(empty)
		_button(root, "بازگشت به منوی اصلی", _build_main_menu)
		return
	var grid := GridContainer.new()
	grid.columns = 2 if get_viewport().get_visible_rect().size.x < 1250.0 else 4
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	root.add_child(grid)
	for i in range(garage_entries.size()):
		var item: Dictionary = garage_entries[i]
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(230, 270)
		grid.add_child(card)
		var stack := VBoxContainer.new()
		stack.add_theme_constant_override("separation", 7)
		card.add_child(stack)
		_add_vehicle_thumbnail(stack, item, i)
		var name_label := Label.new()
		name_label.text = str(item.get("name", "VEHICLE"))
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.add_theme_font_size_override("font_size", 24)
		stack.add_child(name_label)
		var class_label := Label.new()
		class_label.text = "CLASS  •  " + str(item.get("class", "Unclassified"))
		class_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		class_label.add_theme_font_size_override("font_size", 18)
		stack.add_child(class_label)
		var specs := Label.new()
		specs.text = "%s hp  |  %s km/h\n0–100: %s s  |  %s kg" % [str(item.get("horsepower", "—")), str(item.get("max_speed_kmh", "—")), str(item.get("acceleration_0_100", "—")), str(item.get("weight_kg", "—"))]
		specs.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		specs.add_theme_font_size_override("font_size", 17)
		specs.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		stack.add_child(specs)
		_button(stack, "نمایش در گاراژ سه‌بعدی", _open_vehicle_showroom.bind(i))
	_button(root, "بازگشت به منوی اصلی", _build_main_menu)

func _add_vehicle_thumbnail(parent: Node, item: Dictionary, index: int) -> void:
	var container := SubViewportContainer.new()
	container.custom_minimum_size = Vector2(0, 148)
	container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	container.stretch = true
	parent.add_child(container)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(480, 270)
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	container.add_child(viewport)

	var world := Node3D.new()
	viewport.add_child(world)
	var world_environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.035, 0.05, 0.075)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.86, 0.89, 1.0)
	env.ambient_light_energy = 2.2
	world_environment.environment = env
	world.add_child(world_environment)

	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 1.15, 4.0)
	camera.fov = 48.0
	camera.current = true
	camera.look_at(Vector3(0.0, 0.55, 0.0), Vector3.UP)
	world.add_child(camera)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-42.0, -28.0, 0.0)
	key.light_energy = 3.4
	key.shadow_enabled = true
	world.add_child(key)
	var fill := OmniLight3D.new()
	fill.position = Vector3(-2.2, 2.6, 2.8)
	fill.light_energy = 2.8
	fill.omni_range = 9.0
	fill.light_color = Color(0.62, 0.76, 1.0)
	world.add_child(fill)

	var floor := MeshInstance3D.new()
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(10.0, 10.0)
	floor.mesh = floor_mesh
	floor.position.y = -0.025
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.09, 0.11, 0.14)
	floor_material.roughness = 0.38
	floor.material_override = floor_material
	world.add_child(floor)

	var path := str(item.get("source", ""))
	var model := MODEL_LOADER.load_module_model(path, "catalogue_%02d" % index)
	if model == null:
		var backup := str(item.get("backup", ""))
		if backup != "" and FileAccess.file_exists(backup):
			model = MODEL_LOADER.load_module_model(backup, "catalogue_backup_%02d" % index)
	if model != null:
		MODEL_LOADER.repair_missing_materials(model)
		MODEL_LOADER.fit_model_to_length(model, 2.65)
		model.position.y += 0.02
		world.add_child(model)
	else:
		var missing := Label3D.new()
		missing.text = "MODEL UNAVAILABLE"
		missing.position = Vector3(-0.8, 0.6, 0.0)
		world.add_child(missing)

func _open_vehicle_showroom(index: int) -> void:
	garage_index = clampi(index, 0, maxi(0, garage_entries.size() - 1))
	_showroom()

func _showroom() -> void:
	_clear()
	_backdrop()
	var frame := MarginContainer.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.add_theme_constant_override("margin_left", 22)
	frame.add_theme_constant_override("margin_right", 22)
	frame.add_theme_constant_override("margin_top", 16)
	frame.add_theme_constant_override("margin_bottom", 16)
	add_child(frame)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	frame.add_child(layout)
	var header := HBoxContainer.new()
	layout.add_child(header)
	var title := Label.new()
	title.text = "3D SHOWROOM  /  گاراژ و شخصی‌سازی"
	title.add_theme_font_size_override("font_size", 30)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	_button(header, "بازگشت به خودروها", _garage)
	_button(header, "منوی اصلی", _build_main_menu)

	var is_mobile_layout := OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios") or get_viewport().get_visible_rect().size.x < 900.0
	var split: BoxContainer = VBoxContainer.new() if is_mobile_layout else HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 16)
	layout.add_child(split)

	var display_panel := PanelContainer.new()
	display_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	display_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	display_panel.size_flags_stretch_ratio = 2.15
	split.add_child(display_panel)
	var display_stack := VBoxContainer.new()
	display_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	display_panel.add_child(display_stack)

	var showroom_title := Label.new()
	var selected_item: Dictionary = garage_entries[garage_index]
	showroom_title.text = "%s  |  %s" % [str(selected_item.get("name", "VEHICLE")), str(selected_item.get("class", "Vehicle"))]
	showroom_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	showroom_title.add_theme_font_size_override("font_size", 25)
	display_stack.add_child(showroom_title)

	var viewport_container := SubViewportContainer.new()
	viewport_container.custom_minimum_size = Vector2(0, 340 if is_mobile_layout else 560)
	viewport_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	viewport_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	viewport_container.stretch = true
	viewport_container.mouse_filter = Control.MOUSE_FILTER_STOP
	viewport_container.gui_input.connect(_on_showroom_drag)
	display_stack.add_child(viewport_container)

	garage_preview_viewport = SubViewport.new()
	garage_preview_viewport.size = Vector2i(1280, 800)
	garage_preview_viewport.own_world_3d = true
	garage_preview_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_container.add_child(garage_preview_viewport)

	var preview_world := Node3D.new()
	garage_preview_viewport.add_child(preview_world)
	var preview_environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.045, 0.065, 0.09)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.82, 0.87, 1.0)
	env.ambient_light_energy = 2.8
	env.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	preview_environment.environment = env
	preview_world.add_child(preview_environment)
	_build_detailed_garage(preview_world)

	var preview_camera := Camera3D.new()
	preview_camera.position = Vector3(0, 1.85, 4.9)
	preview_camera.current = true
	preview_camera.fov = 38.0
	preview_camera.look_at(Vector3(0, 0.9, 0), Vector3.UP)
	preview_world.add_child(preview_camera)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-48, -32, 0)
	key_light.light_energy = 3.6
	key_light.light_color = Color(1.0, 0.91, 0.78)
	key_light.shadow_enabled = true
	preview_world.add_child(key_light)
	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(-3.5, 3.2, 3.5)
	fill_light.light_color = Color(0.48, 0.68, 1.0)
	fill_light.light_energy = 3.0
	fill_light.omni_range = 14.0
	preview_world.add_child(fill_light)
	var rim_light := OmniLight3D.new()
	rim_light.position = Vector3(3.0, 2.6, -3.0)
	rim_light.light_color = Color(1.0, 0.55, 0.28)
	rim_light.light_energy = 2.0
	rim_light.omni_range = 12.0
	preview_world.add_child(rim_light)

	var floor := MeshInstance3D.new()
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(18, 18)
	floor.mesh = floor_mesh
	floor.position.y = -0.05
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.10, 0.12, 0.15)
	floor_mat.roughness = 0.28
	floor_mat.metallic = 0.32
	floor.material_override = floor_mat
	preview_world.add_child(floor)

	garage_preview_root = Node3D.new()
	preview_world.add_child(garage_preview_root)
	garage_status_label = Label.new()
	garage_status_label.text = "در حال بارگذاری مدل..."
	garage_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	garage_status_label.add_theme_font_size_override("font_size", 19)
	display_stack.add_child(garage_status_label)
	_load_garage_preview()

	var info_panel := PanelContainer.new()
	info_panel.custom_minimum_size = Vector2(0, 0) if is_mobile_layout else Vector2(390, 0)
	info_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_child(info_panel)
	var info_scroll := ScrollContainer.new()
	info_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_panel.add_child(info_scroll)
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 10)
	info_scroll.add_child(info)

	var spec_title := Label.new()
	spec_title.text = "مشخصات خودرو"
	spec_title.add_theme_font_size_override("font_size", 25)
	info.add_child(spec_title)
	var specs := Label.new()
	specs.text = "کلاس: %s\nقدرت: %s hp\nحداکثر سرعت: %s km/h\nشتاب ۰ تا ۱۰۰: %s ثانیه\nوزن: %s kg\nانتقال نیرو: %s" % [
		str(selected_item.get("class", "—")), str(selected_item.get("horsepower", "—")),
		str(selected_item.get("max_speed_kmh", "—")), str(selected_item.get("acceleration_0_100", "—")),
		str(selected_item.get("weight_kg", "—")), str(selected_item.get("drivetrain", "—"))
	]
	specs.add_theme_font_size_override("font_size", 20)
	specs.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(specs)

	var paint_title := Label.new()
	paint_title.text = "رنگ بدنه"
	paint_title.add_theme_font_size_override("font_size", 22)
	info.add_child(paint_title)
	for i in range(garage_paint_colors.size()):
		_button(info, garage_paint_names[i], _set_garage_paint.bind(i))

	var tune_title := Label.new()
	tune_title.text = "تیونینگ عملکردی"
	tune_title.add_theme_font_size_override("font_size", 23)
	info.add_child(tune_title)
	_add_tuning_slider(info, "قدرت موتور", "power")
	_add_tuning_slider(info, "قدرت ترمز", "brakes")
	_add_tuning_slider(info, "فرمان‌پذیری", "handling")
	_add_tuning_slider(info, "حداکثر سرعت", "top_speed")

	var actions: BoxContainer = HBoxContainer.new() if not is_mobile_layout else VBoxContainer.new()
	layout.add_child(actions)
	_button(actions, "خودروی قبلی", func(): _step_garage(-1))
	_button(actions, "خودروی بعدی", func(): _step_garage(1))
	_button(actions, "انتخاب برای رانندگی", _select_garage_vehicle)


func _build_detailed_garage(world: Node3D) -> void:
	var interior := Node3D.new()
	interior.name = "GarageInterior"
	world.add_child(interior)

	# Polished concrete floor with contrasting service-bay markings.
	_garage_box(interior, "GarageFloor", Vector3(0, -0.16, 0), Vector3(28, 0.28, 25), Color(0.12, 0.14, 0.17), 0.42, 0.18)
	for x in [-10.0, -8.0, 8.0, 10.0]:
		_garage_box(interior, "FloorBayLine", Vector3(x, -0.012, 0), Vector3(0.055, 0.018, 18), Color(0.78, 0.57, 0.22), 0.72)
	for z in [-8.0, 8.0]:
		_garage_box(interior, "FloorGuideLine", Vector3(0, -0.01, z), Vector3(18, 0.018, 0.055), Color(0.44, 0.53, 0.62), 0.72)

	# Raised circular vehicle presentation turntable and metallic trim.
	var plinth := MeshInstance3D.new()
	plinth.name = "VehicleDisplayPlatform"
	var plinth_mesh := CylinderMesh.new()
	plinth_mesh.top_radius = 5.0
	plinth_mesh.bottom_radius = 5.0
	plinth_mesh.height = 0.22
	plinth.mesh = plinth_mesh
	plinth.position = Vector3(0, 0.02, 0)
	var plinth_mat := StandardMaterial3D.new()
	plinth_mat.albedo_color = Color(0.20, 0.23, 0.27)
	plinth_mat.metallic = 0.52
	plinth_mat.roughness = 0.27
	plinth.material_override = plinth_mat
	interior.add_child(plinth)
	var rim := MeshInstance3D.new()
	rim.name = "PlatformMetalRim"
	var rim_mesh := TorusMesh.new()
	rim_mesh.inner_radius = 4.91
	rim_mesh.outer_radius = 5.02
	rim.mesh = rim_mesh
	rim.position.y = 0.145
	var rim_mat := StandardMaterial3D.new()
	rim_mat.albedo_color = Color(0.72, 0.49, 0.20)
	rim_mat.metallic = 0.82
	rim_mat.roughness = 0.22
	rim.material_override = rim_mat
	interior.add_child(rim)

	# Rear wall, side walls, upper fascia and structural columns.
	_garage_box(interior, "RearFeatureWall", Vector3(0, 4.0, -10.8), Vector3(25, 8, 0.42), Color(0.045, 0.065, 0.09), 0.48, 0.32)
	_garage_box(interior, "LeftGarageWall", Vector3(-13.0, 3.8, 0), Vector3(0.42, 7.6, 22), Color(0.085, 0.105, 0.13), 0.58)
	_garage_box(interior, "RightGarageWall", Vector3(13.0, 3.8, 0), Vector3(0.42, 7.6, 22), Color(0.085, 0.105, 0.13), 0.58)
	_garage_box(interior, "CeilingStructure", Vector3(0, 8.0, -0.5), Vector3(26, 0.35, 22), Color(0.055, 0.07, 0.09), 0.62, 0.25)
	for x in [-11.8, 11.8]:
		for z in [-8.5, 0.0, 8.5]:
			_garage_box(interior, "SteelSupportColumn", Vector3(x, 3.8, z), Vector3(0.32, 7.6, 0.32), Color(0.22, 0.26, 0.30), 0.78, 0.3)

	# Backlit brand wall and large readable studio/game signage.
	_garage_box(interior, "BrandSignPanel", Vector3(0, 5.65, -10.53), Vector3(9.4, 2.4, 0.16), Color(0.018, 0.028, 0.045), 0.55, 0.22)
	var brand := Label3D.new()
	brand.name = "GarageBrandSign"
	brand.text = "R-YUZ.GAME"
	brand.position = Vector3(0, 6.05, -10.39)
	brand.font_size = 72
	brand.modulate = Color(0.92, 0.72, 0.40)
	brand.outline_size = 10
	brand.outline_modulate = Color(0.015, 0.025, 0.04)
	interior.add_child(brand)
	var subtitle := Label3D.new()
	subtitle.name = "GarageGameSign"
	subtitle.text = "ROAD OF PERSIA  •  PERFORMANCE DIVISION"
	subtitle.position = Vector3(0, 4.95, -10.38)
	subtitle.font_size = 25
	subtitle.modulate = Color(0.68, 0.79, 0.91)
	interior.add_child(subtitle)

	# Glass observation panels and vertical illuminated wall accents.
	for side in [-1.0, 1.0]:
		for z in [-6.0, -2.0, 2.0, 6.0]:
			_garage_box(interior, "WallGlassPanel", Vector3(side * 12.76, 4.2, z), Vector3(0.035, 3.4, 2.8), Color(0.10, 0.23, 0.31, 0.48), 0.38, 0.55)
			_garage_box(interior, "WallLightStrip", Vector3(side * 12.72, 6.25, z), Vector3(0.07, 0.06, 2.8), Color(0.30, 0.68, 0.95), 0.28, 0.0, true)

	# Ceiling light rails and soft showroom fill lights.
	for x in [-7.0, -3.5, 0.0, 3.5, 7.0]:
		_garage_box(interior, "CeilingLightRail", Vector3(x, 7.72, -0.4), Vector3(0.16, 0.08, 15.0), Color(0.52, 0.66, 0.82), 0.25, 0.0, true)
		var light := OmniLight3D.new()
		light.name = "ShowroomCeilingLight"
		light.position = Vector3(x, 7.1, 0.0)
		light.light_color = Color(0.78, 0.86, 1.0)
		light.light_energy = 1.15
		light.omni_range = 13.0
		light.shadow_enabled = false
		interior.add_child(light)

	# Workshop equipment: service cabinets, work benches, tool boards and tyres.
	for side in [-1.0, 1.0]:
		_garage_box(interior, "ServiceCabinet", Vector3(side * 9.4, 1.15, -6.8), Vector3(2.4, 2.3, 0.9), Color(0.12, 0.16, 0.20), 0.7, 0.3)
		_garage_box(interior, "Workbench", Vector3(side * 9.4, 1.25, 5.8), Vector3(3.2, 1.2, 1.0), Color(0.20, 0.23, 0.25), 0.66, 0.3)
		_garage_box(interior, "ToolBoard", Vector3(side * 9.4, 3.0, 6.25), Vector3(3.0, 2.0, 0.12), Color(0.055, 0.075, 0.09), 0.72)
		for wheel_index in range(3):
			var tyre := MeshInstance3D.new()
			tyre.name = "WorkshopTyre"
			var tyre_mesh := TorusMesh.new()
			tyre_mesh.inner_radius = 0.27
			tyre_mesh.outer_radius = 0.43
			tyre.mesh = tyre_mesh
			tyre.position = Vector3(side * 10.8, 0.48 + float(wheel_index) * 0.78, 4.0)
			tyre.rotation_degrees.x = 90
			var tyre_mat := StandardMaterial3D.new()
			tyre_mat.albedo_color = Color(0.035, 0.04, 0.045)
			tyre_mat.roughness = 0.94
			tyre.material_override = tyre_mat
			interior.add_child(tyre)

	# Direction arrows and safety markings around the display bay.
	for side in [-1.0, 1.0]:
		_garage_box(interior, "SafetyStripe", Vector3(side * 6.0, 0.012, 0), Vector3(0.12, 0.02, 14), Color(0.92, 0.63, 0.16), 0.78)
		_garage_box(interior, "DisplayFloorAccent", Vector3(side * 5.55, 0.018, 0), Vector3(0.035, 0.02, 13), Color(0.42, 0.61, 0.78), 0.45, 0.0, true)

func _garage_box(parent: Node3D, node_name: String, position_3d: Vector3, dimensions: Vector3, color: Color, roughness: float = 0.55, metallic: float = 0.0, emissive: bool = false) -> MeshInstance3D:
	var mesh_node := MeshInstance3D.new()
	mesh_node.name = node_name
	var box_mesh := BoxMesh.new()
	box_mesh.size = dimensions
	mesh_node.mesh = box_mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	if emissive:
		material.emission_enabled = true
		material.emission = color
	mesh_node.material_override = material
	mesh_node.position = position_3d
	parent.add_child(mesh_node)
	return mesh_node

func _on_showroom_drag(event: InputEvent) -> void:
	if not is_instance_valid(garage_preview_model):
		return
	if event is InputEventScreenDrag:
		garage_preview_model.rotate_y(-event.relative.x * 0.008)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		garage_preview_model.rotate_y(-event.relative.x * 0.008)

func _load_vehicle_manifest() -> void:
	if not garage_entries.is_empty():
		return
	var seen_sources: Dictionary = {}
	var manifest_path := "res://assets/vehicles/vehicle_manifest.json"
	if FileAccess.file_exists(manifest_path):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
		if parsed is Dictionary:
			for raw_item in parsed.get("models", []):
				if not raw_item is Dictionary:
					continue
				var item: Dictionary = raw_item.duplicate(true)
				var source := str(item.get("source", ""))
				var backup := str(item.get("backup", ""))
				# Never show a catalogue entry whose model file is not actually in this build.
				if source == "" or not FileAccess.file_exists(source):
					if backup != "" and FileAccess.file_exists(backup):
						source = backup
					else:
						continue
				if seen_sources.has(source):
					continue
				item["source"] = source
				garage_entries.append(item)
				seen_sources[source] = true

	# Recover additional models placed in the project root, including JS wrappers
	# that contain an embedded GLB payload.
	var dir := DirAccess.open("res://")
	if dir:
		dir.list_dir_begin()
		var filename := dir.get_next()
		while filename != "":
			var lower := filename.to_lower()
			var supported := lower.ends_with(".glb") or lower.ends_with(".gltf")
			if not dir.current_is_dir() and supported:
				var source_path := "res://" + filename
				if not seen_sources.has(source_path):
					var clean_name := filename.get_basename().strip_edges()
					garage_entries.append({
						"id": filename.get_basename(),
						"name": clean_name,
						"class": "Unclassified",
						"source": source_path
					})
					seen_sources[source_path] = true
			filename = dir.get_next()
		dir.list_dir_end()

	garage_entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("name", "")).to_lower() < str(b.get("name", "")).to_lower()
	)
func _step_garage(direction: int) -> void:
	if garage_entries.is_empty():
		return
	garage_index = posmod(garage_index + direction, garage_entries.size())
	_showroom()

func _add_tuning_slider(parent: Node, title: String, key: String) -> void:
	var label := Label.new()
	label.text = title + " / " + str(int(garage_tuning[key])) + "%"
	parent.add_child(label)
	var slider := HSlider.new()
	slider.min_value = 75
	slider.max_value = 150
	slider.step = 1
	slider.value = float(garage_tuning[key])
	slider.custom_minimum_size = Vector2(0, 34)
	slider.value_changed.connect(func(value: float):
		garage_tuning[key] = value
		label.text = title + " / " + str(int(value)) + "%"
		_apply_garage_tuning()
	)
	parent.add_child(slider)

func _apply_garage_tuning() -> void:
	if player:
		player.apply_tuning(float(garage_tuning["power"]) / 100.0, float(garage_tuning["brakes"]) / 100.0, float(garage_tuning["handling"]) / 100.0, float(garage_tuning["top_speed"]) / 100.0)

func _set_garage_paint(index: int) -> void:
	garage_paint_index = clampi(index, 0, garage_paint_colors.size() - 1)
	if is_instance_valid(garage_preview_model):
		_apply_preview_paint(garage_preview_model, garage_paint_colors[garage_paint_index])
	if player and not garage_entries.is_empty() and player.selected_model_path == str(garage_entries[garage_index].get("source", "")):
		player.apply_paint(garage_paint_colors[garage_paint_index])

func _apply_preview_paint(node: Node, color: Color) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		var node_name := node.name.to_lower()
		var protected_part := (
			"glass" in node_name or "window" in node_name or "wheel" in node_name
			or "tire" in node_name or "rubber" in node_name or "light" in node_name
			or "lamp" in node_name or "interior" in node_name or "seat" in node_name
			or "carbon" in node_name or "chrome" in node_name or "trim" in node_name
		)
		if not protected_part:
			if mesh_instance.mesh:
				for surface in range(mesh_instance.mesh.get_surface_count()):
					var source_material := mesh_instance.get_active_material(surface)
					if source_material is StandardMaterial3D:
						var material := (source_material as StandardMaterial3D).duplicate() as StandardMaterial3D
						material.albedo_color = color
						mesh_instance.set_surface_override_material(surface, material)
	for child in node.get_children():
		_apply_preview_paint(child, color)

func _strip_preview_brand_marks(root: Node) -> void:
	for child in root.get_children():
		var child_name := child.name.to_lower().replace("-", "_").replace(" ", "_")
		var is_brand_mark := (
			"logo" in child_name or "emblem" in child_name or "badge" in child_name
			or "brand_mark" in child_name or child_name == "r" or child_name == "rop_mark"
		)
		if is_brand_mark:
			child.queue_free()
		else:
			_strip_preview_brand_marks(child)

func _load_garage_preview() -> void:
	if garage_entries.is_empty() or not is_instance_valid(garage_preview_root):
		return
	if is_instance_valid(garage_preview_model):
		garage_preview_model.queue_free()
		garage_preview_model = null

	var item: Dictionary = garage_entries[garage_index]
	var path := str(item.get("source", ""))
	var model := MODEL_LOADER.load_module_model(path, "garage_" + str(item.get("id", garage_index)))
	if model == null:
		var backup := str(item.get("backup", ""))
		if backup != "" and FileAccess.file_exists(backup):
			model = MODEL_LOADER.load_module_model(backup, "garage_backup_" + str(garage_index))
	if model == null:
		garage_status_label.text = str(item.get("name", path)) + " — خطا در بارگذاری مدل؛ فایل و Import را بررسی کنید."
		return

	MODEL_LOADER.repair_missing_materials(model)
	MODEL_LOADER.fit_model_to_length(model, 5.0)
	model.position.y += 0.025
	_strip_preview_brand_marks(model)
	garage_preview_root.add_child(model)
	garage_preview_model = model
	_apply_preview_paint(model, garage_paint_colors[garage_paint_index])
	garage_status_label.text = "%s  |  %s  |  %d / %d" % [
		str(item.get("name", path)),
		str(item.get("class", "Vehicle")),
		garage_index + 1,
		garage_entries.size()
	]

func _select_garage_vehicle() -> void:
	if garage_entries.is_empty() or player == null:
		return
	var item: Dictionary = garage_entries[garage_index]
	var path := str(item.get("source", ""))
	var loaded := player.set_vehicle_model(path)
	if loaded:
		player.set_vehicle_specs(float(item.get("horsepower", 300)), float(item.get("weight_kg", 1500)), float(item.get("max_speed_kmh", 180)), float(item.get("acceleration_0_100", 7.5)))
	if not loaded:
		var backup := str(item.get("backup", ""))
		if backup != "":
			loaded = player.set_vehicle_model(backup)
	if loaded:
		player.apply_paint(garage_paint_colors[garage_paint_index])
		_apply_garage_tuning()
		_notice(str(item.get("name", "Vehicle")), "خودرو و تنظیمات انتخاب شدند.")
	else:
		_notice("خطای مدل", "این مدل بارگذاری نشد. پیام‌های Import و خطایابی Godot را بررسی کنید.")

func _story() -> void:
	var root := _page("SEASON 1 — THE BIRTH OF A DRIVER")
	var text_block := Label.new()
	text_block.text="فصل اول: تهران و البرز\n\nبازگشت راننده به تهران، ورود به رقابت‌های خیابانی، آشنایی با آریانا در گاراژ و کشف مسیرهای مخفی شبکه سایه. راننده مرموزی به نام شبح ردپاهایی به‌سوی جاده‌های البرز می‌گذارد.\n\nنقشه این نسخه، محیط آزمایشی تهران–البرز است؛ نقشه جغرافیایی کامل و مأموریت‌های داستانی در مراحل تولید بعدی تکمیل می‌شوند.\n\nمأموریت‌ها: بازگشت، اولین برخورد، گاراژ آریانا، رقابت مرکزی، رانندگی شبانه، مسیر شمالی، آزمون دریفت و تعقیب سایه."
	text_block.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	root.add_child(text_block)
	_button(root,"BACK TO MAIN MENU",_build_main_menu)

func _guide() -> void:
	var root := _page("GAME GUIDE")
	var guide := Label.new()
	guide.text="DESKTOP\nW / ↑ گاز\nS / ↓ ترمز و دنده عقب\nA / ← فرمان چپ\nD / → فرمان راست\nSPACE نیترو\nSHIFT ترمز دستی\nESC منو\n\nMOBILE\nفرمان چپ و راست در سمت چپ؛ گاز، ترمز و نیترو در سمت راست. ژیروسکوپ و زاویه دوربین از تنظیمات."
	guide.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	root.add_child(guide)
	_button(root,"BACK TO MAIN MENU",_build_main_menu)

func _apply_camera() -> void:
	if not rig or not camera:
		return
	match camera_mode:
		"Close chase":
			rig.position=Vector3(0,2.2,5.2)
			camera.position=Vector3(0,0.25,0)
			camera.rotation_degrees=Vector3(-8,0,0)
			camera.fov=76
		"Hood":
			rig.position=Vector3(0,1.25,0)
			camera.position=Vector3(0,0.05,-1.05)
			camera.rotation_degrees=Vector3(-2,0,0)
			camera.fov=78
		"Cockpit":
			rig.position=Vector3(0,1.0,0.25)
			camera.position=Vector3(0,0.1,-0.2)
			camera.rotation_degrees=Vector3.ZERO
			camera.fov=82
		_:
			rig.position=Vector3(0,3.5,8.5)
			camera.position=Vector3(0,0.4,0)
			camera.rotation_degrees=Vector3(-12,0,0)
			camera.fov=72

func _apply_weather() -> void:
	if not environment:
		return
	environment.fog_enabled=weather!="Clear"
	environment.fog_density=0.0028 if weather=="Fog" else 0.0013
	environment.ambient_light_energy=0.38 if weather=="Cloudy" else 0.68

func _volume(bus: String,value: float) -> void:
	var index := AudioServer.get_bus_index(bus)
	if index>=0:
		AudioServer.set_bus_volume_db(index,linear_to_db(maxf(value/100.0,0.001)))

func _apply_audio() -> void:
	_volume("Master",float(config.get_value("audio","master",80.0)))
	_volume("Music",float(config.get_value("audio","music",65.0)))
	_volume("SFX",float(config.get_value("audio","sfx",85.0)))

func _notice(title: String,message: String) -> void:
	var root := _page(title)
	var label := Label.new()
	label.text=message
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	root.add_child(label)
	_button(root,"BACK TO GARAGE",_garage)

func _start() -> void:
	_save()
	visible=false
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func _save() -> void:
	config.set_value("world","day_cycle",day_cycle)
	config.set_value("world","weather",weather)
	config.set_value("controls","gyro",gyro)
	config.set_value("controls","mode",control_mode)
	config.set_value("camera","mode",camera_mode)
	config.save("user://road_of_persia.cfg")
