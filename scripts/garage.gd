extends Control

const CarCatalog = preload("res://scripts/car_catalog.gd")
const CONFIG_PATH := "user://garage_tuning.cfg"
const SELECTION_PATH := "user://garage_selection.cfg"

var selected_index := 0
var selected_class := "همه"
var language := "fa"
var car_model: Node3D
var preview_root: Node3D
var info_label: Label
var title_label: Label
var tune_label: Label
var class_filter: OptionButton
var car_list: VBoxContainer
var torque_level := 0
var handling_level := 0
var suspension_level := 0
var base_stats: Dictionary = {}

func _ready() -> void:
    _load_tuning()
    _load_selection()
    _build_preview()
    _build_interface()
    _select_car(selected_index)

func _process(delta: float) -> void:
    if is_instance_valid(car_model):
        car_model.rotate_y(delta * 0.22)

func _tr(fa: String, en: String) -> String:
    return fa if language == "fa" else en

func _build_preview() -> void:
    var holder := SubViewportContainer.new()
    holder.name = "VehiclePreview"
    holder.anchor_left = 0.30
    holder.anchor_top = 0.04
    holder.anchor_right = 1.0
    holder.anchor_bottom = 1.0
    holder.offset_left = 8
    holder.offset_right = -12
    holder.offset_top = 8
    holder.offset_bottom = -8
    holder.stretch = true
    add_child(holder)

    var viewport := SubViewport.new()
    viewport.size = Vector2i(1100, 700)
    viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    viewport.own_world_3d = true
    holder.add_child(viewport)

    var world_root := Node3D.new()
    viewport.add_child(world_root)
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

    var env_node := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.025, 0.04, 0.065)
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.45, 0.52, 0.66)
    environment.ambient_light_energy = 0.8
    env_node.environment = environment
    world_root.add_child(env_node)

func _build_interface() -> void:
    var bg := ColorRect.new()
    bg.color = Color(0.018, 0.028, 0.045, 0.97)
    bg.anchor_right = 0.30
    bg.anchor_bottom = 1.0
    add_child(bg)

    var panel := VBoxContainer.new()
    panel.anchor_right = 0.30
    panel.anchor_bottom = 1.0
    panel.offset_left = 18
    panel.offset_top = 14
    panel.offset_right = -14
    panel.offset_bottom = -14
    panel.add_theme_constant_override("separation", 8)
    add_child(panel)

    var top_row := HBoxContainer.new()
    panel.add_child(top_row)
    var heading := Label.new()
    heading.text = _tr("گاراژ و تیونینگ", "GARAGE & TUNING")
    heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    heading.add_theme_font_size_override("font_size", 20)
    top_row.add_child(heading)
    var lang_button := Button.new()
    lang_button.text = "EN" if language == "fa" else "فا"
    lang_button.pressed.connect(_toggle_language)
    top_row.add_child(lang_button)

    title_label = Label.new()
    title_label.text = _tr("انتخاب خودرو", "SELECT VEHICLE")
    title_label.add_theme_font_size_override("font_size", 17)
    panel.add_child(title_label)

    class_filter = OptionButton.new()
    _fill_class_filter()
    class_filter.item_selected.connect(_on_class_selected)
    panel.add_child(class_filter)

    var scroll := ScrollContainer.new()
    scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    panel.add_child(scroll)
    car_list = VBoxContainer.new()
    car_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    scroll.add_child(car_list)
    _refresh_car_list()

    panel.add_child(HSeparator.new())
    info_label = Label.new()
    info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    info_label.custom_minimum_size.y = 112
    panel.add_child(info_label)

    tune_label = Label.new()
    tune_label.add_theme_font_size_override("font_size", 14)
    panel.add_child(tune_label)

    _add_tune_button(panel, _tr("ارتقای موتور +۵٪", "ENGINE +5%"), "engine")
    _add_tune_button(panel, _tr("فرمان‌پذیری +۳٪", "HANDLING +3%"), "handling")
    _add_tune_button(panel, _tr("ارتقای تعلیق +۳٪", "SUSPENSION +3%"), "suspension")

    var back := Button.new()
    back.text = _tr("بازگشت به منو", "BACK TO MENU")
    back.custom_minimum_size.y = 46
    back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/menu.tscn"))
    panel.add_child(back)

func _fill_class_filter() -> void:
    if not is_instance_valid(class_filter):
        return
    class_filter.clear()
    var names := ["همه", "اسپرت", "کوپه", "سوپراسپرت", "آفرود", "شهری"] if language == "fa" else ["All", "Sport", "Coupe", "Supercar", "Off-road", "City"]
    for item in names:
        class_filter.add_item(item)

func _toggle_language() -> void:
    language = "en" if language == "fa" else "fa"
    for child in get_children():
        child.queue_free()
    car_model = null
    preview_root = null
    _build_preview()
    _build_interface()
    _select_car(selected_index)

func _add_tune_button(parent: VBoxContainer, caption: String, kind: String) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size.y = 40
    button.pressed.connect(func(): _apply_tuning(kind))
    parent.add_child(button)

