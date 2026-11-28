extends Control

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

func _ready() -> void:
	_load_settings()
	_build_background()
	_build_shell()
	_show_intro()
	_start_station(0)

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
	mark.modulate.a = 0.0
	var tween := create_tween()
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
	edition.text = "SEASON 01  •  TEHRAN & ALBORZ     /     BUILD 0.4"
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
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(center)
	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 14)
	center.add_child(stack)
	var title := Label.new()
	title.text = "ROAD OF PERSIA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 54)
	title.add_theme_color_override("font_color", Color("#f5f2ed"))
	stack.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "YUZ.GAME STUDIO   •   جاده‌های پارس — نبض آسفالت"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 20)
	subtitle.add_theme_color_override("font_color", Color("#d7a36e"))
	stack.add_child(subtitle)
	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(360, 2)
	divider.color = Color("#9b603f")
	divider.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stack.add_child(divider)
	stack.add_child(_make_button("START RACE   →", _start_race, true))
	stack.add_child(_make_button("STORY MODE", _show_story))
	stack.add_child(_make_button("GARAGE  /  VEHICLE SELECT", _show_garage))
	stack.add_child(_make_button("RADIO  /  MUSIC", _show_radio))
	stack.add_child(_make_button("SETTINGS", _show_settings))
	var footer := Label.new()
	footer.text = "SEASON 01  •  TEHRAN & ALBORZ  •  R-SERIES MOTORSPORT"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 13)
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
	_title("R-SERIES GARAGE", "Choose a vehicle concept. Production 3D vehicle models are the next art milestone.")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 28)
	page.add_child(row)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 300
	row.add_child(left)
	for i in range(CARS.size()):
		var car: Dictionary = CARS[i]
		left.add_child(_make_button("%02d   %s" % [i + 1, car.name], func(): _select_car(i), i == selected_car))
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(right)
	var visual := PanelContainer.new()
	visual.custom_minimum_size = Vector2(0, 220)
	var visual_style := StyleBoxFlat.new()
	visual_style.bg_color = Color("#142536")
	visual_style.border_color = Color("#52657a")
	visual_style.set_border_width_all(1)
	visual.add_theme_stylebox_override("panel", visual_style)
	right.add_child(visual)
	var silhouette := Label.new()
	silhouette.text = "R"
	silhouette.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	silhouette.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	silhouette.add_theme_font_size_override("font_size", 100)
	silhouette.add_theme_color_override("font_color", Color("#d28a58"))
	visual.add_child(silhouette)
	car_info = Label.new()
	car_info.add_theme_font_size_override("font_size", 17)
	car_info.add_theme_color_override("font_color", Color("#e8edf2"))
	right.add_child(car_info)
	_update_car_info()
	page.add_child(_make_button("← BACK TO MAIN MENU", _show_home))

func _select_car(index: int) -> void:
	selected_car = index
	_show_garage()

func _update_car_info() -> void:
	var car: Dictionary = CARS[selected_car]
	car_info.text = "%s\n%s\n\nPOWER       %s\nTOP SPEED   %s\nDRIVETRAIN  %s\n\n%s" % [car.name, car.class, car.power, car.top, car.drive, car.desc]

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
	_title("DRIVING SETTINGS", "Mobile-first controls. Changes are saved on this device.")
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
	quality.add_item("PERFORMANCE")
	quality.add_item("BALANCED")
	quality.add_item("QUALITY")
	quality.selected = int(settings.get_value("graphics", "quality", 1))
	quality.item_selected.connect(func(value: int): _save_setting("graphics", "quality", value))
	page.add_child(quality)
	page.add_child(_make_button("← BACK TO MAIN MENU", _show_home))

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
