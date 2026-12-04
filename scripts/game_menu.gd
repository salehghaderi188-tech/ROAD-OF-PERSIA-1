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
var paint_choice := 0
var paint_option: OptionButton
var tune_sliders: Array[HSlider] = []
var tune_levels := {"engine": 0.0, "handling": 0.0, "brakes": 0.0, "nitro": 0.0}
var paint_colors := [
	Color(0.78, 0.035, 0.025),
	Color(0.025, 0.22, 0.72),
	Color(0.78, 0.78, 0.76),
	Color(0.035, 0.04, 0.05),
	Color(0.82, 0.48, 0.055),
	Color(0.035, 0.34, 0.19)
]
var paint_names := ["قرمز مسابقه‌ای", "آبی متالیک", "نقره‌ای", "مشکی", "طلایی", "سبز"]

func _ready() -> void:
	layer = 10
	config.load("user://road_of_persia.cfg")
	day_cycle = bool(config.get_value("world", "day_cycle", true))
	gyro = bool(config.get_value("controls", "gyro", false))
	control_mode = str(config.get_value("controls", "mode", "Touch"))
	camera_mode = str(config.get_value("camera", "mode", "Chase"))
	weather = str(config.get_value("world", "weather", "Clear"))
	_load_vehicle_manifest()

func setup(g: Node, car: PlayerCar, camera_rig: Node3D, active_camera: Camera3D, light: DirectionalLight3D, env: Environment, audio: Node) -> void:
	game = g
	player = car
	rig = camera_rig
	camera = active_camera
	sun = light
	environment = env
	audio_manager = audio
	if player:
		player.gyro_enabled = gyro
		player.gyro_sensitivity = float(config.get_value("controls", "sensitivity", 55.0)) / 100.0
		player.steering_mode = control_mode
	if game:
		game.set("day_cycle_enabled", day_cycle)
	_apply_camera()
	_apply_weather()
	_apply_audio()
	_build_main_menu()

func _process(delta: float) -> void:
	if visible and is_instance_valid(garage_preview_model):
		garage_preview_model.rotate_y(delta * 0.32)

func _clear() -> void:
	if is_instance_valid(garage_preview_model):
		garage_preview_model = null
	garage_preview_root = null
	garage_preview_viewport = null
	paint_option = null
	tune_sliders.clear()
	for child in get_children():
		remove_child(child)
		child.queue_free()

func _backdrop() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.012, 0.025, 0.045, 0.97)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

func _build_main_menu() -> void:
	_clear()
	_backdrop()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(540, 0)
	center.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 12)
	panel.add_child(stack)
	var title := Label.new()
	title.text = "ROAD OF PERSIA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 38)
	stack.add_child(title)
	var sub := Label.new()
	sub.text = "DIFFERENT ROADS. ONE DESTINATION."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(sub)
	_button(stack, "START RACE", _start)
	_button(stack, "SHOWROOM / مشخصات خودروها", _showroom)
	_button(stack, "3D GARAGE / گاراژ و تیونینگ", _garage)
	_button(stack, "STORY MODE / MAIN MAP", _story)
	_button(stack, "SETTINGS", _settings)
	_button(stack, "GAME GUIDE", _guide)
	_button(stack, "EXIT TEST", func(): get_tree().quit())

func _page(title_text: String, panel_width: float = 760.0) -> VBoxContainer:
	_clear()
	_backdrop()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(panel_width, 0)
	center.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(panel_width, 620)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_child(scroll)
	page = VBoxContainer.new()
	page.add_theme_constant_override("separation", 12)
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(page)
	var title := Label.new()
	title.text = title_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	page.add_child(title)
	return page

