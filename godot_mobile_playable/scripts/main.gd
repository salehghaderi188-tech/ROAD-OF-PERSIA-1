extends Node3D

var car: Node3D
var camera: Camera3D
var speed: float = 0.0
var steer: float = 0.0
var yaw: float = 0.0
var nitro: float = 100.0
var started: bool = false
var throttle_pressed: bool = false
var brake_pressed: bool = false
var left_pressed: bool = false
var right_pressed: bool = false
var nitro_pressed: bool = false
var drift_pressed: bool = false
var gyro_enabled: bool = false
var gyro_center: float = 0.0
var gyro_sensitivity: float = 2.2
var camera_mode: int = 0
var menu: Control
var hud: Control
var speed_label: Label
var nitro_bar: ProgressBar

func _ready() -> void:
    _make_world()
    _make_car()
    _make_camera()
    _make_interface()

func _process(delta: float) -> void:
    if car == null or camera == null:
        return
    if not started:
        camera.global_position = camera.global_position.lerp(car.global_position + Vector3(0, 5.0, 11.0), delta * 2.0)
        camera.look_at(car.global_position + Vector3(0, 1.0, -2.0), Vector3.UP)
        return
    speed_label.text = "%03d  KM/H" % int(abs(speed) * 3.6)
    nitro_bar.value = nitro

func _physics_process(delta: float) -> void:
    if not started or car == null:
        return

    var accel: float = 0.0
    var steer_input: float = 0.0

    if throttle_pressed or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        accel += 25.0
    if brake_pressed or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
        accel -= 38.0
    if left_pressed or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        steer_input -= 1.0
    if right_pressed or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        steer_input += 1.0

    # Optional phone tilt steering. Calibrate at race start to avoid a sudden turn.
    if gyro_enabled:
        var tilt: float = Input.get_accelerometer().x - gyro_center
        if absf(tilt) > 0.06:
            steer_input = clampf(tilt * gyro_sensitivity, -1.0, 1.0)

    if (nitro_pressed or Input.is_key_pressed(KEY_SHIFT)) and nitro > 0.0:
        accel += 42.0
        nitro = maxf(0.0, nitro - 32.0 * delta)
    else:
        nitro = minf(100.0, nitro + 8.0 * delta)

    speed = clampf(speed + accel * delta, -10.0, 68.0)
    if absf(accel) < 0.01:
        speed = move_toward(speed, 0.0, 5.0 * delta)

    if absf(steer_input) < 0.01:
        steer = move_toward(steer, 0.0, 3.0 * delta)
    else:
        steer = steer_input

    var steering_factor: float = clampf(absf(speed) / 18.0, 0.15, 1.0)
    var drift_factor: float = 1.35 if drift_pressed or Input.is_key_pressed(KEY_SPACE) else 1.0
    yaw += steer * steering_factor * drift_factor * delta
    car.rotation.y = yaw
    var forward: Vector3 = -car.global_transform.basis.z
    car.global_position += forward * speed * delta
    car.global_position.x = clampf(car.global_position.x, -8.0, 8.0)
    car.global_position.y = 0.0

    var desired_camera: Vector3 = _get_camera_position()
    camera.global_position = camera.global_position.lerp(desired_camera, delta * 4.0)
    var look_distance: float = 22.0 if camera_mode == 1 else 4.0
    camera.look_at(car.global_position + forward * look_distance + Vector3(0, 1.0, 0), Vector3.UP)

func _material(color: Color, metal: float = 0.0, rough: float = 0.7) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.metallic = metal
    material.roughness = rough
    return material

func _add_box(parent: Node3D, label: String, size: Vector3, pos: Vector3, material: Material) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = label
    var mesh := BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.position = pos
    node.material_override = material
    parent.add_child(node)
    return node

