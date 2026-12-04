extends Node3D

const VEHICLES := [
	{"name":"یوز اسپرت","class":"اسپرت","path":"res:// یوز اسپرت .glb","power":"420 hp","drive":"RWD","speed":"310 km/h"},
	{"name":"یوز تیونینگ","class":"اسپرت تیونینگ","path":"res:// یوز تیونینگ .glb","power":"520 hp","drive":"RWD","speed":"335 km/h"},
	{"name":"شاهین","class":"اسپرت","path":"res:// شاهین .glb","power":"390 hp","drive":"AWD","speed":"295 km/h"},
	{"name":"عقاب طلایی","class":"سوپراسپرت","path":"res:// عقاب طلایی .glb","power":"610 hp","drive":"AWD","speed":"350 km/h"},
	{"name":"لاک پشت","class":"آفرود","path":"res:// لاک پشت .glb","power":"280 hp","drive":"4WD","speed":"220 km/h"},
	{"name":"گراز","class":"آفرود","path":"res:// گراز .glb","power":"360 hp","drive":"4WD","speed":"245 km/h"},
	{"name":"کرکس","class":"کراس‌اور","path":"res:// کرکس .glb","power":"330 hp","drive":"AWD","speed":"265 km/h"},
	{"name":"کوه","class":"آفرود","path":"res:// کوه .glb","power":"310 hp","drive":"4WD","speed":"230 km/h"},
	{"name":"زنبور","class":"شهری","path":"res:// زنبور  (1).glb","power":"190 hp","drive":"FWD","speed":"210 km/h"},
	{"name":"مگس","class":"شهری","path":"res:// مگس .glb","power":"160 hp","drive":"FWD","speed":"195 km/h"},
	{"name":"پشه","class":"شهری","path":"res:// پشه .glb","power":"145 hp","drive":"FWD","speed":"185 km/h"}
]
var preview_root: Node3D
var selected := 0
var info_label: Label
var title_label: Label
var tune_label: Label
var tune_level := 0
var tuning_config := ConfigFile.new()

func _ready() -> void:
	_build_preview_world()
	_build_interface()
	_show_vehicle(0)

func _build_preview_world() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.025, 0.04, 0.065)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.68, 0.78)
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = env
	add_child(world)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-35, -25, 0)
	light.shadow_enabled = true
	add_child(light)
	var fill := OmniLight3D.new()
	fill.position = Vector3(-4, 4, 3)
	fill.light_energy = 1.4
	fill.omni_range = 18.0
	add_child(fill)
	var floor := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60, 60)
	floor.mesh = plane
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.075, 0.085, 0.105)
	floor_mat.roughness = 0.72
	floor.material_override = floor_mat
	floor.position.y = -0.1
	add_child(floor)
	var camera := Camera3D.new()
	camera.position = Vector3(6.2, 3.1, 8.2)
	camera.look_at(Vector3(0, 1.0, 0), Vector3.UP)
	camera.current = true
	add_child(camera)
	preview_root = Node3D.new()
	preview_root.name = "VehiclePreview"
	add_child(preview_root)

