extends Control

var idx: int = 0
var lang: String = "fa"
var model_root: Node3D
var display_root: Node3D
var info: Label
var credits_label: Label
var select_button: Button
var car_grid: GridContainer
var active_class: String = "ALL"
var car_buttons: Array[Button] = []
var class_buttons: Array[Button] = []
var viewport_3d: SubViewport

const CLASS_FILTERS := ["ALL", "SPORT", "TUNED SPORT", "COUPE", "OFF-ROAD", "CITY"]

func _ready() -> void:
	lang = GameManager.language
	idx = clampi(GameManager.selected_car, 0, CarCatalog.CARS.size() - 1)
	build_world()
	make_ui()
	show_car()

func _process(delta: float) -> void:
	if display_root:
		display_root.rotate_y(delta * 0.32)

func t(fa: String, en: String) -> String:
	return fa if lang == "fa" else en

func make_ui() -> void:
	var background := ColorRect.new()
	background.color = Color(0.012, 0.02, 0.034)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 8)
	add_child(root)

	var header := HBoxContainer.new()
	header.custom_minimum_size.y = 58
	header.add_theme_constant_override("separation", 12)
	root.add_child(header)
	var title := Label.new()
	title.text = "R-YUZ.GAME  /  " + t("گاراژ حرفه‌ای", "PERFORMANCE GARAGE")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 25)
	title.add_theme_color_override("font_color", Color(0.9, 0.93, 0.98))
	header.add_child(title)
	var back := Button.new()
	back.text = t("بازگشت به منو", "BACK TO MENU")
	back.custom_minimum_size = Vector2(150, 42)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/menu.tscn"))
	header.add_child(back)

	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 10)
	root.add_child(body)

	var left := PanelContainer.new()
	left.custom_minimum_size.x = 340
	left.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(left)
	var panel := VBoxContainer.new()
	panel.add_theme_constant_override("separation", 7)
	left.add_child(panel)

	var catalog_title := Label.new()
	catalog_title.text = t("کلاس‌بندی و انتخاب خودرو", "CAR CLASS & SELECTION")
	catalog_title.add_theme_font_size_override("font_size", 18)
	panel.add_child(catalog_title)

	var filters := GridContainer.new()
	filters.columns = 3
	filters.add_theme_constant_override("h_separation", 5)
	filters.add_theme_constant_override("v_separation", 5)
	panel.add_child(filters)
	for filter in CLASS_FILTERS:
		var filter_button := Button.new()
		filter_button.text = filter_label(filter)
		filter_button.custom_minimum_size = Vector2(95, 34)
		filter_button.pressed.connect(set_filter.bind(filter))
		filters.add_child(filter_button)
		class_buttons.append(filter_button)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	car_grid = GridContainer.new()
	car_grid.columns = 2
	car_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	car_grid.add_theme_constant_override("h_separation", 6)
	car_grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(car_grid)

	info = Label.new()
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_theme_font_size_override("font_size", 16)
	panel.add_child(info)
	credits_label = Label.new()
	credits_label.add_theme_color_override("font_color", Color(0.95, 0.76, 0.32))
	panel.add_child(credits_label)
	select_button = Button.new()
	select_button.custom_minimum_size.y = 44
	select_button.pressed.connect(select_current_car)
	panel.add_child(select_button)

	var right := PanelContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(right)
	var display := VBoxContainer.new()
	display.add_theme_constant_override("separation", 4)
	right.add_child(display)
	var display_title := Label.new()
	display_title.text = t("نمایش سه‌بعدی خودرو", "3D VEHICLE DISPLAY")
	display_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	display_title.add_theme_font_size_override("font_size", 18)
	display.add_child(display_title)
	var viewport_container := SubViewportContainer.new()
	viewport_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	viewport_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	viewport_container.stretch = true
	display.add_child(viewport_container)
	viewport_3d = SubViewport.new()
	viewport_3d.size = Vector2i(1000, 700)
	viewport_3d.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_container.add_child(viewport_3d)
	var hint := Label.new()
	hint.text = t("خودرو روی سکوی نمایش می‌چرخد؛ برای مشاهده مدل بعدی از فهرست استفاده کن.", "Vehicle rotates on the display platform. Choose another model from the catalog.")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	display.add_child(hint)

	refresh_catalog()

func filter_label(filter: String) -> String:
	if filter == "ALL":
		return t("همه", "ALL")
	if filter == "SPORT":
		return t("اسپرت", "SPORT")
	if filter == "TUNED SPORT":
		return t("تیونینگ", "TUNED")
	if filter == "COUPE":
		return t("کوپه", "COUPE")
	if filter == "OFF-ROAD":
		return t("آفرود", "OFF-ROAD")
	return t("شهری", "CITY")

func set_filter(filter: String) -> void:
	active_class = filter
	refresh_catalog()

func refresh_catalog() -> void:
	for child in car_grid.get_children():
		child.queue_free()
	car_buttons.clear()
	for i in CarCatalog.CARS.size():
		var data: Dictionary = CarCatalog.car(i)
		if active_class != "ALL" and str(data.class_en) != active_class:
			continue
		var item := Button.new()
		item.custom_minimum_size = Vector2(145, 52)
		item.text = str(data.fa) + "\\n" + str(data.en)
		item.pressed.connect(select_car_preview.bind(i))
		car_grid.add_child(item)
		car_buttons.append(item)
	for button in class_buttons:
		button.disabled = false

