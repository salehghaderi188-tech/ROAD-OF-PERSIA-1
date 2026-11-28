extends Node3D

const PLAYER_CAR = preload("res://scripts/player_car.gd")
var player: PlayerCar
var camera: Camera3D
var camera_rig: Node3D
var speed_label: Label
var nitro_label: Label
var menu_layer: CanvasLayer
var hud_layer: CanvasLayer
var intro_layer: CanvasLayer
var intro_shade: ColorRect
var intro_title: Label
var intro_subtitle: Label
var panel_layer: CanvasLayer
var day_light: DirectionalLight3D
var audio_player: AudioStreamPlayer
var audio_playback: AudioStreamGeneratorPlayback
var audio_phase := 0.0
var intro_time := 0.0
var intro_active := true
var race_active := false
var camera_mode := 0
var time_of_day := 0.28

func _ready() -> void:
	_setup_input()
	_build_environment()
	_build_test_road()
	_spawn_player()
	_build_audio()
	_build_menu()
	_build_hud()
	_start_intro()

func _process(delta: float) -> void:
	time_of_day = fposmod(time_of_day + delta * 0.002, 1.0)
	if day_light:
		var a := time_of_day * TAU
		day_light.rotation.x = a
		day_light.light_energy = clampf(0.18 + maxf(0.0, sin(a)) * 1.25, 0.12, 1.4)
	if intro_active:
		intro_time += delta
		var a := Vector3(8.8, 1.9, 0.45)
		var b := Vector3(5.5, 2.8, -5.5)
		var c := Vector3(-5.2, 2.4, 6.2)
		var target := a
		if intro_time > 3.6 and intro_time <= 7.0:
			target = a.lerp(b, clampf((intro_time - 3.6) / 3.4, 0.0, 1.0))
		elif intro_time > 7.0:
			target = b.lerp(c, clampf((intro_time - 7.0) / 2.2, 0.0, 1.0))
		camera.position = camera.position.lerp(target, minf(1.0, delta * 1.8))
		camera.look_at(player.global_position + Vector3(0, 0.9, 0), Vector3.UP)
		if intro_shade: intro_shade.color.a = 1.0 - clampf(intro_time / 2.0, 0.0, 1.0)
		if intro_title: intro_title.modulate.a = clampf((intro_time - 0.7) / 1.2, 0.0, 1.0)
		if intro_subtitle: intro_subtitle.modulate.a = clampf((intro_time - 2.0) / 1.0, 0.0, 1.0)
		if intro_time >= 10.0: _finish_intro()
	if player and speed_label:
		speed_label.text = "%03d KM/H" % int(absf(player.speed_value) * 3.6)
		nitro_label.text = "NITRO  %d%%" % int(player.nitro_amount)
	_fill_audio()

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

func _add_key_action(action_name: String, keycode: Key) -> void:
	if not InputMap.has_action(action_name): InputMap.add_action(action_name)
	var e := InputEventKey.new()
	e.physical_keycode = keycode
	InputMap.action_add_event(action_name, e)

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("#14283b")
	sm.sky_horizon_color = Color("#d29a68")
	sm.ground_bottom_color = Color("#101820")
	sm.ground_horizon_color = Color("#6d5546")
	sky.sky_material = sm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#8b9ba8")
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color("#b68a6b")
	env.fog_density = 0.002
	world.environment = env
	add_child(world)
	day_light = DirectionalLight3D.new()
	day_light.rotation_degrees = Vector3(-35, -25, 0)
	day_light.light_color = Color("#ffe0b8")
	day_light.shadow_enabled = true
	add_child(day_light)

func _build_test_road() -> void:
	_add_static_box("Asphalt", Vector3(0, -0.18, -65), Vector3(18, 0.35, 260), Color("#252a30"))
	_add_static_box("Left_Shoulder", Vector3(-10, -0.1, -65), Vector3(2, 0.5, 260), Color("#55534a"))
	_add_static_box("Right_Shoulder", Vector3(10, -0.1, -65), Vector3(2, 0.5, 260), Color("#55534a"))
	for z in range(-190, 40, 12):
		_add_visual_box("Lane_Mark", Vector3(0, 0.015, z), Vector3(0.18, 0.025, 5.5), Color("#d6d0bc"))
	for side in [-1.0, 1.0]:
		for i in range(18):
			var z := -i * 14.0
			var h := 12.0 + float((i * 7) % 17)
			_add_visual_box("Alborz_Ridge", Vector3(side * (22.0 + float(i % 3) * 7.0), h * 0.5 - 1.0, z - 20), Vector3(18, h, 24), Color("#343c40"))
			if i % 3 == 0:
				_add_visual_box("Tehran_Block", Vector3(side * 17.0, 2.2, z), Vector3(5, 5, 7), Color("#596066"))