func _make_world() -> void:
    var world := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.06, 0.16, 0.28)
    sky_mat.sky_horizon_color = Color(0.75, 0.50, 0.32)
    sky_mat.ground_bottom_color = Color(0.12, 0.10, 0.09)
    sky_mat.ground_horizon_color = Color(0.52, 0.36, 0.25)
    sky.sky_material = sky_mat
    env.sky = sky
    env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world.environment = env
    add_child(world)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-42, -28, 0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    add_child(sun)

    _add_box(self, "DesertGround", Vector3(420, 1, 1500), Vector3(0, -0.7, -720), _material(Color(0.43, 0.30, 0.20)))
    _add_box(self, "Highway", Vector3(18, 0.22, 1450), Vector3(0, -0.05, -700), _material(Color(0.07, 0.08, 0.09), 0.05, 0.92))
    for x in [-9.0, 9.0]:
        _add_box(self, "RoadShoulder", Vector3(0.3, 0.25, 1450), Vector3(x, 0.0, -700), _material(Color(0.78, 0.70, 0.56)))
    for z in range(0, -1400, -24):
        _add_box(self, "LaneStripe", Vector3(0.20, 0.04, 10), Vector3(0, 0.08, float(z)), _material(Color(0.95, 0.88, 0.70)))

    # Stylized distant Alborz ridges and roadside buildings
    for i in range(20):
        var side: float = -1.0 if i % 2 == 0 else 1.0
        var z: float = -45.0 - float(i) * 62.0
        var h: float = 22.0 + float((i * 7) % 18)
        var ridge := _add_box(self, "AlborzRidge", Vector3(48, h, 78), Vector3(side * 42.0, h * 0.5 - 0.3, z), _material(Color(0.30, 0.25, 0.22)))
        ridge.rotation.z = side * 0.12
        for j in range(3):
            var bh: float = 4.0 + float((i + j * 3) % 8)
            _add_box(self, "RoadsideStructure", Vector3(5, bh, 6), Vector3(side * (16.5 + float(j) * 6.5), bh * 0.5, z - 12.0 - float(j) * 8.0), _material(Color(0.52, 0.43, 0.34)))

    for z in range(-18, -1400, -58):
        for side in [-1.0, 1.0]:
            _add_box(self, "LightPole", Vector3(0.16, 6.0, 0.16), Vector3(side * 10.4, 3.0, float(z)), _material(Color(0.12, 0.14, 0.16), 0.65))
            _add_box(self, "LightHead", Vector3(1.0, 0.14, 0.32), Vector3(side * 10.8, 5.9, float(z)), _material(Color(0.95, 0.78, 0.45)))

func _make_car() -> void:
    car = Node3D.new()
    car.name = "R01_PlayerCar"
    car.position = Vector3(0, 0.0, -8)
    add_child(car)

    var red := _material(Color(0.68, 0.055, 0.035), 0.72, 0.24)
    var glass := _material(Color(0.025, 0.10, 0.14), 0.55, 0.14)
    var dark := _material(Color(0.025, 0.03, 0.035), 0.25, 0.25)
    var chrome := _material(Color(0.72, 0.68, 0.55), 0.85, 0.2)

    _add_box(car, "MainBody", Vector3(2.1, 0.62, 4.4), Vector3(0, 0.72, 0), red)
    _add_box(car, "Hood", Vector3(1.95, 0.22, 1.25), Vector3(0, 1.08, -1.35), red)
    _add_box(car, "CabinGlass", Vector3(1.55, 0.62, 1.8), Vector3(0, 1.30, 0.15), glass)
    _add_box(car, "Roof", Vector3(1.48, 0.12, 1.25), Vector3(0, 1.65, 0.2), red)
    _add_box(car, "FrontSplitter", Vector3(2.18, 0.12, 0.38), Vector3(0, 0.48, -2.18), dark)
    _add_box(car, "RearWing", Vector3(2.0, 0.12, 0.42), Vector3(0, 1.38, 1.85), dark)
    _add_box(car, "HeadlightLeft", Vector3(0.52, 0.12, 0.08), Vector3(-0.62, 0.94, -2.22), chrome)
    _add_box(car, "HeadlightRight", Vector3(0.52, 0.12, 0.08), Vector3(0.62, 0.94, -2.22), chrome)

    for x in [-1.06, 1.06]:
        for z in [-1.42, 1.42]:
            var wheel := MeshInstance3D.new()
            var wheel_mesh := CylinderMesh.new()
            wheel_mesh.top_radius = 0.46
            wheel_mesh.bottom_radius = 0.46
            wheel_mesh.height = 0.28
            wheel.mesh = wheel_mesh
            wheel.rotation.z = PI * 0.5
            wheel.position = Vector3(x, 0.48, z)
            wheel.material_override = dark
            car.add_child(wheel)