func select_car_preview(car_index: int) -> void:
	idx = car_index
	show_car()

func build_world() -> void:
	var world := Node3D.new()
	viewport_3d = SubViewport.new()
	viewport_3d.size = Vector2i(1000, 700)
	viewport_3d.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(viewport_3d)
	viewport_3d.add_child(world)
	var environment_node := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.025, 0.045, 0.07)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.58, 0.66, 0.8)
	environment.ambient_light_energy = 0.75
	environment_node.environment = environment
	world.add_child(environment_node)

	var floor := MeshInstance3D.new()
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(28, 28)
	floor.mesh = floor_mesh
	floor.position.y = -0.85
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.035, 0.05, 0.07)
	floor_material.metallic = 0.35
	floor_material.roughness = 0.32
	floor.material_override = floor_material
	world.add_child(floor)

	var wall := MeshInstance3D.new()
	var wall_mesh := BoxMesh.new()
	wall_mesh.size = Vector3(28, 12, 0.35)
	wall.mesh = wall_mesh
	wall.position = Vector3(0, 5, -7)
	var wall_material := StandardMaterial3D.new()
	wall_material.albedo_color = Color(0.025, 0.04, 0.06)
	wall_material.metallic = 0.45
	wall_material.roughness = 0.5
	wall.material_override = wall_material
	world.add_child(wall)

	var platform := MeshInstance3D.new()
	var platform_mesh := CylinderMesh.new()
	platform_mesh.top_radius = 3.8
	platform_mesh.bottom_radius = 4.0
	platform_mesh.height = 0.34
	platform.mesh = platform_mesh
	platform.position.y = -0.55
	var platform_material := StandardMaterial3D.new()
	platform_material.albedo_color = Color(0.11, 0.14, 0.18)
	platform_material.metallic = 0.78
	platform_material.roughness = 0.28
	platform.material_override = platform_material
	world.add_child(platform)

	display_root = Node3D.new()
	display_root.position.y = -0.35
	world.add_child(display_root)
	model_root = Node3D.new()
	display_root.add_child(model_root)

	var camera := Camera3D.new()
	camera.position = Vector3(5.2, 3.0, 7.8)
	camera.fov = 48
	world.add_child(camera)
	camera.look_at(Vector3(0, 0.35, 0))
	camera.current = true

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-48, -32, 0)
	key_light.light_energy = 1.65
	world.add_child(key_light)
	var fill := OmniLight3D.new()
	fill.position = Vector3(-4.5, 3.2, 2.0)
	fill.light_color = Color(0.32, 0.58, 1.0)
	fill.light_energy = 2.1
	fill.omni_range = 12
	world.add_child(fill)
	var rim := OmniLight3D.new()
	rim.position = Vector3(3.5, 3.8, -4.5)
	rim.light_color = Color(1.0, 0.48, 0.2)
	rim.light_energy = 2.5
	rim.omni_range = 10
	world.add_child(rim)

func show_car() -> void:
	for child in model_root.get_children():
		child.queue_free()
	var data: Dictionary = CarCatalog.car(idx)
	info.text = str(data.fa) + "  /  " + str(data.en) + "\\n"
	info.text += t("کلاس: ", "CLASS: ") + str(data.class_fa if lang == "fa" else data.class_en) + "\\n"
	info.text += t("توان هدف: ", "TARGET POWER: ") + str(data.power) + " HP   "
	info.text += t("جرم هدف: ", "TARGET MASS: ") + str(data.mass) + " kg"
	credits_label.text = t("اعتبار: ", "CREDITS: ") + str(GameManager.credits)
	if ResourceLoader.exists(str(data.path)):
		var packed: Resource = load(str(data.path))
		if packed is PackedScene:
			var instance := packed.instantiate()
			model_root.add_child(instance)
			instance.scale = Vector3.ONE * 1.6
	else:
		var fallback := MeshInstance3D.new()
		fallback.mesh = BoxMesh.new()
		fallback.scale = Vector3(2.0, 0.8, 4.0)
		model_root.add_child(fallback)
	var unlocked := bool(GameManager.car_unlocks[idx])
	if unlocked:
		select_button.text = t("انتخاب این خودرو", "SELECT THIS CAR")
	else:
		select_button.text = t("خرید خودرو: ", "UNLOCK CAR: ") + str(GameManager.unlock_cost(idx))
	for button_index in car_buttons.size():
		var car_button := car_buttons[button_index]
		car_button.button_pressed = false
		car_button.disabled = false

func select_current_car() -> void:
	if GameManager.buy_or_select(idx):
		credits_label.text = t("اعتبار: ", "CREDITS: ") + str(GameManager.credits)
		select_button.text = t("خودرو انتخاب شد ✓", "CAR SELECTED ✓")
	else:
		select_button.text = t("اعتبار کافی نیست", "NOT ENOUGH CREDITS")
