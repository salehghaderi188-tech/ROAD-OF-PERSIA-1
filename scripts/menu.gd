extends Control

const PLAYER_CAR = preload("res://scripts/player_car.gd")

const TRACKS := [
	{"name": "PERSIAN NIGHT DRIVE", "notes": [110.0, 164.81, 196.0, 146.83], "lead": [440.0, 392.0, 329.63, 392.0]},
	{"name": "ALBORZ AFTERGLOW", "notes": [98.0, 146.83, 174.61, 130.81], "lead": [392.0, 349.23, 293.66, 349.23]},
	{"name": "TEHRAN UNDERGROUND", "notes": [123.47, 185.0, 220.0, 164.81], "lead": [493.88, 440.0, 369.99, 440.0]}
]
const CARS := [
	{"name": "R-01 CHEETAH", "class": "SPORT COUPE", "power": "420 HP", "top": "285 KM/H", "drive": "RWD", "desc": "Balanced street performance inspired by the Persian cheetah."},
	{"name": "R-02 WOLF", "class": "STREET COUPE", "power": "510 HP", "top": "302 KM/H", "drive": "RWD", "desc": "Aggressive acceleration and a planted rear-wheel-drive setup."},
	{"name": "R-03 MOUNTAIN", "class": "OFF-ROAD", "power": "360 HP", "top": "220 KM/H", "drive": "4WD", "desc": "Long-travel suspension for mountain roads and rough terrain."},
	{"name": "R-04 FALCON", "class": "HYPER SPORT", "power": "680 HP", "top": "342 KM/H", "drive": "AWD", "desc": "Low-drag performance concept built for high-speed runs."}
]

var page: VBoxContainer
var audio_player: AudioStreamPlayer
var radio_button: Button
var station_index := 0
var selected_car := 0
var car_info: Label
var settings := ConfigFile.new()
var preview_car: Node3D

func _ready() -> void:
	_load_settings()
	selected_car = clampi(int(settings.get_value("garage", "selected_car", 0)), 0, CARS.size() - 1)
	_build_background()
	_build_shell()
	_show_intro()
	_start_station(0)

func _process(delta: float) -> void:
	if is_instance_valid(preview_car):
		preview_car.rotate_y(delta * 0.22)

func _show_intro() -> void:
	_clear_page()
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(center)
	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 8)
	center.add_child(stack)
	var engine_label := Label.new()
	engine_label.text = "GODOT ENGINE"
	engine_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	engine_label.add_theme_font_size_override("font_size", 22)
	engine_label.add_theme_color_override("font_color", Color("#79b7d9"))
	stack.add_child(engine_label)
	var mark := Label.new()
	mark.text = "R"
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mark.add_theme_font_size_override("font_size", 112)
	mark.add_theme_color_override("font_color", Color("#e3a064"))
	stack.add_child(mark)
	var title_label := Label.new()
	title_label.text = "YUZ.GAME STUDIO"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 30)
	title_label.add_theme_color_override("font_color", Color("#f4eee7"))
	stack.add_child(title_label)
	var subtitle := Label.new()
	subtitle.text = "PRESENTS  •  ROAD OF PERSIA  •  THE CHEETAH AWAKENS"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 12)
	subtitle.add_theme_color_override("font_color", Color("#c58a61"))
	stack.add_child(subtitle)
	var game_title := Label.new()
	game_title.text = "ROAD OF PERSIA"
	game_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_title.add_theme_font_size_override("font_size", 38)
	game_title.add_theme_color_override("font_color", Color("#f4eee7"))
	stack.add_child(game_title)
	var tagline := Label.new()
	tagline.text = "جاده‌های پارس  •  نبض آسفالت"
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tagline.add_theme_font_size_override("font_size", 19)
	tagline.add_theme_color_override("font_color", Color("#d7a36e"))
	stack.add_child(tagline)
	mark.scale = Vector2(0.72, 0.72)
	engine_label.modulate.a = 0.0
	mark.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(engine_label, "modulate:a", 1.0, 0.55)
	tween.tween_interval(0.55)
	tween.tween_property(engine_label, "modulate:a", 0.0, 0.35)
	tween.set_parallel(true)
	tween.tween_property(mark, "scale", Vector2.ONE, 1.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(mark, "modulate:a", 1.0, 0.9)
	tween.chain().tween_interval(1.15)
	tween.tween_callback(_show_home)

func _load_settings() -> void:
	settings.load("user://road_of_persia.cfg")

func _build_background() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#080f19")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var glow := ColorRect.new()
	glow.color = Color(0.36, 0.13, 0.07, 0.22)
	glow.position = Vector2(0, 0)
	glow.anchor_right = 1.0
	glow.anchor_bottom = 0.42
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(glow)
	var road := ColorRect.new()
	road.color = Color("#111d2a")
	road.anchor_left = 0.28
	road.anchor_right = 0.72
	road.anchor_top = 0.38
	road.anchor_bottom = 1.0
	road.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(road)
	var stripe := ColorRect.new()
	stripe.color = Color(0.91, 0.59, 0.27, 0.6)
	stripe.anchor_left = 0.498
	stripe.anchor_right = 0.502
	stripe.anchor_top = 0.46
	stripe.anchor_bottom = 1.0
	stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stripe)

