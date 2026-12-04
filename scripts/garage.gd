extends Control

const CarCatalog = preload("res://scripts/car_catalog.gd")
const CONFIG_PATH := "user://garage_tuning.cfg"

var selected_index := 0
var selected_class := "همه"
var car_model: Node3D
var preview_root: Node3D
var preview_viewport: SubViewport
var info_label: Label
var title_label: Label
var tune_label: Label
var class_filter: OptionButton
var car_list: VBoxContainer
var torque_level := 0
var handling_level := 0
var suspension_level := 0
var base_stats: Dictionary = {}\nconst SELECTION_PATH := "user://garage_selection.cfg"

func _ready() -> void:
	_load_tuning()
	_build_preview()
	_build_interface()
	_select_car(0)

func _process(delta: float) -> void:
	if car_model:
		car_model.rotate_y(delta * 0.22)

func _build_preview() -> void:
	var holder := SubViewportContainer.new()
	holder.name = "VehiclePreview"
	holder.anchor_left = 0.30
	holder.anchor_top = 0.08
	holder.anchor_right = 1.0
	holder.anchor_bottom = 0.92
	holder.offset_left = 8
	holder.offset_right = -20
	holder.offset_top = 8
	holder.offset_bottom = -8
	holder.stretch = true
	add_child(holder)

	preview_viewport = SubViewport.new()
	preview_viewport.size = Vector2i(1100, 700)
	preview_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	preview_viewport.own_world_3d = true
	holder.add_child(preview_viewport)

	var world_root := Node3D.new()
	preview_viewport.add_child(world_root)
	preview_root = Node3D.new()
	preview_root.name = "VehiclePivot"
	world_root.add_child(preview_root)

	var camera := Camera3D.new()
	camera.position = Vector3(4.8, 2.7, 6.8)
	camera.fov = 42.0
	camera.current = true
	camera.look_at(Vector3(0, 0.8, 0), Vector3.UP)
	world_root.add_child(camera)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-48, -32, 0)
	key_light.light_energy = 1.6
	key_light.shadow_enabled = true
	world_root.add_child(key_light)

	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(-4, 2.5, 2)
	fill_light.light_energy = 1.0
	fill_light.omni_range = 12.0
	world_root.add_child(fill_light)

	var floor := MeshInstance3D.new()
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(30, 30)
	floor.mesh = floor_mesh
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.075, 0.09, 0.12)
	floor_mat.roughness = 0.32
	floor.material_override = floor_mat
	floor.position.y = -0.08
	world_root.add_child(floor)

	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.025, 0.04, 0.065)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.45, 0.52, 0.66)
	environment.ambient_light_energy = 0.8
	env.environment = environment
	world_root.add_child(env)

func _build_interface() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.018, 0.028, 0.045, 0.96)
	bg.anchor_right = 0.30
	bg.anchor_bottom = 1.0
	add_child(bg)

	var panel := VBoxContainer.new()
	panel.anchor_right = 0.30
	panel.anchor_bottom = 1.0
	panel.offset_left = 22
	panel.offset_top = 18
	panel.offset_right = -18
	panel.offset_bottom = -18
	panel.add_theme_constant_override("separation", 10)
	add_child(panel)

	var heading := Label.new()
	heading.text = "گاراژ | ROAD OF PERSIA"
	heading.add_theme_font_size_override("font_size", 23)
	panel.add_child(heading)

	title_label = Label.new()
	title_label.text = "انتخاب خودرو"
	title_label.add_theme_font_size_override("font_size", 19)
	panel.add_child(title_label)

	class_filter = OptionButton.new()
	for filter_name in ["همه", "اسپرت", "کوپه", "سوپراسپرت", "آفرود", "شهری"]:
		class_filter.add_item(filter_name)
	class_filter.item_selected.connect(_on_class_selected)
	panel.add_child(class_filter)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(scroll)
	car_list = VBoxContainer.new()
	car_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(car_list)
	_refresh_car_list()

	var separator := HSeparator.new()
	panel.add_child(separator)

	info_label = Label.new()
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.custom_minimum_size.y = 112
	panel.add_child(info_label)

	tune_label = Label.new()
	tune_label.text = "تیونینگ واقعی | ارتقاها ذخیره می‌شوند"
	tune_label.add_theme_font_size_override("font_size", 15)
	panel.add_child(tune_label)

	_add_tune_button(panel, "ارتقای موتور +۵٪", "engine")
	_add_tune_button(panel, "ارتقای فرمان‌پذیری +۳٪", "handling")
	_add_tune_button(panel, "ارتقای تعلیق +۳٪", "suspension")

	var back := Button.new()
	back.text = "بازگشت به منو"
	back.custom_minimum_size.y = 48
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/menu.tscn"))
	panel.add_child(back)