func _button(parent: Node, label: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = label
	b.custom_minimum_size = Vector2(0, 56)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func _option(parent: Node, label: String, choices: Array, selected: String, callback: Callable) -> OptionButton:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var l := Label.new()
	l.text = label
	l.add_theme_font_size_override("font_size", 18)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var o := OptionButton.new()
	for choice in choices:
		o.add_item(str(choice))
	o.select(maxi(0, choices.find(selected)))
	o.custom_minimum_size = Vector2(230, 48)
	o.add_theme_font_size_override("font_size", 17)
	o.item_selected.connect(_on_option_selected.bind(o, callback))
	row.add_child(o)
	return o

func _on_option_selected(index: int, option: OptionButton, callback: Callable) -> void:
	callback.call(option.get_item_text(index))

func _slider(parent: Node, label: String, initial: float, callback: Callable, max_value: float = 100.0) -> HSlider:
	var l := Label.new()
	l.text = label
	l.add_theme_font_size_override("font_size", 17)
	parent.add_child(l)
	var s := HSlider.new()
	s.min_value = 0
	s.max_value = max_value
	s.value = initial
	s.custom_minimum_size = Vector2(0, 34)
	s.value_changed.connect(callback)
	parent.add_child(s)
	return s

func _load_vehicle_manifest() -> void:
	garage_entries.clear()
	var manifest_path := "res://assets/vehicles/vehicle_manifest.json"
	if not FileAccess.file_exists(manifest_path):
		push_error("ROAD OF PERSIA: vehicle manifest not found: " + manifest_path)
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
	if not (parsed is Dictionary) or not (parsed.get("models", []) is Array):
		push_error("ROAD OF PERSIA: vehicle manifest JSON is invalid.")
		return
	for item in parsed.get("models", []):
		if not (item is Dictionary):
			continue
		var source := str(item.get("source", ""))
		var backup := str(item.get("backup", ""))
		if source != "" and (FileAccess.file_exists(source) or ResourceLoader.exists(source)):
			garage_entries.append(item)
		elif backup != "" and (FileAccess.file_exists(backup) or ResourceLoader.exists(backup)):
			var backup_item: Dictionary = item.duplicate(true)
			backup_item["source"] = backup
			backup_item["display_name"] = str(item.get("display_name", item.get("name", "VEHICLE"))) + " (نسخه جایگزین)"
			garage_entries.append(backup_item)
		else:
			push_warning("Vehicle unavailable in project: " + str(item.get("name", "unnamed")) + " / " + source)
	if garage_entries.is_empty():
		push_error("ROAD OF PERSIA: no available vehicles found. Check GLB import and manifest paths.")

func _showroom() -> void:
	var root := _page("SHOWROOM / نمایشگاه و مشخصات خودروها", 820.0)
	if garage_entries.is_empty():
		var empty := Label.new()
		empty.text = "هیچ مدل خودرویی پیدا نشد. ابتدا GLBها را در FileSystem ایمپورت کن و سپس پروژه را دوباره اجرا کن."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		root.add_child(empty)
	else:
		var class_filter := OptionButton.new()
		class_filter.add_item("همه کلاس‌ها")
		var classes: Array[String] = []
		for item in garage_entries:
			var vehicle_class := str(item.get("class", "Unclassified"))
			if not classes.has(vehicle_class):
				classes.append(vehicle_class)
		classes.sort()
		for vehicle_class in classes:
			class_filter.add_item(vehicle_class)
		class_filter.custom_minimum_size = Vector2(0, 48)
		class_filter.add_theme_font_size_override("font_size", 18)
		root.add_child(class_filter)
		var list := VBoxContainer.new()
		list.add_theme_constant_override("separation", 8)
		root.add_child(list)
		var rebuild_list := func(selected_class: String) -> void:
			for child in list.get_children():
				child.queue_free()
			for i in range(garage_entries.size()):
				var item: Dictionary = garage_entries[i]
				if selected_class != "همه کلاس‌ها" and str(item.get("class", "Unclassified")) != selected_class:
					continue
				var display_name := str(item.get("display_name", item.get("name", "VEHICLE")))
				var label := "%s    |    %s" % [display_name, str(item.get("class", "Unclassified"))]
				var vehicle_index := i
				_button(list, label, func(): _vehicle_details(vehicle_index))
		class_filter.item_selected.connect(func(index: int): rebuild_list.call(class_filter.get_item_text(index)))
		rebuild_list.call("همه کلاس‌ها")
	_button(root, "باز کردن گاراژ سه‌بعدی", _garage)
	_button(root, "بازگشت", _build_main_menu)

func _vehicle_details(index: int) -> void:
	if index < 0 or index >= garage_entries.size():
		return
	garage_index = index
	var item: Dictionary = garage_entries[index]
	var display_name := str(item.get("display_name", item.get("name", "VEHICLE")))
	var root := _page(display_name + " / مشخصات فنی", 760.0)
	var specs := [
		["کلاس", str(item.get("class", "نامشخص"))],
		["حداکثر سرعت", "%s km/h" % str(item.get("top_speed_kmh", "نامشخص"))],
		["شتاب صفر تا صد", "%s ثانیه" % str(item.get("zero_to_100", "نامشخص"))],
		["قدرت موتور", "%s hp" % str(item.get("power_hp", "نامشخص"))],
		["گشتاور", "%s Nm" % str(item.get("torque_nm", "نامشخص"))],
		["وزن", "%s kg" % str(item.get("weight_kg", "نامشخص"))],
		["انتقال قدرت", str(item.get("drivetrain", "نامشخص"))],
		["هندلینگ", "%s / 100" % str(item.get("handling", "نامشخص"))]
	]
	for pair in specs:
		var line := Label.new()
		line.text = "%s     %s" % [pair[0], pair[1]]
		line.add_theme_font_size_override("font_size", 19)
		root.add_child(line)
	var note := Label.new()
	note.text = "اعداد فنی این خودروها تخمین تعادلی داخل بازی هستند، نه مشخصات آزمایشگاهی یا واقعی."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_color_override("font_color", Color(0.78, 0.8, 0.84))
	root.add_child(note)
	_button(root, "مشاهده مدل و شخصی‌سازی سه‌بعدی", func(): _garage(display_name))
	_button(root, "بازگشت به نمایشگاه", _showroom)

func _garage(vehicle_id: String = "") -> void:
	if garage_entries.is_empty():
		_load_vehicle_manifest()
	if garage_entries.is_empty():
		var empty_root := _page("3D GARAGE / گاراژ", 760.0)
		var error_label := Label.new()
		error_label.text = "مدل‌های خودرو در پروژه پیدا نشدند. خروجی خطایابی Godot را بررسی کن؛ از نمایش خودروی ساختگی به‌عنوان مدل واقعی خودداری می‌کنیم."
		error_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_root.add_child(error_label)
		_button(empty_root, "بازگشت", _build_main_menu)
		return
	if vehicle_id != "":
		for i in range(garage_entries.size()):
			var item_name := str(garage_entries[i].get("display_name", garage_entries[i].get("name", "")))
			if item_name == vehicle_id or str(garage_entries[i].get("id", "")) == vehicle_id:
				garage_index = i
				break
	garage_index = clampi(garage_index, 0, garage_entries.size() - 1)
	var root := _page("3D GARAGE / گاراژ و شخصی‌سازی", 900.0)
	var viewport_container := SubViewportContainer.new()
	viewport_container.custom_minimum_size = Vector2(0, 370)
	viewport_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	viewport_container.stretch = true
	root.add_child(viewport_container)
	garage_preview_viewport = SubViewport.new()
	garage_preview_viewport.size = Vector2i(1200, 600)
	garage_preview_viewport.own_world_3d = true
	garage_preview_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_container.add_child(garage_preview_viewport)
	var preview_world := Node3D.new()
	garage_preview_viewport.add_child(preview_world)
	var preview_environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.035, 0.05, 0.075)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.82, 0.86, 0.95)
	env.ambient_light_energy = 1.45
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	preview_environment.environment = env
	preview_world.add_child(preview_environment)
	var preview_camera := Camera3D.new()
	preview_camera.position = Vector3(0, 2.0, 7.4)
	preview_camera.current = true
	preview_camera.fov = 43.0
	preview_camera.look_at(Vector3(0, 0.85, 0), Vector3.UP)
	preview_world.add_child(preview_camera)
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-38, -28, 0)
	key_light.light_energy = 2.0
	key_light.shadow_enabled = true
	preview_world.add_child(key_light)
	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(-3.5, 3.0, 2.8)
	fill_light.light_color = Color(0.55, 0.72, 1.0)
	fill_light.light_energy = 1.35
	fill_light.omni_range = 12.0
	preview_world.add_child(fill_light)
	var rim_light := OmniLight3D.new()
	rim_light.position = Vector3(3.5, 2.6, -2.5)
	rim_light.light_color = Color(1.0, 0.58, 0.3)
	rim_light.light_energy = 1.3
	rim_light.omni_range = 10.0
	preview_world.add_child(rim_light)
	var floor := MeshInstance3D.new()
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(18, 18)
	floor.mesh = floor_mesh
	floor.position.y = -0.04
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.055, 0.07, 0.09)
	floor_mat.roughness = 0.24
	floor_mat.metallic = 0.32
	floor.material_override = floor_mat
	preview_world.add_child(floor)
	garage_preview_root = Node3D.new()
	preview_world.add_child(garage_preview_root)
	garage_status_label = Label.new()
	garage_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	garage_status_label.add_theme_font_size_override("font_size", 20)
	root.add_child(garage_status_label)
	_load_garage_preview()
	var nav := HBoxContainer.new()
	root.add_child(nav)
	_button(nav, "خودروی قبلی", func(): _step_garage(-1))
	_button(nav, "خودروی بعدی", func(): _step_garage(1))
	_button(nav, "انتخاب برای رانندگی", _select_garage_vehicle)
	paint_option = _option(root, "رنگ بدنه", paint_names, paint_names[paint_choice], func(v: String):
		paint_choice = paint_names.find(v)
		_apply_preview_paint())
	var tuning_title := Label.new()
	tuning_title.text = "TUNING / ارتقای عملکرد"
	tuning_title.add_theme_font_size_override("font_size", 23)
	root.add_child(tuning_title)
	tune_sliders.clear()
	tune_sliders.append(_slider(root, "موتور و شتاب", float(tune_levels.engine), func(v: float): _set_tune("engine", v), 5.0))
	tune_sliders.append(_slider(root, "هندلینگ و تعلیق", float(tune_levels.handling), func(v: float): _set_tune("handling", v), 5.0))
	tune_sliders.append(_slider(root, "ترمز", float(tune_levels.brakes), func(v: float): _set_tune("brakes", v), 5.0))
	tune_sliders.append(_slider(root, "نیترو", float(tune_levels.nitro), func(v: float): _set_tune("nitro", v), 5.0))
	_button(root, "ذخیره تنظیمات این خودرو", _save_tuning)
	_button(root, "بازگشت به مشخصات خودرو", func(): _vehicle_details(garage_index))
	_button(root, "بازگشت به منوی اصلی", _build_main_menu)

