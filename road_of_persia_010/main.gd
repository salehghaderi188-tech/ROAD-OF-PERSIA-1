extends Control

# ROAD OF PERSIA 0.10 - simple illustrated launch preview.
# Screen 1: front-facing Persian cheetah + studio name.
# Screen 2: R-01 concept car in a mountain-road setting.
# Screen 3: main menu. A small original synthesized ambient theme plays throughout.

enum Screen { CHEETAH, CAR, MENU, GUIDE }
var screen: Screen = Screen.CHEETAH
var screen_clock := 0.0
var music_clock := 0.0
var music_player: AudioStreamPlayer
var music_playback
var music_stream: AudioStreamGenerator
var _font: Font

func _ready() -> void:
	_font = ThemeDB.fallback_font
	_build_music()
	queue_redraw()

func _build_music() -> void:
	music_stream = AudioStreamGenerator.new()
	music_stream.mix_rate = 22050.0
	music_stream.buffer_length = 0.6
	music_player = AudioStreamPlayer.new()
	music_player.stream = music_stream
	music_player.volume_db = -13.0
	add_child(music_player)
	music_player.play()
	music_playback = music_player.get_stream_playback()

func _process(delta: float) -> void:
	screen_clock += delta
	if screen == Screen.CHEETAH and screen_clock >= 3.2:
		_change_screen(Screen.CAR)
	elif screen == Screen.CAR and screen_clock >= 4.0:
		_change_screen(Screen.MENU)
	_fill_music()
	queue_redraw()

func _fill_music() -> void:
	if music_playback == null:
		return
	if not music_playback.can_push_buffer(512):
		return
	var rates := [110.0, 146.83, 164.81, 130.81]
	for i in range(512):
		var beat := int(floor(music_clock / 0.8)) % rates.size()
		var local_t := fmod(music_clock, 0.8)
		var envelope := minf(1.0, local_t * 5.0) * (0.72 + 0.28 * sin(local_t * PI / 0.8))
		var wave := sin(TAU * rates[beat] * music_clock) * 0.022
		wave += sin(TAU * rates[beat] * 0.5 * music_clock) * 0.012
		var sample := wave * envelope
		music_playback.push_frame(Vector2(sample, sample))
		music_clock += 1.0 / 22050.0

func _change_screen(next_screen: Screen) -> void:
	screen = next_screen
	screen_clock = 0.0
	queue_redraw()

func _draw() -> void:
	var s := get_viewport_rect().size
	var w := s.x
	var h := s.y
	if screen == Screen.CHEETAH:
		_draw_cheetah_intro(w, h)
	elif screen == Screen.CAR:
		_draw_car_intro(w, h)
	elif screen == Screen.MENU:
		_draw_menu(w, h)
	else:
		_draw_guide(w, h)

func _draw_cheetah_intro(w: float, h: float) -> void:
	_draw_gradient(w, h, Color(0.025, 0.045, 0.075), Color(0.16, 0.12, 0.09))
	# Soft horizon and distant mountain silhouettes.
	draw_colored_polygon(PackedVector2Array([Vector2(0,h*0.68),Vector2(w*0.18,h*0.34),Vector2(w*0.34,h*0.62),Vector2(w*0.52,h*0.28),Vector2(w*0.73,h*0.65),Vector2(w,h*0.38),Vector2(w,h),Vector2(0,h)]), Color(0.10,0.15,0.19))
	_draw_cheetah_face(Vector2(w*0.5,h*0.43), minf(w,h)*0.34)
	_draw_center("ROAD OF PERSIA", h*0.09, 34, Color(0.95,0.78,0.36), w)
	_draw_center("YUZ.GAME STUDIO", h*0.84, 30, Color(1.0,0.88,0.66), w)
	_draw_center("SPEED  •  AGILITY  •  FREEDOM", h*0.91, 15, Color(0.83,0.86,0.88), w)
	_draw_center("01  /  THE SPIRIT OF PERSIA", h*0.97, 12, Color(0.65,0.70,0.74), w)