func _make_camera() -> void:
    camera = Camera3D.new()
    camera.current = true
    camera.fov = 72.0
    camera.position = Vector3(0, 5.0, 11.0)
    add_child(camera)

func _make_interface() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)

    menu = Control.new()
    menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    layer.add_child(menu)

    var shade := ColorRect.new()
    shade.color = Color(0.015, 0.025, 0.045, 0.88)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    menu.add_child(shade)

    var title := Label.new()
    title.text = "ROAD OF PERSIA"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 44)
    title.add_theme_color_override("font_color", Color(0.93, 0.76, 0.48))
    title.anchor_left = 0.08
    title.anchor_right = 0.92
    title.anchor_top = 0.20
    title.anchor_bottom = 0.31
    menu.add_child(title)

    var sub := Label.new()
    sub.text = "YUZ.GAME STUDIO   •   SEASON 1: TEHRAN & ALBORZ"
    sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    sub.add_theme_font_size_override("font_size", 16)
    sub.add_theme_color_override("font_color", Color(0.72, 0.79, 0.86))
    sub.anchor_left = 0.08
    sub.anchor_right = 0.92
    sub.anchor_top = 0.32
    sub.anchor_bottom = 0.39
    menu.add_child(sub)

    var start_button := _button("START DRIVE", Rect2(0.34, 0.49, 0.32, 0.10), menu)
    start_button.pressed.connect(_start_drive)
    var guide_button := _button("GAME GUIDE", Rect2(0.34, 0.62, 0.32, 0.09), menu)
    guide_button.pressed.connect(_show_guide)

    var footer := Label.new()
    footer.text = "THE ALBORZ RUN  •  R-01 PERFORMANCE COUPE"
    footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    footer.add_theme_color_override("font_color", Color(0.65, 0.70, 0.75))
    footer.anchor_left = 0.1
    footer.anchor_right = 0.9
    footer.anchor_top = 0.80
    footer.anchor_bottom = 0.88
    menu.add_child(footer)

    hud = Control.new()
    hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hud.visible = false
    layer.add_child(hud)

    speed_label = Label.new()
    speed_label.text = "000 KM/H"
    speed_label.add_theme_font_size_override("font_size", 28)
    speed_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.64))
    speed_label.anchor_left = 0.035
    speed_label.anchor_right = 0.30
    speed_label.anchor_top = 0.035
    speed_label.anchor_bottom = 0.12
    hud.add_child(speed_label)

    var nitro_text := Label.new()
    nitro_text.text = "NITRO"
    nitro_text.anchor_left = 0.04
    nitro_text.anchor_right = 0.20
    nitro_text.anchor_top = 0.13
    nitro_text.anchor_bottom = 0.18
    hud.add_child(nitro_text)

    nitro_bar = ProgressBar.new()
    nitro_bar.min_value = 0
    nitro_bar.max_value = 100
    nitro_bar.value = 100
    nitro_bar.show_percentage = false
    nitro_bar.anchor_left = 0.04
    nitro_bar.anchor_right = 0.24
    nitro_bar.anchor_top = 0.18
    nitro_bar.anchor_bottom = 0.21
    hud.add_child(nitro_bar)

    var camera_button := _button("CAM 1", Rect2(0.72, 0.035, 0.12, 0.09), hud)
    camera_button.pressed.connect(_cycle_camera.bind(camera_button))
    var gyro_button := _button("GYRO OFF", Rect2(0.55, 0.035, 0.15, 0.09), hud)
    gyro_button.pressed.connect(_toggle_gyro.bind(gyro_button))
    var pause_button := _button("Ⅱ", Rect2(0.91, 0.035, 0.065, 0.09), hud)
    pause_button.pressed.connect(_pause_drive)

    _hold_button("◀", Rect2(0.035, 0.72, 0.14, 0.20), hud, "left")
    _hold_button("▶", Rect2(0.19, 0.72, 0.14, 0.20), hud, "right")
    _hold_button("BRAKE", Rect2(0.67, 0.77, 0.14, 0.15), hud, "brake")
    _hold_button("GAS", Rect2(0.83, 0.68, 0.14, 0.24), hud, "gas")
    _hold_button("N₂O", Rect2(0.68, 0.59, 0.13, 0.13), hud, "nitro")
    _hold_button("DRIFT", Rect2(0.50, 0.79, 0.14, 0.13), hud, "drift")