func _build_shell() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	add_child(margin)
	var shell := VBoxContainer.new()
	shell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shell.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shell.add_theme_constant_override("separation", 14)
	margin.add_child(shell)
	var header := HBoxContainer.new()
	shell.add_child(header)
	var brand := Label.new()
	brand.text = "R   YUZ.GAME STUDIO   /   ROAD OF PERSIA"
	brand.add_theme_font_size_override("font_size", 23)
	brand.add_theme_color_override("font_color", Color("#f2c18b"))
	header.add_child(brand)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	var edition := Label.new()
	edition.text = "SEASON 01  •  TEHRAN & ALBORZ     /     BUILD 0.7"
	edition.add_theme_font_size_override("font_size", 12)
	edition.add_theme_color_override("font_color", Color("#9aabba"))
	header.add_child(edition)
	var line := ColorRect.new()
	line.custom_minimum_size.y = 1
	line.color = Color("#354354")
	shell.add_child(line)
	page = VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 12)
	shell.add_child(page)
	audio_player = AudioStreamPlayer.new()
	audio_player.bus = "Master"
	add_child(audio_player)

func _clear_page() -> void:
	for child in page.get_children():
		page.remove_child(child)
		child.queue_free()

func _title(text_value: String, subtitle: String = "") -> void:
	var heading := Label.new()
	heading.text = text_value
	heading.add_theme_font_size_override("font_size", 48)
	heading.add_theme_color_override("font_color", Color("#f5f2ed"))
	page.add_child(heading)
	if not subtitle.is_empty():
		var sub := Label.new()
		sub.text = subtitle
		sub.add_theme_font_size_override("font_size", 18)
		sub.add_theme_color_override("font_color", Color("#a6b4c1"))
		page.add_child(sub)

func _make_button(caption: String, callback: Callable, primary := false) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(440, 70)
	button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	button.add_theme_font_size_override("font_size", 23)
	button.add_theme_color_override("font_color", Color("#fff7ee"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#a94f2d") if primary else Color("#172637")
	normal.border_color = Color("#e0a36d") if primary else Color("#405268")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(5)
	normal.content_margin_left = 18
	normal.content_margin_right = 18
	normal.content_margin_top = 10
	normal.content_margin_bottom = 10
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate()
	hover.bg_color = Color("#c3653b") if primary else Color("#263c51")
	button.add_theme_stylebox_override("hover", hover)
	button.pressed.connect(callback)
	return button

func _show_home() -> void:
	_clear_page()
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 9)
	center.add_child(stack)
	var title := Label.new()
	title.text = "ROAD OF PERSIA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color("#f5f2ed"))
	stack.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "YUZ.GAME STUDIO   •   جاده‌های پارس — نبض آسفالت"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.add_theme_color_override("font_color", Color("#d7a36e"))
	stack.add_child(subtitle)
	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(360, 2)
	divider.color = Color("#9b603f")
	divider.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stack.add_child(divider)
	stack.add_child(_make_button("START RACE   →", _start_race, true))
	stack.add_child(_make_button("STORY MODE", _show_story))
	stack.add_child(_make_button("GARAGE  /  3D VEHICLE SELECT", _show_garage))
	stack.add_child(_make_button("WORLD MAP  /  SEASON 01", _show_map))
	stack.add_child(_make_button("RADIO  /  MUSIC", _show_radio))
	stack.add_child(_make_button("SETTINGS", _show_settings))
	stack.add_child(_make_button("EXIT GAME", _confirm_exit))
	var footer := Label.new()
	footer.text = "SEASON 01  •  TEHRAN & ALBORZ  •  R-SERIES MOTORSPORT"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 12)
	footer.add_theme_color_override("font_color", Color("#8294a7"))
	stack.add_child(footer)