func _draw_cheetah_face(c: Vector2, r: float) -> void:
	# Stylized front-facing cheetah illustration, drawn in-game from vector shapes.
	draw_circle(c + Vector2(-r*0.58,-r*0.62), r*0.30, Color(0.68,0.43,0.20))
	draw_circle(c + Vector2(r*0.58,-r*0.62), r*0.30, Color(0.68,0.43,0.20))
	draw_circle(c + Vector2(-r*0.58,-r*0.62), r*0.18, Color(0.08,0.07,0.07))
	draw_circle(c + Vector2(r*0.58,-r*0.62), r*0.18, Color(0.08,0.07,0.07))
	draw_colored_polygon(PackedVector2Array([c+Vector2(0,-r),c+Vector2(r*0.78,-r*0.45),c+Vector2(r*0.68,r*0.58),c+Vector2(0,r),c+Vector2(-r*0.68,r*0.58),c+Vector2(-r*0.78,-r*0.45)]), Color(0.82,0.59,0.31))
	draw_colored_polygon(PackedVector2Array([c+Vector2(-r*0.68,-r*0.45),c+Vector2(-r*0.28,-r*0.28),c+Vector2(-r*0.42,r*0.40),c+Vector2(-r*0.76,r*0.18)]), Color(0.18,0.13,0.11))
	draw_colored_polygon(PackedVector2Array([c+Vector2(r*0.68,-r*0.45),c+Vector2(r*0.28,-r*0.28),c+Vector2(r*0.42,r*0.40),c+Vector2(r*0.76,r*0.18)]), Color(0.18,0.13,0.11))
	# Eyes and nose.
	draw_circle(c+Vector2(-r*0.31,-r*0.12),r*0.105,Color(0.96,0.78,0.30))
	draw_circle(c+Vector2(r*0.31,-r*0.12),r*0.105,Color(0.96,0.78,0.30))
	draw_circle(c+Vector2(-r*0.31,-r*0.12),r*0.045,Color(0.04,0.04,0.04))
	draw_circle(c+Vector2(r*0.31,-r*0.12),r*0.045,Color(0.04,0.04,0.04))
	draw_colored_polygon(PackedVector2Array([c+Vector2(-r*0.13,r*0.27),c+Vector2(r*0.13,r*0.27),c+Vector2(0,r*0.40)]), Color(0.10,0.07,0.06))
	draw_arc(c+Vector2(0,r*0.35),r*0.20,0.15,PI-0.15,24,Color(0.10,0.07,0.06),maxf(2.0,r*0.025))
	for side in [-1.0,1.0]:
		for j in range(5):
			var p := c+Vector2(side*(r*0.48+float(j%2)*r*0.05),-r*0.02+float(j)*r*0.13)
			draw_circle(p,r*0.025,Color(0.12,0.08,0.06))

func _draw_car_intro(w: float, h: float) -> void:
	_draw_gradient(w,h,Color(0.025,0.06,0.12),Color(0.23,0.12,0.08))
	# Mountain valley, sunset and a sweeping road.
	draw_circle(Vector2(w*0.78,h*0.24),h*0.12,Color(1.0,0.67,0.32,0.9))
	draw_colored_polygon(PackedVector2Array([Vector2(0,h*0.62),Vector2(w*0.18,h*0.22),Vector2(w*0.38,h*0.62),Vector2(w*0.58,h*0.18),Vector2(w*0.78,h*0.62),Vector2(w,h*0.28),Vector2(w,h),Vector2(0,h)]),Color(0.12,0.19,0.22))
	draw_colored_polygon(PackedVector2Array([Vector2(0,h*0.72),Vector2(w*0.30,h*0.54),Vector2(w*0.55,h*0.72),Vector2(w*0.78,h*0.52),Vector2(w,h*0.70),Vector2(w,h),Vector2(0,h)]),Color(0.06,0.10,0.12))
	# Road foreground.
	draw_colored_polygon(PackedVector2Array([Vector2(w*0.36,h),Vector2(w*0.47,h*0.68),Vector2(w*0.61,h*0.68),Vector2(w*0.78,h)]),Color(0.10,0.11,0.12))
	for i in range(4):
		var yy := h*(0.75+float(i)*0.075)
		draw_line(Vector2(w*(0.54-float(i)*0.025),yy),Vector2(w*(0.55+float(i)*0.025),yy),Color(0.95,0.77,0.43),3.0)
	_draw_sports_car(Vector2(w*0.51,h*0.70),minf(w,h)*0.42)
	_draw_center("R-01  YUZ",h*0.09,34,Color(1.0,0.76,0.28),w)
	_draw_center("BUILT FOR THE ROADS OF PERSIA",h*0.16,16,Color(0.94,0.94,0.92),w)
	_draw_center("02  /  FIND YOUR ROAD",h*0.96,12,Color(0.75,0.79,0.82),w)