func _step_garage(direction: int) -> void:
	if garage_entries.is_empty():
		return
	garage_index = posmod(garage_index + direction, garage_entries.size())
	_load_garage_preview()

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
		garage_status_label.text = "بارگذاری مدل ناموفق: %s\nمسیر: %s\nخروجی Godot را برای خطای GLB بررسی کن." % [str(item.get("name", path)), path]
		push_error("Garage model load failed: " + path)
		return
	MODEL_LOADER.fit_model_to_dimensions(model, float(item.get("target_width_m", 1.95)), float(item.get("target_height_m", 1.32)), float(item.get("target_length_m", 4.4)))
	garage_preview_root.add_child(model)
	garage_preview_model = model
	_load_tuning_for_current()
	_apply_preview_paint()
	if is_instance_valid(paint_option):
		paint_option.select(paint_choice)
	for i in range(mini(tune_sliders.size(), 4)):
		var key := ["engine", "handling", "brakes", "nitro"][i]
		tune_sliders[i].set_value_no_signal(float(tune_levels[key]))
	var display_name := str(item.get("display_name", item.get("name", path)))
	garage_status_label.text = "%s   |   %s   |   %d / %d" % [
		display_name, str(item.get("class", "Vehicle")), garage_index + 1, garage_entries.size()
	]