func _add_static_box(label: String, pos: Vector3, dimensions: Vector3, tint: Color) -> void:
	var body := StaticBody3D.new()
	body.name = label
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mi.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mi.material_override = mat
	body.add_child(mi)
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	cs.shape = shape
	body.add_child(cs)
	body.position = pos
	add_child(body)

func _add_visual_box(label: String, pos: Vector3, dimensions: Vector3, tint: Color) -> void:
	var mi := MeshInstance3D.new()
	mi.name = label
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mi.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mi.material_override = mat
	mi.position = pos
	add_child(mi)

func _spawn_player() -> void:
	player = PLAYER_CAR.new() as PlayerCar
	player.name = "YUZ_R01_IRANIAN_CHEETAH"
	player.position = Vector3(0, 1.2, 0)
	add_child(player)
	camera_rig = Node3D.new()
	camera_rig.name = "CinematicCameraRig"
	player.add_child(camera_rig)
	camera = Camera3D.new()
	camera.position = Vector3(8.8, 1.9, 0.45)
	camera.fov = 50
	camera.current = true
	camera_rig.add_child(camera)
	camera.look_at(player.global_position + Vector3(0, 0.9, 0), Vector3.UP)

func _build_audio() -> void:
	audio_player = AudioStreamPlayer.new()
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = 22050
	gen.buffer_length = 0.22
	audio_player.stream = gen
	audio_player.volume_db = -13
	add_child(audio_player)
	audio_player.play()
	audio_playback = audio_player.get_stream_playback() as AudioStreamGeneratorPlayback

func _fill_audio() -> void:
	if audio_playback == null: return
	var frames := audio_playback.get_frames_available()
	var speed := absf(player.speed_value) if player else 0.0
	while frames > 0:
		var pad := sin(audio_phase * 0.67) * 0.012 + sin(audio_phase) * 0.010 + sin(audio_phase * 1.34) * 0.008
		var engine := sin(audio_phase * (1.0 + speed * 0.012)) * (0.012 + speed * 0.0007)
		var pulse := sin(audio_phase * 0.5) * 0.008
		var sample := clampf(pad + engine + pulse, -0.12, 0.12)
		audio_playback.push_frame(Vector2(sample, sample))
		audio_phase = fposmod(audio_phase + TAU * 82.0 / 22050.0, TAU * 1000.0)
		frames -= 1