func _show_story() -> void:
	_clear_page()
	_title("CHAPTER 01  /  RETURN", "THE BIRTH OF A DRIVER")
	var story := Label.new()
	story.text = "Tehran never slows down.\n\nYou return to the city with one goal: earn a place among its underground drivers. Ariana, a gifted mechanic, offers you a chance to prove yourself. But a masked racer known as THE GHOST is leaving clues across the roads to Alborz.\n\nYour first task is simple: take the R-01 out, learn the streets and make your name."
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story.custom_minimum_size = Vector2(0, 180)
	story.add_theme_font_size_override("font_size", 18)
	story.add_theme_color_override("font_color", Color("#d7e0e8"))
	page.add_child(story)
	page.add_child(_make_button("BEGIN CHAPTER 01  →", _start_race, true))
	page.add_child(_make_button("← BACK TO MAIN MENU", _show_home))

func _show_garage() -> void:
	_clear_page()
	preview_car = null
	_title("R-SERIES  /  3D GARAGE", "Live 3D vehicle preview • select a class below")
	var layout := HBoxContainer.new()
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 18)
	page.add_child(layout)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 280
	left.add_theme_constant_override("separation", 8)
	layout.add_child(left)
	for i in range(CARS.size()):
		var car: Dictionary = CARS[i]
		var car_button := _make_button("%02d   %s" % [i + 1, car.name], func(): _select_car(i), i == selected_car)
		car_button.custom_minimum_size = Vector2(270, 58)
		car_button.add_theme_font_size_override("font_size", 17)
		left.add_child(car_button)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(right)
	var preview_frame := PanelContainer.new()
	preview_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview_frame.custom_minimum_size = Vector2(0, 300)
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = Color("#101a26")
	frame_style.border_color = Color("#52657a")
	frame_style.set_border_width_all(1)
	preview_frame.add_theme_stylebox_override("panel", frame_style)
	right.add_child(preview_frame)
	var viewport_container := SubViewportContainer.new()
	viewport_container.stretch = true
	viewport_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	viewport_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview_frame.add_child(viewport_container)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(720, 420)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.own_world_3d = true
	viewport_container.add_child(viewport)
	var showroom := Node3D.new()
	viewport.add_child(showroom)
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#172536")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#b6c8df")
	env.ambient_light_energy = 0.8
	world_env.environment = env
	showroom.add_child(world_env)
	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-38, -32, 0)
	key_light.light_energy = 1.7
	key_light.shadow_enabled = true
	showroom.add_child(key_light)
	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(-4, 2, 1)
	fill_light.light_color = Color("#e19a61")
	fill_light.light_energy = 2.0
	fill_light.omni_range = 10.0
	showroom.add_child(fill_light)
	var camera := Camera3D.new()
	camera.position = Vector3(5.8, 3.0, 6.8)
	camera.fov = 42.0
	camera.current = true
	showroom.add_child(camera)
	camera.look_at(Vector3(0, 0.75, 0), Vector3.UP)
	var floor := MeshInstance3D.new()
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(18, 18)
	floor.mesh = floor_mesh
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color("#202a35")
	floor_mat.metallic = 0.35
	floor_mat.roughness = 0.32
	floor.material_override = floor_mat
	floor.position.y = -0.06
	showroom.add_child(floor)
	var car_node := PLAYER_CAR.new() as CharacterBody3D
	car_node.position = Vector3(0, 0.04, 0)
	showroom.add_child(car_node)
	car_node.set_physics_process(false)
	car_node.set_process(false)
	preview_car = car_node
	car_info = Label.new()
	car_info.add_theme_font_size_override("font_size", 16)
	car_info.add_theme_color_override("font_color", Color("#e8edf2"))
	right.add_child(car_info)
	_update_car_info()
	page.add_child(_make_button("SELECT THIS VEHICLE", _save_selected_car, true))
	page.add_child(_make_button("← BACK TO MAIN MENU", _show_home))

func _save_selected_car() -> void:
	settings.set_value("garage", "selected_car", selected_car)
	settings.save("user://road_of_persia.cfg")
	_show_garage()

func _select_car(index: int) -> void:
	selected_car = index
	settings.set_value("garage", "selected_car", selected_car)
	settings.save("user://road_of_persia.cfg")
	_show_garage()

func _update_car_info() -> void:
	var car: Dictionary = CARS[selected_car]
	car_info.text = "%s\n%s\n\nPOWER       %s\nTOP SPEED   %s\nDRIVETRAIN  %s\n\n%s" % [car.name, car.class, car.power, car.top, car.drive, car.desc]