func _apply_preview_paint() -> void:
	if not is_instance_valid(garage_preview_model):
		return
	var paint: Color = paint_colors[clampi(paint_choice, 0, paint_colors.size() - 1)]
	_tint_model(garage_preview_model, paint)

func _tint_model(node: Node, tint: Color) -> void:
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh:
			for surface in range(mesh_instance.mesh.get_surface_count()):
				var source_material := mesh_instance.get_active_material(surface)
				var material: Material
				if source_material is BaseMaterial3D:
					material = (source_material as BaseMaterial3D).duplicate()
					(material as BaseMaterial3D).albedo_color = (material as BaseMaterial3D).albedo_color * tint
				else:
					var new_material := StandardMaterial3D.new()
					new_material.albedo_color = tint
					new_material.metallic = 0.62
					new_material.roughness = 0.28
					material = new_material
				mesh_instance.set_surface_override_material(surface, material)
	for child in node.get_children():
		_tint_model(child, tint)

func _load_tuning_for_current() -> void:
	if garage_entries.is_empty():
		return
	var vehicle_id := str(garage_entries[garage_index].get("id", garage_index))
	for key in tune_levels.keys():
		tune_levels[key] = float(config.get_value("tuning/" + vehicle_id, key, 0.0))
	paint_choice = clampi(int(config.get_value("customization/" + vehicle_id, "paint_index", 0)), 0, paint_colors.size() - 1)

