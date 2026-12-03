extends CanvasLayer
class_name RoadOfPersiaMenu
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
	_build_main_menu()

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
	panel.custom_minimum_size=Vector2(500,0)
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
	_button(stack,"START RACE",_start)
	_button(stack,"GARAGE / VEHICLE SELECT",_garage)
	_button(stack,"STORY MODE / MAIN MAP",_story)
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
	panel.custom_minimum_size=Vector2(650,0)
	center.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size=Vector2(650,590)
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
	b.custom_minimum_size=Vector2(0,50)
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
	var root := _page("GARAGE / گاراژ")
	var intro := Label.new()
	intro.text="انتخاب خودرو از مدل‌های موجود در مخزن. در صورت خطای فایل، مدل آزمایشی باقی می‌ماند."
	intro.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	root.add_child(intro)
	var cars := [["R-01 YUZ SPORT","res://یوز اسپرت .glb"],["R-01 YUZ TUNING","res://یوز تیونینگ .glb"],["R-02 ZANBOUR","res:// زنبور  (1).glb"],["R-03 SHAHIN","res:// شاهین .glb"],["R-04 GOLDEN EAGLE","res:// عقاب طلایی .glb"],["R-05 TURTLE","res:// لاک پشت .glb"],["R-06 MAGAS","res:// مگس .glb"],["R-07 MOSQUITO","res:// پشه .glb"],["R-08 VULTURE","res:// کرکس .glb"],["R-09 KOoh","res:// کوه .glb"],["R-10 BOAR","res:// گراز .glb"],["R-11 YUZ JS BACKUP","res://yuz.js"],["R-12 PALANG JS","res://palang.js"],["R-13 AGHRAB JS","res://aghrab.js"],["R-14 AHU JS","res://ahu.js"],["R-15 GORG JS","res://gorg.js"],["R-16 KHERS JS","res://khers.js"],["R-17 MORCHE JS","res://morche.js"],["R-18 NAHANG JS","res://nahang.js"],["R-19 SNOWP JS","res://snowp.js"],["R-20 ZANBOUR JS","res://zanbour.js"],["R-21 YUZ TUNING JS","res://yuzT.js"]]
	for item in cars:
		var label: String=item[0]
		var path: String=item[1]
		_button(root,label,func():
			var ok: bool=player.set_vehicle_model(path) if player else false
			_notice(label,"مدل بارگذاری شد." if ok else "بارگذاری ناموفق؛ مدل جایگزین فعال است.")
			)
	_button(root,"BACK TO MAIN MENU",_build_main_menu)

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
