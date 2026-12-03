extends CanvasLayer
class_name RoadOfPersiaMenu

var game: Node
var player: Node
var camera_rig: Node3D
var camera: Camera3D
var sun: DirectionalLight3D
var world_env: Environment
var page: VBoxContainer
var day_cycle := true
var gyro_enabled := false
var steering_mode := "Touch"
var camera_mode := "Chase"
var weather_mode := "Clear"
var config := ConfigFile.new()

func setup(game_node: Node, car: Node, rig: Node3D, active_camera: Camera3D, sunlight: DirectionalLight3D, environment: Environment) -> void:
	game = game_node
	player = car
	camera_rig = rig
	camera = active_camera
	sun = sunlight
	world_env = environment
	if player:
		player.set("gyro_enabled", gyro_enabled)
		player.set("gyro_sensitivity", float(config.get_value("controls", "sensitivity", 55.0)) / 100.0)
	game.set("day_cycle_enabled", day_cycle)
	_apply_weather()

func _ready() -> void:
	config.load("user://road_of_persia.cfg")
	day_cycle = bool(config.get_value("world", "day_cycle", true))
	gyro_enabled = bool(config.get_value("controls", "gyro", false))
	steering_mode = str(config.get_value("controls", "mode", "Touch"))
	camera_mode = str(config.get_value("camera", "mode", "Chase"))
	weather_mode = str(config.get_value("world", "weather", "Clear"))
	_build_main_menu()

func _build_backdrop() -> Control:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.012, 0.025, 0.045, 0.94)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	return backdrop

func _build_main_menu() -> void:
	_build_backdrop()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(520, 0)
	center.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 12)
	panel.add_child(stack)
	var title := Label.new()
	title.text = "ROAD OF PERSIA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	stack.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "THE PULSE OF THE ASPHALT  •  SEASON 1"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(subtitle)
	_add_button(stack, "START RACE", _start_game)
	_add_button(stack, "GARAGE", func(): _show_info("GARAGE", "گاراژ سه‌بعدی و تیونینگ در مرحله توسعه محتوای خودرو است."))
	_add_button(stack, "STORY MODE  /  MAIN MAP", func(): _show_info("STORY & MAP", "داستان فصل اول: تهران و البرز. مأموریت‌ها و نقشه کامل هنوز باید به پروژه اضافه شوند."))
	_add_button(stack, "SETTINGS", _build_settings)
	_add_button(stack, "GAME GUIDE", func(): _show_info("GAME GUIDE", "W / ↑ گاز   •   S / ↓ ترمز   •   A / ← چپ   •   D / → راست   •   SPACE نیترو"))
	_add_button(stack, "ABOUT R-YUZ.GAME", func(): _show_info("ABOUT", "ROAD OF PERSIA — یک بازی مسابقه‌ای جهان‌باز با الهام از جاده‌ها و طبیعت ایران."))
	_add_button(stack, "RESUME / CLOSE MENU", _start_game)

func _clear_page() -> void:
	for child in get_children():
		child.queue_free()

func _new_page(title_text: String) -> VBoxContainer:
	_clear_page()
	_build_backdrop()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(620, 0)
	center.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(620, 620)
	panel.add_child(scroll)
	page = VBoxContainer.new()
	page.add_theme_constant_override("separation", 10)
	scroll.add_child(page)
	var title := Label.new()
	title.text = title_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	page.add_child(title)
	return page

func _add_button(parent: Node, caption: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 54)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(callback)
	parent.add_child(button)

func _add_option(parent: Node, caption: String, choices: Array, selected: String, callback: Callable) -> OptionButton:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var label := Label.new()
	label.text = caption
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	var option := OptionButton.new()
	for choice in choices:
		option.add_item(str(choice))
	option.select(maxi(0, choices.find(selected)))
	option.item_selected.connect(func(index: int): callback(option.get_item_text(index)))
	row.add_child(option)
	return option

func _add_slider(parent: Node, caption: String, initial: float, callback: Callable) -> void:
	var label := Label.new()
	label.text = caption
	parent.add_child(label)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 100.0
	slider.value = initial
	slider.custom_minimum_size = Vector2(0, 28)
	slider.value_changed.connect(callback)
	parent.add_child(slider)