func _set_tune(key: String, value: float) -> void:
	tune_levels[key] = value
	if player and player.selected_model_path == str(garage_entries[garage_index].get("source", "")):
		_apply_tuning_to_player()

func _save_tuning() -> void:
	if garage_entries.is_empty():
		return
	var vehicle_id := str(garage_entries[garage_index].get("id", garage_index))
	for key in tune_levels.keys():
		config.set_value("tuning/" + vehicle_id, key, tune_levels[key])
	config.set_value("customization/" + vehicle_id, "paint_index", paint_choice)
	config.save("user://road_of_persia.cfg")
	_apply_tuning_to_player()
	_notice("تنظیمات ذخیره شد", "شخصی‌سازی این خودرو ذخیره شد. برای مشاهده تغییرات عملکردی، خودرو را انتخاب کن.")

func _apply_tuning_to_player() -> void:
	if player == null or garage_entries.is_empty():
		return
	var item: Dictionary = garage_entries[garage_index]
	if player.selected_model_path != str(item.get("source", "")):
		return
	var base_acceleration := float(item.get("base_acceleration", 25.0))
	var base_speed := float(item.get("base_max_speed_kmh", item.get("top_speed_kmh", 220.0))) / 3.6
	var base_braking := float(item.get("base_braking", 40.0))
	var base_steering := float(item.get("base_steering", 1.8))
	player.acceleration = base_acceleration * (1.0 + float(tune_levels.engine) * 0.08)
	player.max_speed = base_speed * (1.0 + float(tune_levels.engine) * 0.035)
	player.steering_strength = base_steering * (1.0 + float(tune_levels.handling) * 0.055)
	player.braking = base_braking * (1.0 + float(tune_levels.brakes) * 0.10)
	player.nitro_drain_rate = 22.0 * (1.0 - float(tune_levels.nitro) * 0.055)
	player.nitro_recharge_rate = 7.5 * (1.0 + float(tune_levels.nitro) * 0.18)

func _select_garage_vehicle() -> void:
	if garage_entries.is_empty() or player == null:
		return
	var item: Dictionary = garage_entries[garage_index]
	var path := str(item.get("source", ""))
	if player.set_vehicle_model(path):
		_apply_tuning_to_player()
		_tint_model(player.visual_root, paint_colors[clampi(paint_choice, 0, paint_colors.size() - 1)])
		_notice(str(item.get("display_name", item.get("name", "Vehicle"))), "مدل اصلی سه‌بعدی انتخاب شد و برای رانندگی فعال شد.")
	else:
		_notice("خطای بارگذاری خودرو", "مدل واقعی بارگذاری نشد؛ از مدل جایگزین به‌عنوان خودرو انتخاب‌شده استفاده نکردیم.")

func _story() -> void:
	var root := _page("SEASON 1 — THE BIRTH OF A DRIVER")
	var story_text := Label.new()
	story_text.text = "فصل اول: تهران و البرز\n\nبازگشت راننده به تهران، ورود به رقابت‌های خیابانی، آشنایی با گاراژ و کشف مسیرهای مخفی شبکه سایه. این محیط فعلاً مرحله آزمایشی است و نقشه کامل جغرافیایی تهران هنوز تولید نشده است."
	story_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(story_text)
	_button(root, "BACK TO MAIN MENU", _build_main_menu)

func _guide() -> void:
	var root := _page("GAME GUIDE")
	var guide := Label.new()
	guide.text = "DESKTOP\nW / ↑ گاز\nS / ↓ ترمز و دنده عقب\nA / ← فرمان چپ\nD / → فرمان راست\nSPACE نیترو\nSHIFT دریفت / ترمز دستی\nESC منو\n\nMOBILE\nفرمان چپ و راست در سمت چپ؛ گاز، ترمز/عقب، نیترو و دریفت/ترمز دستی در سمت راست."
	guide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(guide)
	_button(root, "BACK TO MAIN MENU", _build_main_menu)