func _draw_sports_car(c: Vector2, r: float) -> void:
	# Original low-poly supercar concept silhouette.
	draw_circle(c+Vector2(-r*0.48,r*0.40),r*0.16,Color(0.025,0.03,0.04))
	draw_circle(c+Vector2(r*0.52,r*0.40),r*0.16,Color(0.025,0.03,0.04))
	draw_circle(c+Vector2(-r*0.48,r*0.40),r*0.085,Color(0.72,0.55,0.25))
	draw_circle(c+Vector2(r*0.52,r*0.40),r*0.085,Color(0.72,0.55,0.25))
	draw_colored_polygon(PackedVector2Array([c+Vector2(-r*0.95,r*0.25),c+Vector2(-r*0.68,-r*0.02),c+Vector2(-r*0.20,-r*0.23),c+Vector2(r*0.34,-r*0.18),c+Vector2(r*0.78,r*0.02),c+Vector2(r*0.98,r*0.25),c+Vector2(r*0.80,r*0.42),c+Vector2(-r*0.82,r*0.42)]),Color(0.83,0.28,0.07))
	draw_colored_polygon(PackedVector2Array([c+Vector2(-r*0.48,-r*0.06),c+Vector2(-r*0.17,-r*0.20),c+Vector2(r*0.27,-r*0.16),c+Vector2(r*0.54,r*0.03),c+Vector2(-r*0.42,r*0.05)]),Color(0.06,0.13,0.19))
	draw_line(c+Vector2(-r*0.83,r*0.18),c+Vector2(-r*0.48,r*0.12),Color(0.25,0.85,1.0),5.0)
	draw_line(c+Vector2(r*0.58,r*0.12),c+Vector2(r*0.88,r*0.19),Color(0.25,0.85,1.0),5.0)
	draw_line(c+Vector2(-r*0.22,r*0.28),c+Vector2(r*0.70,r*0.28),Color(1.0,0.68,0.24),3.0)
	_draw_center("R",c.y+r*0.19,22,Color(1.0,0.83,0.35),get_viewport_rect().size.x)

func _draw_menu(w: float, h: float) -> void:
	_draw_gradient(w,h,Color(0.018,0.03,0.05),Color(0.08,0.10,0.13))
	_draw_sports_car(Vector2(w*0.72,h*0.65),minf(w,h)*0.36)
	_draw_center("ROAD OF PERSIA",h*0.13,42,Color(0.97,0.76,0.31),w)
	_draw_center("جاده‌های پارس  —  نبض آسفالت",h*0.20,22,Color(0.94,0.94,0.92),w)
	_draw_button(Rect2(w*0.08,h*0.34,w*0.34,h*0.105),"START DRIVE",Color(0.70,0.25,0.08))
	_draw_button(Rect2(w*0.08,h*0.49,w*0.34,h*0.105),"STORY MODE",Color(0.18,0.24,0.30))
	_draw_button(Rect2(w*0.08,h*0.64,w*0.34,h*0.105),"GARAGE",Color(0.18,0.24,0.30))
	_draw_button(Rect2(w*0.08,h*0.79,w*0.34,h*0.105),"GAME GUIDE",Color(0.18,0.24,0.30))
	_draw_center("PREVIEW BUILD 0.10  •  GODOT 4",h*0.97,12,Color(0.68,0.72,0.76),w)

func _draw_guide(w: float, h: float) -> void:
	_draw_gradient(w,h,Color(0.02,0.04,0.07),Color(0.10,0.13,0.17))
	_draw_center("GAME GUIDE",h*0.15,38,Color(1.0,0.78,0.34),w)
	_draw_center("This build is a launch-screen and menu preview.",h*0.34,20,Color.WHITE,w)
	_draw_center("Driving, the full 3D world and garage are planned next.",h*0.43,18,Color(0.82,0.86,0.90),w)
	_draw_center("Tap anywhere to return",h*0.82,18,Color(1.0,0.78,0.34),w)

func _draw_gradient(w: float, h: float, top: Color, bottom: Color) -> void:
	draw_rect(Rect2(0,0,w,h),top)
	for i in range(24):
		var t := float(i)/23.0
		draw_rect(Rect2(0,h*t,w,h/23.0+1.0),top.lerp(bottom,t))

func _draw_center(text_value: String, y: float, size: int, color: Color, width: float) -> void:
	if _font:
		draw_string(_font,Vector2(0,y),text_value,HORIZONTAL_ALIGNMENT_CENTER,width,size,color)

func _draw_button(rect: Rect2, label: String, color: Color) -> void:
	draw_rect(rect,Color(0.02,0.025,0.03,0.75),true,10.0)
	draw_rect(rect,color,false,3.0)
	if _font:
		draw_string(_font,Vector2(rect.position.x,rect.position.y+rect.size.y*0.66),label,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,20,Color.WHITE)

func _input(event: InputEvent) -> void:
	var pressed := false
	var point := Vector2.ZERO
	if event is InputEventScreenTouch and event.pressed:
		pressed = true
		point = event.position
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pressed = true
		point = event.position
	if not pressed:
		return
	var s := get_viewport_rect().size
	if screen == Screen.CHEETAH or screen == Screen.CAR:
		_change_screen(Screen.MENU)
	elif screen == Screen.GUIDE:
		_change_screen(Screen.MENU)
	elif screen == Screen.MENU:
		if Rect2(s.x*0.08,s.y*0.34,s.x*0.34,s.y*0.105).has_point(point):
			_change_screen(Screen.GUIDE)
		elif Rect2(s.x*0.08,s.y*0.79,s.x*0.34,s.y*0.105).has_point(point):
			_change_screen(Screen.GUIDE)
		else:
			_change_screen(Screen.GUIDE)
	queue_redraw()