func _button(caption: String, rect: Rect2, parent: Control) -> Button:
    var button := Button.new()
    button.text = caption
    button.anchor_left = rect.position.x
    button.anchor_top = rect.position.y
    button.anchor_right = rect.position.x + rect.size.x
    button.anchor_bottom = rect.position.y + rect.size.y
    button.add_theme_font_size_override("font_size", 20)
    button.add_theme_color_override("font_color", Color(0.96, 0.91, 0.82))
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.11, 0.16, 0.21, 0.94)
    normal.border_color = Color(0.72, 0.54, 0.30, 0.95)
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(12)
    button.add_theme_stylebox_override("normal", normal)
    parent.add_child(button)
    return button

func _hold_button(caption: String, rect: Rect2, parent: Control, action: String) -> void:
    var button := _button(caption, rect, parent)
    match action:
        "left":
            button.button_down.connect(func(): left_pressed = true)
            button.button_up.connect(func(): left_pressed = false)
        "right":
            button.button_down.connect(func(): right_pressed = true)
            button.button_up.connect(func(): right_pressed = false)
        "gas":
            button.button_down.connect(func(): throttle_pressed = true)
            button.button_up.connect(func(): throttle_pressed = false)
        "brake":
            button.button_down.connect(func(): brake_pressed = true)
            button.button_up.connect(func(): brake_pressed = false)
        "nitro":
            button.button_down.connect(func(): nitro_pressed = true)
            button.button_up.connect(func(): nitro_pressed = false)
        "drift":
            button.button_down.connect(func(): drift_pressed = true)
            button.button_up.connect(func(): drift_pressed = false)

func _start_drive() -> void:
    gyro_center = Input.get_accelerometer().x
    started = true
    menu.visible = false
    hud.visible = true

func _get_camera_position() -> Vector3:
    match camera_mode:
        1:
            return car.global_position + car.global_transform.basis * Vector3(0, 1.9, -1.15)
        2:
            return car.global_position + car.global_transform.basis * Vector3(7.0, 3.2, 4.5)
        _:
            return car.global_position + car.global_transform.basis * Vector3(0, 5.0, 11.5)

func _cycle_camera(button: Button) -> void:
    camera_mode = (camera_mode + 1) % 3
    button.text = "CAM %d" % (camera_mode + 1)

func _toggle_gyro(button: Button) -> void:
    gyro_enabled = not gyro_enabled
    gyro_center = Input.get_accelerometer().x
    button.text = "GYRO ON" if gyro_enabled else "GYRO OFF"

func _pause_drive() -> void:
    started = false
    hud.visible = false
    menu.visible = true

func _show_guide() -> void:
    var dialog := AcceptDialog.new()
    dialog.title = "DRIVING GUIDE"
    dialog.dialog_text = "Touch controls: left/right to steer, GAS to accelerate, BRAKE to slow down, N₂O for boost and DRIFT to slide. Keyboard: W/A/S/D or arrow keys, Shift for nitro, Space for drift."
    add_child(dialog)
    dialog.popup_centered()
