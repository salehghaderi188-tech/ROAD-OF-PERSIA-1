extends CanvasLayer
class_name RoadOfPersiaMenu

const PLAYER_CAR = preload("res://scripts/player_car.gd")
const MODEL_LOADER = preload("res://scripts/runtime_model_loader.gd")
var game: Node
var player: PLAYER_CAR
var rig: Node3D
var camera: Camera3D
var sun: DirectionalLight3D
var environment: Environment
var audio_manager: Node
var race_events: Node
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
var garage_title_label: Label
var garage_paint_index := 0
var garage_paint_colors: Array[Color] = [Color(0.72, 0.045, 0.025), Color(0.035, 0.12, 0.28), Color(0.72, 0.72, 0.68), Color(0.08, 0.085, 0.09), Color(0.68, 0.42, 0.06)]
var garage_paint_names: Array[String] = ["Racing Red", "Midnight Blue", "Pearl Silver", "Graphite", "Desert Gold"]
var garage_tuning := {"power": 100.0, "brakes": 100.0, "handling": 100.0, "top_speed": 100.0}

func _ready() -> void:
	layer = 10
	config.load("user://road_of_persia.cfg")
	day_cycle=bool(config.get_value("world","day_cycle",true))
	gyro=bool(config.get_value("controls","gyro",false))
	control_mode=str(config.get_value("controls","mode","Touch"))
	camera_mode=str(config.get_value("camera","mode","Chase"))
	weather=str(config.get_value("world","weather","Clear"))

func setup(g: Node,car: PLAYER_CAR,camera_rig: Node3D,active_camera: Camera3D,light: DirectionalLight3D,env: Environment,audio: Node) -> void:
	game=g
	player=car
	rig=camera_rig
	camera=active_camera
	sun=light
	environment=env
	audio_manager=audio
	race_events = game.get_node_or_null("RaceEventManager") if game else null
	if player:
		player.set("gyro_enabled",gyro)
		player.set("gyro_sensitivity",float(config.get_value("controls","sensitivity",55.0))/100.0)
		player.set("steering_mode",control_mode)
	if game:
		game.set("day_cycle_enabled",day_cycle)
	_apply_camera()
	_apply_weather()
	_apply_audio()
	_build_main_menu()

func _process(delta: float) -> void:
	if visible and is_instance_valid(garage_preview_model):
		garage_preview_model.rotate_y(delta * 0.42)

func _clear() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

func _backdrop() -> void:
	var bg := ColorRect.new()
	bg.color=Color(0.012,0.025,0.045,0.95)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

func _build_main_menu() -> void:
	_clear()
	_backdrop()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size=Vector2(minf(560.0, get_viewport().get_visible_rect().size.x * 0.92),0)
	center.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",9)
	panel.add_child(stack)
	var title := Label.new()
	title.text="ROAD OF PERSIA"
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size",34)
	stack.add_child(title)
	var sub := Label.new()
	sub.text="THE PULSE OF THE ASPHALT  •  SEASON 1"
	sub.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(sub)
	_button(stack,"FREE DRIVE / رانندگی آزاد",_start)
	_button(stack,"RACE EVENTS / حالت‌های مسابقه",_events)
	_button(stack,"GARAGE / VEHICLE SELECT",_garage)
	_button(stack,"STORY MISSIONS / مأموریت‌ها",_story)
	_button(stack,"SETTINGS",_settings)
	_button(stack,"GAME GUIDE",_guide)
	_button(stack,"EXIT TEST",func(): get_tree().quit())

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
	var title := Label.new()
	title.text=title_text
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size",27)
	page.add_child(title)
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
	intro.text = "%d خودرو | نمایش تصویری، کلاس و مشخصات. برای چرخاندن و تیونینگ، گاراژ سه‌بعدی را باز کن." % garage_entries.size()
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(intro)
	if garage_entries.is_empty():
		var empty := Label.new()
		empty.text = "هیچ مدل GLB قابل بارگذاری پیدا نشد. مسیر فایل‌ها و گزارش Import را بررسی کن."
		root.add_child(empty)
	else:
		var grid := GridContainer.new()
		grid.name = "VehicleCardsGrid"
		grid.columns = 2
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_theme_constant_override("h_separation", 12)
		grid.add_theme_constant_override("v_separation", 12)
		root.add_child(grid)
		for i in range(garage_entries.size()):
			var item: Dictionary = garage_entries[i]
			var card := PanelContainer.new()
			card.custom_minimum_size = Vector2(280, 0)
			grid.add_child(card)
			var stack := VBoxContainer.new()
			stack.add_theme_constant_override("separation", 6)
			card.add_child(stack)
			_add_vehicle_thumbnail(stack, item, i)
			var name_label := Label.new()
			name_label.text = str(item.get("name", "VEHICLE"))
			name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			name_label.add_theme_font_size_override("font_size", 21)
			stack.add_child(name_label)
			var class_label := Label.new()
			class_label.text = "CLASS  •  " + str(item.get("class", "Unclassified"))
			class_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			stack.add_child(class_label)
			var specs := Label.new()
			specs.text = "%s hp  •  %s km/h  •  0–100 %s s\n%s kg  •  %s" % [str(item.get("horsepower", "—")), str(item.get("max_speed_kmh", "—")), str(item.get("acceleration_0_100", "—")), str(item.get("weight_kg", "—")), str(item.get("drivetrain", "—"))]
			specs.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			specs.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			stack.add_child(specs)
			_button(stack, "مشاهده و تیونینگ سه‌بعدی", _open_vehicle_showroom.bind(i))
	_button(root, "بازگشت به منوی اصلی", _build_main_menu)