func _build_interface() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
	var header := Label.new()
	header.text = "ROAD OF PERSIA  |  گاراژ"
	header.position = Vector2(28, 18)
	header.add_theme_font_size_override("font_size", 28)
	root.add_child(header)
	var list_panel := PanelContainer.new()
	list_panel.position = Vector2(24, 76)
	list_panel.size = Vector2(310, 590)
	root.add_child(list_panel)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 8)
	list_panel.add_child(list)
	var list_title := Label.new()
	list_title.text = "انتخاب خودرو"
	list_title.add_theme_font_size_override("font_size", 22)
	list.add_child(list_title)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(285, 500)
	list.add_child(scroll)
	var buttons := VBoxContainer.new()
	buttons.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(buttons)
	for i in range(VEHICLES.size()):
		var item: Dictionary = VEHICLES[i]
		var button := Button.new()
		button.text = "%s   |   %s" % [item["name"], item["class"]]
		button.custom_minimum_size.y = 48
		button.add_theme_font_size_override("font_size", 17)
		button.pressed.connect(_show_vehicle.bind(i))
		buttons.add_child(button)
	var details := PanelContainer.new()
	details.anchor_left = 1.0
	details.anchor_right = 1.0
	details.position = Vector2(-360, 82)
	details.size = Vector2(330, 300)
	root.add_child(details)
	var detail_col := VBoxContainer.new()
	details.add_child(detail_col)
	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 25)
	detail_col.add_child(title_label)
	info_label = Label.new()
	info_label.add_theme_font_size_override("font_size", 18)
	detail_col.add_child(info_label)
	var tune_title := Label.new()
	tune_title.text = "تیونینگ عملکرد"
	tune_title.add_theme_font_size_override("font_size", 20)
	detail_col.add_child(tune_title)
	tune_label = Label.new()
	detail_col.add_child(tune_label)
	var tune_button := Button.new()
	tune_button.text = "افزایش مرحله تیونینگ"
	tune_button.custom_minimum_size.y = 52
	tune_button.add_theme_font_size_override("font_size", 18)
	tune_button.pressed.connect(_upgrade_tuning)
	detail_col.add_child(tune_button)
	var back := Button.new()
	back.text = "بازگشت به بازی"
	back.position = Vector2(28, 680)
	back.custom_minimum_size = Vector2(210, 58)
	back.add_theme_font_size_override("font_size", 19)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main.tscn"))
	root.add_child(back)

func _show_vehicle(index: int) -> void:
	selected = clampi(index, 0, VEHICLES.size() - 1)
	if tuning_config.load("user://vehicle_tuning.cfg") == OK:
		tune_level = int(tuning_config.get_value("tuning", VEHICLES[selected]["path"], 0))
	else:
		tune_level = 0
	for child in preview_root.get_children():
		child.queue_free()
	var item: Dictionary = VEHICLES[selected]
	title_label.text = item["name"] + "  |  " + item["class"]
	info_label.text = "قدرت: %s\nمحور محرک: %s\nسرعت نهایی هدف: %s" % [item["power"], item["drive"], item["speed"]]
	tune_label.text = "مرحله %d  |  تنظیم آزمایشی عملکرد" % tune_level
	var model_path: String = item["path"]
	if ResourceLoader.exists(model_path):
		var resource = load(model_path)
		if resource is PackedScene:
			var model = resource.instantiate()
			preview_root.add_child(model)
			_fit_model(model)
	else:
		var missing := Label.new()
		missing.text = "مدل سه‌بعدی در مسیر ثبت‌شده پیدا نشد"
		var fallback := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(2, 1, 4)
		fallback.mesh = mesh
		preview_root.add_child(fallback)

func _fit_model(model: Node3D) -> void:
	var box := _bounds(model)
	if box.size.length() < 0.01:
		return
	var factor := 4.2 / maxf(box.size.x, maxf(box.size.y, box.size.z))
	model.scale = Vector3.ONE * factor
	var fitted := _bounds(model)
	model.position -= fitted.position + fitted.size * 0.5
	model.position.y += 0.55

func _bounds(node: Node) -> AABB:
	var box := AABB()
	var has_bounds := false
	for child in node.get_children():
		if child is MeshInstance3D and child.mesh:
			var child_box: AABB = child.get_aabb().transformed(child.transform)
			box = child_box if not has_bounds else box.merge(child_box)
			has_bounds = true
		elif child is Node3D:
			var child_box: AABB = _bounds(child)
			if child_box.size.length() > 0.001:
				var transformed: AABB = child_box.transformed((child as Node3D).transform)
				box = transformed if not has_bounds else box.merge(transformed)
				has_bounds = true
	return box

func _upgrade_tuning() -> void:
	tune_level = mini(tune_level + 1, 5)
	tuning_config.set_value("tuning", VEHICLES[selected]["path"], tune_level)
	tuning_config.save("user://vehicle_tuning.cfg")
	tune_label.text = "مرحله %d  |  ارتقای ذخیره‌شده موتور و سرعت" % tune_level
