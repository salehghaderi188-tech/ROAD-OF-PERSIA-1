extends Control

var skipped := false
var elapsed := 0.0
var audio_player: AudioStreamPlayer
var audio_playback: AudioStreamGeneratorPlayback
var audio_phase := 0.0
var logo: Label
var animal_title: Label
var animal_profile: Control
var skip_button: Button

func _ready():
	build_opening()
	build_audio()
	start_sequence()

func build_opening():
	var background := ColorRect.new()
	background.color = Color(0.008, 0.012, 0.022)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var glow := Polygon2D.new()
	glow.color = Color(0.95, 0.42, 0.12, 0.12)
	glow.polygon = PackedVector2Array([Vector2(250, 720), Vector2(760, 0), Vector2(1030, 720)])
	add_child(glow)
	var stripe := ColorRect.new()
	stripe.color = Color(0.91, 0.38, 0.12, 0.82)
	stripe.anchor_left = 0.5
	stripe.anchor_right = 0.5
	stripe.offset_left = -2
	stripe.offset_right = 2
	stripe.offset_top = 175
	stripe.offset_bottom = 520
	add_child(stripe)
	logo = Label.new()
	logo.text = "R-YUZ.GAME"
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	logo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	logo.add_theme_font_size_override("font_size", 56)
	logo.add_theme_color_override("font_color", Color.WHITE)
	logo.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	logo.offset_left = -340
	logo.offset_right = 340
	logo.offset_top = -128
	logo.offset_bottom = -36
	logo.modulate.a = 0.0
	add_child(logo)
	var studio := Label.new()
	studio.name = "Studio"
	studio.text = "STUDIO"
	studio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	studio.add_theme_font_size_override("font_size", 20)
	studio.add_theme_color_override("font_color", Color(0.95, 0.48, 0.22))
	studio.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	studio.offset_left = -220
	studio.offset_right = 220
	studio.offset_top = -28
	studio.offset_bottom = 12
	studio.modulate.a = 0.0
	add_child(studio)
	animal_profile = build_animal_profile()
	add_child(animal_profile)
	animal_title = Label.new()
	animal_title.text = "یوز ایرانی  •  سرعت، چابکی، ظرافت"
	animal_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	animal_title.add_theme_font_size_override("font_size", 24)
	animal_title.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	animal_title.offset_left = -360
	animal_title.offset_right = 360
	animal_title.offset_top = -150
	animal_title.offset_bottom = -105
	animal_title.modulate.a = 0.0
	add_child(animal_title)
	skip_button = Button.new()
	skip_button.text = "SKIP"
	skip_button.anchor_left = 1.0
	skip_button.anchor_right = 1.0
	skip_button.offset_left = -128
	skip_button.offset_right = -24
	skip_button.offset_top = 24
	skip_button.offset_bottom = 68
	skip_button.pressed.connect(skip_opening)
	add_child(skip_button)

func build_animal_profile() -> Control:
	var panel := Control.new()
	panel.name = "CheetahLeopardProfile"
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -250
	panel.offset_right = 250
	panel.offset_top = 30
	panel.offset_bottom = 230
	panel.modulate.a = 0.0
	var body := Polygon2D.new()
	body.color = Color(0.62, 0.46, 0.28)
	body.polygon = PackedVector2Array([Vector2(90, 120), Vector2(180, 88), Vector2(315, 112), Vector2(350, 148), Vector2(250, 155), Vector2(145, 170)])
	panel.add_child(body)
	var head := Polygon2D.new()
	head.color = Color(0.72, 0.56, 0.34)
	head.polygon = PackedVector2Array([Vector2(175, 86), Vector2(225, 42), Vector2(305, 56), Vector2(326, 100), Vector2(288, 128), Vector2(214, 118)])
	panel.add_child(head)
	var ear1 := Polygon2D.new()
	ear1.color = Color(0.42, 0.29, 0.18)
	ear1.polygon = PackedVector2Array([Vector2(218, 52), Vector2(224, 18), Vector2(252, 48)])
	panel.add_child(ear1)
	var ear2 := Polygon2D.new()
	ear2.color = Color(0.42, 0.29, 0.18)
	ear2.polygon = PackedVector2Array([Vector2(286, 53), Vector2(318, 24), Vector2(320, 72)])
	panel.add_child(ear2)
	var eye := Polygon2D.new()
	eye.color = Color(0.08, 0.045, 0.02)
	eye.polygon = PackedVector2Array([Vector2(255, 82), Vector2(270, 78), Vector2(278, 88), Vector2(260, 92)])
	panel.add_child(eye)
	var nose := Polygon2D.new()
	nose.color = Color(0.07, 0.04, 0.03)
	nose.polygon = PackedVector2Array([Vector2(304, 95), Vector2(326, 102), Vector2(306, 111)])
	panel.add_child(nose)
	var stripe_points := [
		[Vector2(205, 94), Vector2(248, 82)], [Vector2(198, 104), Vector2(238, 96)],
		[Vector2(192, 116), Vector2(230, 108)], [Vector2(245, 124), Vector2(270, 146)],
		[Vector2(282, 118), Vector2(308, 145)], [Vector2(150, 112), Vector2(190, 132)],
	]
	for pair in stripe_points:
		var stripe_line := Line2D.new()
		stripe_line.width = 5.0
		stripe_line.default_color = Color(0.12, 0.075, 0.04)
		stripe_line.points = PackedVector2Array([pair[0], pair[1]])
		panel.add_child(stripe_line)
	return panel

func build_audio():
	audio_player = AudioStreamPlayer.new()
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = 22050
	generator.buffer_length = 0.25
	audio_player.stream = generator
	add_child(audio_player)
	audio_player.play()
	audio_playback = audio_player.get_stream_playback() as AudioStreamGeneratorPlayback

func start_sequence():
	var fade_logo := create_tween()
	fade_logo.tween_property(logo, "modulate:a", 1.0, 1.0).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(0.8).timeout
	var studio_label := find_child("Studio", false)
	if studio_label:
		create_tween().tween_property(studio_label, "modulate:a", 1.0, 0.8)
	await get_tree().create_timer(1.0).timeout
	var animal_tween := create_tween()
	animal_tween.set_parallel(true)
	animal_tween.tween_property(animal_profile, "modulate:a", 1.0, 1.0)
	animal_tween.tween_property(animal_profile, "position:y", -10.0, 2.0)
	await get_tree().create_timer(1.2).timeout
	create_tween().tween_property(animal_title, "modulate:a", 1.0, 1.0)
	await get_tree().create_timer(3.2).timeout
	if not skipped:
		finish_opening()

func skip_opening():
	skipped = true
	finish_opening()

func finish_opening():
	var fade := create_tween()
	fade.set_parallel(true)
	fade.tween_property(self, "modulate:a", 0.0, 0.65)
	await get_tree().create_timer(0.65).timeout
	get_tree().change_scene_to_file("res://scenes/menu.tscn")

func _process(delta: float):
	elapsed += delta
	if audio_playback:
		var frames := audio_playback.get_frames_available()
		var sample_rate := 22050.0
		var notes := [65.41, 98.0, 130.81, 146.83, 130.81, 98.0, 73.42, 65.41]
		for frame in frames:
			var note_index := int(elapsed / 0.48) % notes.size()
			var local := fposmod(elapsed, 0.48) / 0.48
			var envelope := clampf(sin(local * PI) * 1.8, 0.0, 1.0)
			var sample := sin(audio_phase) * 0.045 * envelope
			audio_playback.push_frame(Vector2(sample, sample))
			audio_phase = fposmod(audio_phase + TAU * notes[note_index] / sample_rate, TAU)