func _add_vehicle_thumbnail(parent: Node, item: Dictionary, index: int) -> void:
	var container := SubViewportContainer.new()
	container.custom_minimum_size = Vector2(0, 142)
	container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	container.stretch = true
	parent.add_child(container)
	var viewport := SubViewport.new()
	viewport.name = "VehicleThumbnail_%02d" % index
	viewport.size = Vector2i(320, 180)
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	container.add_child(viewport)
	var world := Node3D.new()
	viewport.add_child(world)
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.035, 0.055, 0.085)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.82, 0.86, 0.94)
	env.ambient_light_energy = 1.4
	world_env.environment = env
	world.add_child(world_env)
	var camera_3d := Camera3D.new()
	camera_3d.position = Vector3(0, 2.0, 6.2)
	camera_3d.fov = 52.0
	camera_3d.look_at_from_position(camera_3d.position, Vector3(0, 0.75, 0), Vector3.UP)
	camera_3d.current = true
	world.add_child(camera_3d)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-35, -25, 0)
	key.light_energy = 2.2
	key.shadow_enabled = false
	world.add_child(key)
	var fill := OmniLight3D.new()
	fill.position = Vector3(-3.0, 3.0, 3.0)
	fill.light_color = Color(0.68, 0.78, 1.0)
	fill.light_energy = 2.0
	fill.omni_range = 14.0
	world.add_child(fill)
	var rim := OmniLight3D.new()
	rim.position = Vector3(3.0, 2.0, -3.0)
	rim.light_color = Color(1.0, 0.68, 0.38)
	rim.light_energy = 1.8
	rim.omni_range = 12.0
	world.add_child(rim)
	var model_path := str(item.get("source", ""))
	var model := MODEL_LOADER.load_module_model(model_path, "thumb_" + str(item.get("id", index)))
	if model == null:
		var missing := Label.new()
		missing.text = "MODEL IMPORT ERROR"
		missing.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		parent.add_child(missing)
		return
	MODEL_LOADER.fit_model_to_length(model, 4.0)
	model.position.y += 0.025
	world.add_child(model)


func _open_vehicle_showroom(index: int) -> void:
	garage_index = clampi(index, 0, maxi(0, garage_entries.size() - 1))
	_showroom()