func _add_tune_button(parent: VBoxContainer, caption: String, kind: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = 42
	button.pressed.connect(func(): _apply_tuning(kind))
	parent.add_child(button)

func _refresh_car_list() -> void:
	for child in car_list.get_children():
		child.queue_free()
	for i in range(CarCatalog.CARS.size()):
		var car: Dictionary = CarCatalog.get_car(i)
		if selected_class != "همه" and not str(car["class"]).contains(selected_class):
			continue
		var button := Button.new()
		button.text = "%s   |   %s" % [car["name"], car["class"]]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size.y = 44
		button.pressed.connect(_select_car.bind(i))
		car_list.add_child(button)

func _on_class_selected(index: int) -> void:
	selected_class = class_filter.get_item_text(index)
	_refresh_car_list()

func _select_car(index: int) -> void:
	selected_index = clampi(index, 0, CarCatalog.CARS.size() - 1)\n\tvar selection := ConfigFile.new()\n\tselection.set_value("garage", "selected_index", selected_index)\n\tselection.save(SELECTION_PATH)
	var car: Dictionary = CarCatalog.get_car(selected_index)
	title_label.text = str(car["name"])
	if car_model:
		car_model.queue_free()
	car_model = null

	var path := str(car["path"])
	if ResourceLoader.exists(path):
		var packed := load(path) as PackedScene
		if packed:
			car_model = packed.instantiate() as Node3D
			if car_model:
				car_model.name = "SelectedVehicle"
				preview_root.add_child(car_model)
				car_model.position = Vector3.ZERO
				car_model.scale = Vector3.ONE * float(car.get("scale", 1.0))\n\t\t\t\t_fit_model_to_preview(car_model)
		else:
			info_label.text = "مدل خودرو قابل بارگذاری نیست:\n" + path
	else:
		info_label.text = "فایل مدل پیدا نشد:\n" + path

	base_stats = car.duplicate(true)
	_update_stats()

func _apply_tuning(kind: String) -> void:
	match kind:
		"engine":
			torque_level = mini(torque_level + 1, 5)
		"handling":
			handling_level = mini(handling_level + 1, 5)
		"suspension":
			suspension_level = mini(suspension_level + 1, 5)
	_save_tuning()
	_update_stats()

func _update_stats() -> void:
	if base_stats.is_empty():
		return
	var hp := int(base_stats["hp"] * (1.0 + torque_level * 0.05))
	var top_speed := int(base_stats["top_speed"] * (1.0 + torque_level * 0.012))
	var handling := int(base_stats["handling"] + handling_level * 3)
	var accel := float(base_stats["accel"]) * (1.0 - torque_level * 0.025)
	info_label.text = "کلاس: %s\nقدرت: %d HP   |   سرعت نهایی: %d km/h\nشتاب ۰ تا ۱۰۰: %.2f s   |   فرمان‌پذیری: %d/100\nتعلیق: سطح %d" % [base_stats["class"], hp, top_speed, accel, mini(handling, 100), suspension_level]
	tune_label.text = "موتور %d/5  |  فرمان %d/5  |  تعلیق %d/5" % [torque_level, handling_level, suspension_level]

func _save_tuning() -> void:
	var config := ConfigFile.new()
	config.set_value("tuning", "engine", torque_level)
	config.set_value("tuning", "handling", handling_level)
	config.set_value("tuning", "suspension", suspension_level)
	config.save(CONFIG_PATH)

func _load_tuning() -> void:
	var config := ConfigFile.new()
	if config.load(CONFIG_PATH) == OK:
		torque_level = int(config.get_value("tuning", "engine", 0))
		handling_level = int(config.get_value("tuning", "handling", 0))
		suspension_level = int(config.get_value("tuning", "suspension", 0))

func _fit_model_to_preview(root: Node3D) -> void:
	var bounds := AABB()
	var has_bounds := false
	var meshes := root.find_children("*", "MeshInstance3D", true, false)
	for item in meshes:
		var mesh_instance := item as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null:
			continue
		var mesh_bounds: AABB = mesh_instance.global_transform * mesh_instance.get_aabb()
		if not has_bounds:
			bounds = mesh_bounds
			has_bounds = true
		else:
			bounds = bounds.merge(mesh_bounds)
	if not has_bounds:
		return
	var largest := maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
	if largest <= 0.001:
		return
	var fit_scale := 4.6 / largest
	root.scale *= fit_scale
	root.position = Vector3(-bounds.get_center().x, -bounds.position.y, -bounds.get_center().z) * fit_scale