func _build_settings() -> void:
	var root := _new_page("SETTINGS")
	_add_option(root, "Control scheme", ["Touch", "Tilt / Gyroscope", "Steering wheel", "Hybrid"], steering_mode, func(value: String):
		steering_mode = value
		gyro_enabled = value == "Tilt / Gyroscope" or value == "Hybrid"
		if player: player.set("gyro_enabled", gyro_enabled)
		_save_settings())
	_add_option(root, "Camera view", ["Chase", "Close chase", "Hood", "Cockpit"], camera_mode, func(value: String):
		camera_mode = value
		_apply_camera())
	_add_slider(root, "Steering sensitivity", float(config.get_value("controls", "sensitivity", 55.0)), func(value: float):
		config.set_value("controls", "sensitivity", value)
		if player: player.set("gyro_sensitivity", value / 100.0)
		_save_settings())
	_add_slider(root, "Master volume", float(config.get_value("audio", "master", 80.0)), func(value: float):
		_set_bus_volume("Master", value)
		config.set_value("audio", "master", value)
		_save_settings())
	_add_slider(root, "Music volume", float(config.get_value("audio", "music", 70.0)), func(value: float):
		_set_bus_volume("Music", value)
		config.set_value("audio", "music", value)
		_save_settings())
	_add_slider(root, "SFX volume", float(config.get_value("audio", "sfx", 85.0)), func(value: float):
		_set_bus_volume("SFX", value)
		config.set_value("audio", "sfx", value)
		_save_settings())
	_add_option(root, "Weather", ["Clear", "Cloudy", "Fog"], weather_mode, func(value: String):
		weather_mode = value
		_apply_weather()
		_save_settings())
	var day_toggle := CheckButton.new()
	day_toggle.text = "Dynamic day / night cycle"
	day_toggle.button_pressed = day_cycle
	day_toggle.toggled.connect(func(value: bool):
		day_cycle = value
		if game: game.set("day_cycle_enabled", value)
		_save_settings())
	root.add_child(day_toggle)
	_add_button(root, "GAME GUIDE", func(): _show_info("GAME GUIDE", "گاز، ترمز، فرمان و نیترو را با دکمه‌های لمسی یا کلیدهای صفحه‌کلید کنترل کنید."))
	_add_button(root, "ABOUT", func(): _show_info("ABOUT R-YUZ.GAME", "ROAD OF PERSIA — Season 1: Tehran & Alborz"))
	_add_button(root, "BACK TO MAIN MENU", _build_main_menu)
	_apply_camera()
	_apply_weather()
	_set_bus_volume("Master", float(config.get_value("audio", "master", 80.0)))
	_set_bus_volume("Music", float(config.get_value("audio", "music", 70.0)))
	_set_bus_volume("SFX", float(config.get_value("audio", "sfx", 85.0)))

func _apply_camera() -> void:
	if not camera_rig or not camera: return
	match camera_mode:
		"Close chase":
			camera_rig.position = Vector3(0, 2.2, 5.0)
			camera.position = Vector3(0, 0.25, 0)
			camera.rotation_degrees = Vector3(-8, 0, 0)
		"Hood":
			camera_rig.position = Vector3(0, 1.15, 0)
			camera.position = Vector3(0, 0.05, -1.0)
			camera.rotation_degrees = Vector3(-2, 0, 0)
		"Cockpit":
			camera_rig.position = Vector3(0, 0.9, 0.15)
			camera.position = Vector3(0, 0.15, -0.1)
			camera.rotation_degrees = Vector3(0, 0, 0)
		_:
			camera_rig.position = Vector3(0, 3.5, 8.5)
			camera.position = Vector3(0, 0.4, 0)
			camera.rotation_degrees = Vector3(-12, 0, 0)

func _apply_weather() -> void:
	if not world_env: return
	world_env.fog_enabled = weather_mode == "Fog"
	if weather_mode == "Cloudy":
		world_env.ambient_light_energy = 0.35
	else:
		world_env.ambient_light_energy = 0.65

func _set_bus_volume(bus_name: String, value: float) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0 and bus_name != "Master":
		index = AudioServer.bus_count
		AudioServer.add_bus(index)
		AudioServer.set_bus_name(index, bus_name)
		AudioServer.set_bus_send(index, "Master")
	if index >= 0:
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(value / 100.0, 0.001)))

func _show_info(title_text: String, message: String) -> void:
	var root := _new_page(title_text)
	var label := Label.new()
	label.text = message
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(label)
	_add_button(root, "BACK", _build_main_menu)

func _start_game() -> void:
	_save_settings()
	visible = false

func _save_settings() -> void:
	config.set_value("world", "day_cycle", day_cycle)
	config.set_value("world", "weather", weather_mode)
	config.set_value("controls", "gyro", gyro_enabled)
	config.set_value("controls", "mode", steering_mode)
	config.set_value("camera", "mode", camera_mode)
	config.save("user://road_of_persia.cfg")