func _show_map() -> void:
	_clear_page()
	_title("ROAD OF PERSIA  /  WORLD MAP", "SEASON 01 — TEHRAN & ALBORZ • Future regions unlock in later seasons")
	var map_panel := PanelContainer.new()
	map_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var map_style := StyleBoxFlat.new()
	map_style.bg_color = Color("#101d29")
	map_style.border_color = Color("#52657a")
	map_style.set_border_width_all(1)
	map_panel.add_theme_stylebox_override("panel", map_style)
	page.add_child(map_panel)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 12)
	map_panel.add_child(grid)
	grid.add_child(_map_node("01  TEHRAN", "GARAGE • CITY SPRINTS", true, _start_race))
	grid.add_child(_map_node("02  KARAJ", "HIGHWAY • CHECKPOINT RUN", true, _start_race))
	grid.add_child(_map_node("03  DAMAVAND", "MOUNTAIN PASS • DRIFT", true, _start_race))
	grid.add_child(_map_node("04  CHALUS ROAD", "FOREST ROUTE • LOCKED", false, Callable()))
	grid.add_child(_map_node("05  CASPIAN COAST", "SEASON 02 • LOCKED", false, Callable()))
	grid.add_child(_map_node("06  CENTRAL DESERT", "SEASON 03 • LOCKED", false, Callable()))
	page.add_child(_make_button("← BACK TO MAIN MENU", _show_home))

func _map_node(name_text: String, detail: String, unlocked: bool, action: Callable) -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(280, 86)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#1b3041") if unlocked else Color("#151c25")
	style.border_color = Color("#d49a45") if unlocked else Color("#39434e")
	style.set_border_width_all(1)
	panel.add_theme_stylebox_override("panel", style)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var title_label := Label.new()
	title_label.text = name_text
	title_label.add_theme_font_size_override("font_size", 19)
	column.add_child(title_label)
	var detail_label := Label.new()
	detail_label.text = detail
	detail_label.add_theme_font_size_override("font_size", 12)
	detail_label.add_theme_color_override("font_color", Color("#c0cbd5"))
	column.add_child(detail_label)
	if unlocked:
		var button := Button.new()
		button.text = "ENTER ROUTE  →"
		button.pressed.connect(action)
		column.add_child(button)
	return panel

func _confirm_exit() -> void:
	var dialog := ConfirmationDialog.new()
	dialog.title = "EXIT ROAD OF PERSIA?"
	dialog.dialog_text = "Your local settings are saved. Are you sure you want to exit?"
	dialog.confirmed.connect(func(): get_tree().quit())
	add_child(dialog)
	dialog.popup_centered()

func _show_radio() -> void:
	_clear_page()
	_title("PERSIAN MOTOR RADIO", "Original synthesized demo score — no commercial tracks are bundled.")
	var station := OptionButton.new()
	station.add_item("01  /  PERSIAN NIGHT DRIVE")
	station.add_item("02  /  ALBORZ AFTERGLOW")
	station.add_item("03  /  TEHRAN UNDERGROUND")
	station.selected = station_index
	station.item_selected.connect(_start_station)
	station.custom_minimum_size = Vector2(320, 44)
	page.add_child(station)
	radio_button = _make_button("PAUSE RADIO" if audio_player.playing else "PLAY RADIO", _toggle_radio, true)
	page.add_child(radio_button)
	var volume_label := Label.new()
	volume_label.text = "RADIO VOLUME"
	volume_label.add_theme_color_override("font_color", Color("#bdc9d4"))
	page.add_child(volume_label)
	var volume := HSlider.new()
	volume.min_value = 0.0
	volume.max_value = 1.0
	volume.step = 0.01
	volume.value = db_to_linear(audio_player.volume_db) if audio_player.volume_db > -79.0 else 0.7
	volume.custom_minimum_size.x = 320
	volume.value_changed.connect(_set_radio_volume)
	page.add_child(volume)
	page.add_child(_make_button("← BACK TO MAIN MENU", _show_home))