func _build_menu() -> void:
	menu_layer = CanvasLayer.new()
	menu_layer.layer = 5
	add_child(menu_layer)
	var bg := ColorRect.new()
	bg.color = Color(0.025, 0.035, 0.055, 0.76)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(bg)
	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_CENTER)
	root.position = Vector2(-230, -275)
	root.size = Vector2(460, 550)
	root.add_theme_constant_override("separation", 10)
	bg.add_child(root)
	var eyebrow := _label("SEASON 01  •  TEHRAN & ALBORZ  /  BUILD 0.6", 12, Color("#c99a62"))
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(eyebrow)
	var title := _label("ROAD OF PERSIA", 36, Color("#f3f0eb"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(title)
	var sub := _label("YUZ.GAME STUDIO  •  جاده‌های پارس — نبض آسفالت", 13, Color("#c99a62"))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(sub)
	var gap := Control.new()
	gap.custom_minimum_size.y = 14
	root.add_child(gap)
	_menu_button(root, "START RACE", _start_race)
	_menu_button(root, "STORY MODE", func(): _show_panel("SEASON 01 / THE FIRST SIGNAL", "تهران، نیمه‌شب. یک پیام رمزگذاری‌شده از جاده چالوس دریافت می‌شود. رانندگان ناشناس مسیرهای مخفی البرز را کنترل می‌کنند."))
	_menu_button(root, "GARAGE / VEHICLE SELECT", func(): _show_panel("YUZ R-SERIES GARAGE", "YUZ R-01 / STREET SPORT\nطراحی الهام‌گرفته از یوز ایرانی؛ کوپه اسپرت موتور توربو."))
	_menu_button(root, "RADIO / MUSIC", func(): _show_panel("ROAD RADIO", "موسیقی سینث‌سینمایی و صدای موتور به‌صورت زنده تولید می‌شوند."))
	_menu_button(root, "SETTINGS", func(): _show_panel("SETTINGS / GUIDE", "کنترل لمسی: چپ و راست در سمت چپ؛ گاز، ترمز و نیترو در سمت راست. CAM زاویه دوربین را تغییر می‌دهد. MAP: مسیر آزمایشی تهران و البرز."))
	_menu_button(root, "EXIT", func(): get_tree().quit())

func _build_hud() -> void:
	hud_layer = CanvasLayer.new()
	hud_layer.layer = 3
	add_child(hud_layer)
	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 22
	top.offset_top = 18
	top.offset_right = -22
	hud_layer.add_child(top)
	speed_label = _label("000 KM/H", 27, Color.WHITE)
	top.add_child(speed_label)
	nitro_label = _label("NITRO 100%", 15, Color("#c99a62"))
	top.add_child(nitro_label)
	var cam_btn := Button.new()
	cam_btn.text = "CAM"
	cam_btn.pressed.connect(_cycle_camera)
	top.add_child(cam_btn)
	var pause := Button.new()
	pause.text = "Ⅱ"
	pause.pressed.connect(_pause_to_menu)
	top.add_child(pause)
	_add_touch_button(hud_layer, "◀", Vector2(26, -110), "steer_left")
	_add_touch_button(hud_layer, "▶", Vector2(118, -110), "steer_right")
	_add_touch_button(hud_layer, "BRAKE", Vector2(-270, -110), "brake")
	_add_touch_button(hud_layer, "GAS", Vector2(-178, -110), "accelerate")
	_add_touch_button(hud_layer, "NITRO", Vector2(-178, -198), "nitro")
	hud_layer.visible = false

func _add_touch_button(layer: CanvasLayer, caption: String, offset: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(82, 72)
	button.anchor_left = 0.0 if offset.x >= 0 else 1.0
	button.anchor_right = button.anchor_left
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = offset
	button.modulate = Color(1, 1, 1, 0.82)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	layer.add_child(button)

func _start_intro() -> void:
	menu_layer.visible = false
	intro_layer = CanvasLayer.new()
	intro_layer.layer = 12
	add_child(intro_layer)
	intro_shade = ColorRect.new()
	intro_shade.color = Color.BLACK
	intro_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_layer.add_child(intro_shade)
	var stack := VBoxContainer.new()
	stack.set_anchors_preset(Control.PRESET_CENTER)
	stack.position = Vector2(-330, -55)
	stack.size = Vector2(660, 110)
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 10)
	intro_layer.add_child(stack)
	intro_title = _label("YUZ  /  THE IRANIAN CHEETAH", 27, Color("#e8c18a"))
	intro_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(intro_title)
	intro_subtitle = _label("A NEW LEGEND IS BORN  •  ROAD OF PERSIA", 13, Color("#f1eee8"))
	intro_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(intro_subtitle)
	var hint := _label("TAP TO SKIP INTRO", 10, Color("#8995a3"))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(hint)

func _input(event: InputEvent) -> void:
	if intro_active and ((event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed)):
		_finish_intro()

func _finish_intro() -> void:
	if not intro_active: return
	intro_active = false
	if intro_layer: intro_layer.queue_free()
	intro_layer = null
	intro_shade = null
	camera.position = Vector3(8.2, 2.2, 0.3)
	camera.look_at(player.global_position + Vector3(0, 0.9, 0), Vector3.UP)
	menu_layer.visible = true

func _start_race() -> void:
	intro_active = false
	menu_layer.visible = false
	hud_layer.visible = true
	race_active = true
	player.position = Vector3(0, 1.2, 0)
	player.speed_value = 0.0
	camera.position = Vector3(0, 3.5, 8.5)
	camera.look_at(player.global_position + Vector3(0, 0.9, -3.5), Vector3.UP)

func _pause_to_menu() -> void:
	race_active = false
	Input.action_release("accelerate")
	Input.action_release("brake")
	Input.action_release("nitro")
	menu_layer.visible = true
	hud_layer.visible = false

func _show_panel(title_text: String, body_text: String) -> void:
	if panel_layer: panel_layer.queue_free()
	panel_layer = CanvasLayer.new()
	panel_layer.layer = 8
	add_child(panel_layer)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.72)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel_layer.add_child(shade)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-220, -130)
	panel.size = Vector2(440, 260)
	shade.add_child(panel)
	var col := VBoxContainer.new()
	panel.add_child(col)
	var heading := _label(title_text, 22, Color("#c99a62"))
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(heading)
	var body := _label(body_text, 15, Color("#e2e5e8"))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size.y = 110
	col.add_child(body)
	var back := Button.new()
	back.text = "BACK"
	back.pressed.connect(_close_panel)
	col.add_child(back)

func _close_panel() -> void:
	if panel_layer: panel_layer.queue_free()
	panel_layer = null

func _cycle_camera() -> void:
	camera_mode = (camera_mode + 1) % 3
	var positions := [Vector3(0, 3.5, 8.5), Vector3(0, 2.0, 5.0), Vector3(0, 1.3, -0.3)]
	camera.position = positions[camera_mode]
	camera.look_at(player.global_position + Vector3(0, 0.9, -3.5), Vector3.UP)

func _label(text_value: String, size: int, tint: Color) -> Label:
	var l := Label.new()
	l.text = text_value
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", tint)
	return l

func _menu_button(parent: Control, caption: String, action: Callable) -> void:
	var b := Button.new()
	b.text = caption
	b.custom_minimum_size = Vector2(0, 52)
	b.add_theme_font_size_override("font_size", 17)
	b.pressed.connect(action)
	parent.add_child(b)