func _settings() -> void:
	var root := _page("SETTINGS / تنظیمات")
	_option(root, "Control scheme", ["Touch", "Tilt / Gyroscope", "Steering wheel", "Hybrid"], control_mode, func(v: String):
		control_mode = v
		gyro = v == "Tilt / Gyroscope" or v == "Hybrid"
		if player:
			player.gyro_enabled = gyro
			player.steering_mode = control_mode
		_save())
	_option(root, "Camera view", ["Chase", "Close chase", "Hood", "Cockpit"], camera_mode, func(v: String):
		camera_mode = v
		_apply_camera()
		_save())
	_slider(root, "Steering sensitivity", float(config.get_value("controls", "sensitivity", 55.0)), func(v: float):
		config.set_value("controls", "sensitivity", v)
		if player: player.gyro_sensitivity = v / 100.0
		_save())
	_slider(root, "Master volume", float(config.get_value("audio", "master", 80.0)), func(v: float):
		_volume("Master", v)
		config.set_value("audio", "master", v)
		_save())
	_slider(root, "Music volume", float(config.get_value("audio", "music", 65.0)), func(v: float):
		_volume("Music", v)
		config.set_value("audio", "music", v)
		_save())
	_slider(root, "Engine / SFX volume", float(config.get_value("audio", "sfx", 85.0)), func(v: float):
		_volume("SFX", v)
		config.set_value("audio", "sfx", v)
		_save())
	_option(root, "Weather / آب‌وهوا", ["Clear", "Cloudy", "Fog"], weather, func(v: String):
		weather = v
		_apply_weather()
		_save())
	var day := CheckButton.new()
	day.text = "Dynamic day / night cycle"
	day.button_pressed = day_cycle
	day.toggled.connect(func(v: bool):
		day_cycle = v
		if game: game.set("day_cycle_enabled", v)
		_save())
	root.add_child(day)
	_button(root, "BACK TO MAIN MENU", _build_main_menu)
	_apply_audio()

func _apply_camera() -> void:
	if not rig or not camera:
		return
	match camera_mode:
		"Close chase":
			rig.position = Vector3(0, 2.0, 4.0)
			camera.position = Vector3(0, 0.25, 0)
			camera.rotation_degrees = Vector3(-8, 0, 0)
			camera.fov = 64
		"Hood":
			rig.position = Vector3(0, 1.25, 0)
			camera.position = Vector3(0, 0.05, -1.05)
			camera.rotation_degrees = Vector3(-2, 0, 0)
			camera.fov = 74
		"Cockpit":
			rig.position = Vector3(0, 1.0, 0.25)
			camera.position = Vector3(0, 0.1, -0.2)
			camera.rotation_degrees = Vector3.ZERO
			camera.fov = 78
		_:
			rig.position = Vector3(0, 2.55, 4.7)
			camera.position = Vector3(0, 0.35, 0)
			camera.rotation_degrees = Vector3(-10, 0, 0)
			camera.fov = 58

func _apply_weather() -> void:
	if not environment:
		return
	environment.fog_enabled = weather != "Clear"
	environment.fog_density = 0.0017 if weather == "Fog" else 0.0008
	environment.ambient_light_energy = 0.72 if weather == "Cloudy" else 1.0

func _volume(bus: String, value: float) -> void:
	var index := AudioServer.get_bus_index(bus)
	if index >= 0:
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(value / 100.0, 0.001)))

func _apply_audio() -> void:
	_volume("Master", float(config.get_value("audio", "master", 80.0)))
	_volume("Music", float(config.get_value("audio", "music", 65.0)))
	_volume("SFX", float(config.get_value("audio", "sfx", 85.0)))

func _notice(title: String, message: String) -> void:
	var root := _page(title)
	var label := Label.new()
	label.text = message
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(label)
	_button(root, "BACK TO GARAGE", _garage)
	_button(root, "BACK TO SHOWROOM", _showroom)

func _start() -> void:
	_save()
	visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _save() -> void:
	config.set_value("world", "day_cycle", day_cycle)
	config.set_value("world", "weather", weather)
	config.set_value("controls", "gyro", gyro)
	config.set_value("controls", "mode", control_mode)
	config.set_value("camera", "mode", camera_mode)
	config.save("user://road_of_persia.cfg")