func _start_station(index: int) -> void:
	station_index = clampi(index, 0, TRACKS.size() - 1)
	var track: Dictionary = TRACKS[station_index]
	var sample_rate := 22050
	var duration := 8.0
	var frames := int(sample_rate * duration)
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for i in range(frames):
		var t := float(i) / sample_rate
		var chord_slot := int(t / 2.0) % 4
		var bass := sin(TAU * float(track.notes[chord_slot]) * t) * 0.13
		var pad := sin(TAU * float(track.notes[chord_slot]) * 2.0 * t) * 0.045
		var lead_frequency: float = track.lead[int(t * 1.5) % 4]
		var pulse := pow(maxf(0.0, sin(PI * fposmod(t * 1.5, 1.0))), 2.0)
		var lead := sin(TAU * lead_frequency * t) * pulse * 0.055
		var sample := clampf(bass + pad + lead, -0.8, 0.8)
		bytes.encode_s16(i * 2, int(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = frames
	stream.data = bytes
	audio_player.stream = stream
	audio_player.play()
	if radio_button:
		radio_button.text = "PAUSE RADIO"

func _toggle_radio() -> void:
	if audio_player.playing:
		audio_player.stop()
		radio_button.text = "PLAY RADIO"
	else:
		_start_station(station_index)

func _set_radio_volume(value: float) -> void:
	audio_player.volume_db = linear_to_db(maxf(value, 0.001))

func _show_settings() -> void:
	_clear_page()
	_title("GAME SETTINGS", "Driving, graphics and game help")
	var gyro := CheckBox.new()
	gyro.text = "GYROSCOPE STEERING (device sensor)"
	gyro.button_pressed = bool(settings.get_value("controls", "gyro", false))
	gyro.toggled.connect(func(value: bool): _save_setting("controls", "gyro", value))
	page.add_child(gyro)
	var sensitivity_label := Label.new()
	sensitivity_label.text = "STEERING SENSITIVITY"
	page.add_child(sensitivity_label)
	var sensitivity := HSlider.new()
	sensitivity.min_value = 0.5
	sensitivity.max_value = 1.5
	sensitivity.step = 0.05
	sensitivity.value = float(settings.get_value("controls", "sensitivity", 1.0))
	sensitivity.value_changed.connect(func(value: float): _save_setting("controls", "sensitivity", value))
	page.add_child(sensitivity)
	var quality := OptionButton.new()
	quality.add_item("PERFORMANCE  /  shadows off")
	quality.add_item("BALANCED  /  normal lighting")
	quality.add_item("QUALITY  /  full shadows")
	quality.selected = int(settings.get_value("graphics", "quality", 1))
	quality.item_selected.connect(func(value: int): _save_setting("graphics", "quality", value))
	page.add_child(quality)
	page.add_child(_make_button("GAME GUIDE  /  CONTROLS", _show_guide))
	page.add_child(_make_button("MAIN WORLD MAP", _show_map))
	page.add_child(_make_button("← BACK TO MAIN MENU", _show_home))

func _show_guide() -> void:
	_clear_page()
	_title("DRIVER'S GUIDE", "ROAD OF PERSIA • MOBILE CONTROLS")
	var guide := Label.new()
	guide.text = "STEERING\nHold the left and right buttons on the lower-left side of the screen.\n\nACCELERATE & BRAKE\nHold GAS to accelerate. Hold BRAKE to slow down or reverse. Both pedals are on the lower-right.\n\nNITRO BOOST\nHold NITRO while accelerating to spend the boost charge. Release to recharge.\n\nCAMERA\nTap CAMERA to cycle CHASE, CLOSE and HOOD views.\n\nGYROSCOPE\nEnable gyro steering in Settings if your phone sensor supports it.\n\nGARAGE & MAP\nChoose an R-Series car in Garage. The Season 01 map currently offers Tehran, Karaj and Damavand test routes."
	guide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	guide.add_theme_font_size_override("font_size", 17)
	guide.add_theme_color_override("font_color", Color("#d7e0e8"))
	page.add_child(guide)
	page.add_child(_make_button("← BACK TO SETTINGS", _show_settings))

func _save_setting(section: String, key: String, value: Variant) -> void:
	settings.set_value(section, key, value)
	settings.save("user://road_of_persia.cfg")

func _start_race() -> void:
	var race_path := "res://scenes/main.tscn"
	if not ResourceLoader.exists(race_path):
		push_error("Race scene missing: " + race_path)
		_show_race_error("RACE SCENE NOT FOUND", "The driving scene file is missing from this project package.")
		return
	var packed := load(race_path) as PackedScene
	if packed == null:
		push_error("Could not load race scene: " + race_path)
		_show_race_error("RACE SCENE FAILED TO LOAD", "Check the Godot error panel and project files.")
		return
	var result := get_tree().change_scene_to_packed(packed)
	if result != OK:
		push_error("Scene transition failed with error: " + str(result))
		_show_race_error("COULD NOT ENTER RACE", "Scene transition error: " + str(result))

func _show_race_error(title_text: String, detail_text: String) -> void:
	_clear_page()
	_title(title_text, detail_text)
	page.add_child(_make_button("RETRY START RACE", _start_race, true))
	page.add_child(_make_button("BACK TO MAIN MENU", _show_home))