func _showroom() -> void:
	var root := _page("3D SHOWROOM / شخصی‌سازی و تیونینگ")
	var selected_item: Dictionary = garage_entries[garage_index]
	garage_title_label = Label.new()
	garage_title_label.text = "%s  |  %s" % [str(selected_item.get("name", "VEHICLE")), str(selected_item.get("class", "Vehicle"))]
	garage_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	garage_title_label.add_theme_font_size_override("font_size", 22)
	root.add_child(garage_title_label)

	var viewport_container := SubViewportContainer.new()
	viewport_container.custom_minimum_size = Vector2(0, 300)
	viewport_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	viewport_container.stretch = true
	root.add_child(viewport_container)

	garage_preview_viewport = SubViewport.new()
	garage_preview_viewport.size = Vector2i(960, 480)
	garage_preview_viewport.own_world_3d = true
	garage_preview_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_container.add_child(garage_preview_viewport)

	var preview_world := Node3D.new()
	garage_preview_viewport.add_child(preview_world)
	var preview_environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.025, 0.04, 0.065)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.78, 0.9)
	env.ambient_light_energy = 1.0
	preview_environment.environment = env
	preview_world.add_child(preview_environment)

	var preview_camera := Camera3D.new()
	preview_camera.position = Vector3(0, 2.25, 6.8)
	preview_camera.current = true
	preview_camera.fov = 48.0
	preview_camera.look_at_from_position(preview_camera.position, Vector3(0, 0.85, 0), Vector3.UP)
	preview_world.add_child(preview_camera)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-42, -28, 0)
	key_light.light_energy = 1.8
	key_light.shadow_enabled = true
	preview_world.add_child(key_light)
	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(-3.0, 2.5, 2.0)
	fill_light.light_color = Color(0.42, 0.62, 1.0)
	fill_light.light_energy = 1.1
	fill_light.omni_range = 10.0
	preview_world.add_child(fill_light)

	var floor := MeshInstance3D.new()
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(16, 16)
	floor.mesh = floor_mesh
	floor.position.y = -0.045
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.075, 0.09, 0.12)
	floor_mat.roughness = 0.32
	floor_mat.metallic = 0.25
	floor.material_override = floor_mat
	preview_world.add_child(floor)

	garage_preview_root = Node3D.new()
	preview_world.add_child(garage_preview_root)

	garage_status_label = Label.new()
	garage_status_label.text = "در حال خواندن فهرست مدل‌های سه‌بعدی..."
	garage_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(garage_status_label)

	_load_vehicle_manifest()
	if garage_entries.is_empty():
		garage_status_label.text = "هیچ مدل GLB قابل شناسایی پیدا نشد."
	else:
		_load_garage_preview()

	var paint_title := Label.new()
	paint_title.text = "رنگ بدنه"
	root.add_child(paint_title)
	var paint_row := HBoxContainer.new()
	root.add_child(paint_row)
	for i in range(garage_paint_colors.size()):
		var paint_button := Button.new()
		paint_button.text = garage_paint_names[i]
		paint_button.custom_minimum_size = Vector2(0, 46)
		paint_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		paint_button.modulate = garage_paint_colors[i]
		paint_button.pressed.connect(_set_garage_paint.bind(i))
		paint_row.add_child(paint_button)
	var tune_title := Label.new()
	tune_title.text = "تیونینگ عملکردی"
	root.add_child(tune_title)
	_add_tuning_slider(root, "قدرت موتور", "power")
	_add_tuning_slider(root, "قدرت ترمز", "brakes")
	_add_tuning_slider(root, "فرمان‌پذیری", "handling")
	_add_tuning_slider(root, "حداکثر سرعت", "top_speed")
	var actions := HBoxContainer.new()
	root.add_child(actions)
	_button(actions, "قبلی", func(): _step_garage(-1))
	_button(actions, "بعدی", func(): _step_garage(1))
	_button(actions, "انتخاب برای رانندگی", _select_garage_vehicle)
	_button(root, "بازگشت به فهرست خودروها", _garage)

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
			var supported := lower.ends_with(".glb") or lower.ends_with(".gltf") or lower.ends_with(".js")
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
	if is_instance_valid(garage_title_label):
		var selected: Dictionary = garage_entries[garage_index]
		garage_title_label.text = "%s  |  %s" % [str(selected.get("name", "VEHICLE")), str(selected.get("class", "Vehicle"))]
	_load_garage_preview()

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
					if source_material is BaseMaterial3D:
						var material := (source_material as BaseMaterial3D).duplicate() as BaseMaterial3D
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
	if not loaded:
		var backup := str(item.get("backup", ""))
		if backup != "":
			loaded = player.set_vehicle_model(backup)
	if loaded:
		player.set_vehicle_specs(float(item.get("horsepower", 300)), float(item.get("weight_kg", 1500)), float(item.get("max_speed_kmh", 180)), float(item.get("acceleration_0_100", 7.5)))
		player.apply_paint(garage_paint_colors[garage_paint_index])
		_apply_garage_tuning()
		_notice(str(item.get("name", "Vehicle")), "خودرو و تنظیمات انتخاب شدند.")
	else:
		_notice("خطای مدل", "این مدل بارگذاری نشد. پیام‌های Import و خطایابی Godot را بررسی کنید.")