func _refresh_car_list() -> void:
    if not is_instance_valid(car_list):
        return
    for child in car_list.get_children():
        child.queue_free()
    for i in range(CarCatalog.CARS.size()):
        var car: Dictionary = CarCatalog.get_car(i)
        var class_text := str(car["class"])
        if selected_class != "همه" and selected_class != "All" and not class_text.contains(selected_class):
            var english_classes := {"Sport":"اسپرت", "Coupe":"کوپه", "Supercar":"سوپراسپرت", "Off-road":"آفرود", "City":"شهری"}
            if not class_text.contains(str(english_classes.get(selected_class, selected_class))):
                continue
        var button := Button.new()
        var display_class := class_text if language == "fa" else _class_english(class_text)
        button.text = "%s  |  %s" % [str(car["name"]), display_class]
        button.alignment = HORIZONTAL_ALIGNMENT_LEFT
        button.custom_minimum_size.y = 42
        button.pressed.connect(_select_car.bind(i))
        car_list.add_child(button)

func _class_english(value: String) -> String:
    if value.contains("آفرود"):
        return "OFF-ROAD"
    if value.contains("شهری"):
        return "CITY"
    if value.contains("سوپراسپرت"):
        return "SUPERCAR"
    if value.contains("کوپه"):
        return "COUPE"
    return "SPORT"

func _on_class_selected(index: int) -> void:
    var fa_names := ["همه", "اسپرت", "کوپه", "سوپراسپرت", "آفرود", "شهری"]
    var en_names := ["All", "Sport", "Coupe", "Supercar", "Off-road", "City"]
    selected_class = fa_names[index] if language == "fa" else en_names[index]
    _refresh_car_list()

func _select_car(index: int) -> void:
    selected_index = clampi(index, 0, CarCatalog.CARS.size() - 1)
    var selection := ConfigFile.new()
    selection.set_value("garage", "selected_index", selected_index)
    selection.save(SELECTION_PATH)

    var car: Dictionary = CarCatalog.get_car(selected_index)
    title_label.text = str(car["name"])
    if is_instance_valid(car_model):
        car_model.queue_free()
    car_model = null

    var path := str(car["path"]).strip_edges()
    if ResourceLoader.exists(path):
        var resource = load(path)
        if resource is PackedScene:
            car_model = resource.instantiate() as Node3D
            if is_instance_valid(car_model):
                car_model.name = "SelectedVehicle"
                preview_root.add_child(car_model)
                _fit_model_to_preview(car_model)
        elif resource is not null:
            info_label.text = _tr("منبع مدل، صحنه سه‌بعدی نیست: ", "Model resource is not a 3D scene: ") + path
    else:
        info_label.text = _tr("فایل مدل پیدا نشد: ", "Model file not found: ") + path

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
    if base_stats.is_empty() or not is_instance_valid(info_label):
        return
    var hp := int(base_stats["hp"] * (1.0 + torque_level * 0.05))
    var top_speed := int(base_stats["top_speed"] * (1.0 + torque_level * 0.012))
    var handling := int(base_stats["handling"] + handling_level * 3)
    var accel := float(base_stats["accel"]) * (1.0 - torque_level * 0.025)
    if language == "fa":
        info_label.text = "کلاس: %s\nقدرت: %d اسب‌بخار | سرعت: %d km/h\nشتاب ۰ تا ۱۰۰: %.2f ثانیه | فرمان‌پذیری: %d/100\nتعلیق: سطح %d" % [base_stats["class"], hp, top_speed, accel, mini(handling, 100), suspension_level]
        tune_label.text = "موتور %d/5 | فرمان %d/5 | تعلیق %d/5" % [torque_level, handling_level, suspension_level]
    else:
        info_label.text = "Class: %s\nPower: %d HP | Top speed: %d km/h\n0-100 km/h: %.2f s | Handling: %d/100\nSuspension level: %d" % [_class_english(str(base_stats["class"])), hp, top_speed, accel, mini(handling, 100), suspension_level]
        tune_label.text = "ENGINE %d/5 | HANDLING %d/5 | SUSPENSION %d/5" % [torque_level, handling_level, suspension_level]

func _save_tuning() -> void:
    var config := ConfigFile.new()
    config.set_value("tuning", "engine", torque_level)
    config.set_value("tuning", "handling", handling_level)
    config.set_value("tuning", "suspension", suspension_level)
    config.save(CONFIG_PATH)

func _load_tuning() -> void:
    var config := ConfigFile.new()
    if config.load(CONFIG_PATH) == OK:
        torque_level = clampi(int(config.get_value("tuning", "engine", 0)), 0, 5)
        handling_level = clampi(int(config.get_value("tuning", "handling", 0)), 0, 5)
        suspension_level = clampi(int(config.get_value("tuning", "suspension", 0)), 0, 5)

func _load_selection() -> void:
    var config := ConfigFile.new()
    if config.load(SELECTION_PATH) == OK:
        selected_index = clampi(int(config.get_value("garage", "selected_index", 0)), 0, CarCatalog.CARS.size() - 1)

func _fit_model_to_preview(root: Node3D) -> void:
    var bounds := AABB()
    var has_bounds := false
    for item in root.find_children("*", "MeshInstance3D", true, false):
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
    root.scale = Vector3.ONE * fit_scale
    root.position = Vector3(-bounds.get_center().x, -bounds.position.y, -bounds.get_center().z) * fit_scale