func _events() -> void:
	var root := _page("RACE MODES / حالت‌های مسابقه")
	var intro := Label.new()
	intro.text = "۹ حالت قابل انتخاب در نسخه آزمایشی فصل اول. مسابقه‌های دو نفره و گروهی فعلاً با هم‌تیمی و رقبای هوش مصنوعی اجرا می‌شوند؛ بازی آنلاین چندنفره هنوز پیاده‌سازی نشده است."
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(intro)
	_button(root, "SPRINT • مسابقه سرعت", Callable(self, "_launch_event").bind("sprint"))
	_button(root, "CHECKPOINT • عبور از چک‌پوینت", Callable(self, "_launch_event").bind("checkpoint"))
	_button(root, "TIME ATTACK • رکورد زمانی", Callable(self, "_launch_event").bind("time_trial"))
	_button(root, "DRIFT • مسابقه دریفت", Callable(self, "_launch_event").bind("drift"))
	_button(root, "B1 SKYBREAK • پرش پل B1", Callable(self, "_launch_event").bind("stunt"))
	_button(root, "PURSUIT • تعقیب و گریز", Callable(self, "_launch_event").bind("pursuit"))
	_button(root, "DUO • دونفره با هم‌تیمی AI", Callable(self, "_launch_event").bind("duo"))
	_button(root, "GROUP GRAND PRIX • گروهی", Callable(self, "_launch_event").bind("group"))
	_button(root, "SECRET ROADS • مسیرهای مخفی", Callable(self, "_launch_event").bind("secret"))
	_button(root, "BACK TO MAIN MENU", _build_main_menu)

func _launch_event(mode_id: String) -> void:
	if is_instance_valid(race_events):
		race_events.call("start_event", mode_id)
		visible = false
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		_notice("EVENT SYSTEM UNAVAILABLE", "Race event manager did not load. Please check the project import log.")

func _story() -> void:
	var root := _page("SEASON 1 — STORY MISSIONS")
	var text_block := Label.new()
	text_block.text = "فصل اول: تهران، کرج و البرز. راننده پس از ورود به گاراژ آریانا، وارد رقابت‌های زیرزمینی می‌شود و رد راننده مرموز «شبح» را تا پل B1 و جاده‌های قدیمی البرز دنبال می‌کند. میان‌پرده‌های این نسخه به‌صورت سکانس دوربین درون موتور بازی و قابل رد کردن هستند؛ ویدیوی سینمایی از پیش رندرشده یا مدل کامل شخصیت‌ها هنوز آماده نیست."
	text_block.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(text_block)
	_button(root, "01 • FIRST SPARK — اولین مسابقه", Callable(self, "_launch_event").bind("sprint"))
	_button(root, "02 • ASPHALT SMOKE — آزمون دریفت", Callable(self, "_launch_event").bind("drift"))
	_button(root, "03 • B1 SKYBREAK — پرش پل بیلقان", Callable(self, "_launch_event").bind("stunt"))
	_button(root, "04 • GHOST SIGNAL — تعقیب شبح", Callable(self, "_launch_event").bind("pursuit"))
	_button(root, "05 • OLD CHALOUS — جاده مخفی", Callable(self, "_launch_event").bind("secret"))
	_button(root, "06 • ARIANA'S DUO — مسابقه دونفره تیمی", Callable(self, "_launch_event").bind("duo"))
	_button(root, "07 • ALBORZ CREW — مسابقه گروهی", Callable(self, "_launch_event").bind("group"))
	_button(root, "08 • CHECKPOINT RUN — مسیر البرز", Callable(self, "_launch_event").bind("checkpoint"))
	_button(root, "09 • FINAL TIME ATTACK — رکورد نهایی", Callable(self, "_launch_event").bind("time_trial"))
	_button(root, "BACK TO MAIN MENU", _build_main_menu)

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
	if is_instance_valid(race_events):
		race_events.call("start_event", "free_drive")
	visible=false
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func _save() -> void:
	config.set_value("world","day_cycle",day_cycle)
	config.set_value("world","weather",weather)
	config.set_value("controls","gyro",gyro)
	config.set_value("controls","mode",control_mode)
	config.set_value("camera","mode",camera_mode)
	config.save("user://road_of_persia.cfg")
