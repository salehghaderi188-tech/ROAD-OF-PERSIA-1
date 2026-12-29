extends Node3D

var car: CharacterBody3D
var hud: Label
var speed: Label
var status: Label
var countdown_label: Label
var elapsed := 0.0
var drift_score := 0.0
var race_started := false
var race_finished := false
var next_checkpoint := 0
var best_lap := 0.0
var ai_cars: Array[CharacterBody3D] = []
var checkpoint_z := [-70.0, -160.0, -250.0, -340.0, -430.0]
var lang := "fa"
var finish_overlay: Control

func _ready():
	lang = GameManager.language
	input_setup()
	world_setup()
	car_setup()
	hud_setup()
	start_countdown()

func t(fa: String, en: String) -> String:
	return fa if lang == "fa" else en

func input_setup():
	for action in ["accelerate", "brake", "reverse", "left", "right", "nitro", "drift"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	for pair in [["accelerate", KEY_W], ["brake", KEY_S], ["reverse", KEY_X], ["left", KEY_A], ["right", KEY_D], ["nitro", KEY_SHIFT], ["drift", KEY_SPACE]]:
		var event := InputEventKey.new()
		event.physical_keycode = pair[1]
		InputMap.action_add_event(pair[0], event)

func box(name: String, position: Vector3, size: Vector3, color: Color, solid := true) -> MeshInstance3D:
	var body := StaticBody3D.new()
	body.name = name + "Body"
	body.position = position
	add_child(body)
	var mesh := BoxMesh.new()
	mesh.size = size
	var visual := MeshInstance3D.new()
	visual.name = name
	visual.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	visual.material_override = material
	body.add_child(visual)
	if solid:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.add_child(collision)
	return visual

func world_setup():
	var environment_node := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment_node.environment = environment
	add_child(environment_node)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -25, 0)
	sun.light_energy = 1.25
	add_child(sun)
	box("Terrain", Vector3(0, -1, -220), Vector3(240, 1, 600), Color(0.32, 0.29, 0.23))
	box("Asphalt", Vector3(0, -0.35, -220), Vector3(14, 0.25, 600), Color(0.055, 0.06, 0.065))
	for z in range(-500, 80, 12):
		box("LaneMark", Vector3(0, -0.19, z), Vector3(0.16, 0.04, 5), Color(0.94, 0.9, 0.78), false)
	for side in [-1, 1]:
		for z in range(-500, 50, 20):
			box("Barrier", Vector3(side * 8, 0.35, z), Vector3(0.18, 0.7, 18), Color(0.52, 0.55, 0.57))
		for i in range(14):
			var z := -i * 38.0 - 20
			if side < 0:
				box("RockSlope", Vector3(side * 27, 12, z), Vector3(26, 26, 42), Color(0.34, 0.32, 0.29))
			else:
				box("Building", Vector3(side * 24, 8, z), Vector3(12, 16, 16), Color(0.42, 0.43, 0.44))
	add_sign(Vector3(-10, 0, -70), t("تهران ←   کرج →", "TEHRAN ←   KARAJ →"), t("پیچ خطرناک", "DANGEROUS CURVE"))
	add_sign(Vector3(10, 0, -230), t("خروجی بعدی", "NEXT EXIT"), t("محدودیت سرعت ۸۰", "SPEED LIMIT 80"))
	for i in checkpoint_z.size():
		var marker := MeshInstance3D.new()
		var ring := TorusMesh.new()
		ring.inner_radius = 6.5
		ring.outer_radius = 6.8
		marker.mesh = ring
		marker.position = Vector3(0, 1.2, checkpoint_z[i])
		marker.rotation_degrees.x = 90
		marker.name = "Checkpoint" + str(i)
		add_child(marker)

func add_sign(position: Vector3, top: String, bottom: String):
	box("SignPost", position + Vector3(0, 2, 0), Vector3(0.15, 4, 0.15), Color(0.5, 0.5, 0.5))
	box("SignBoard", position + Vector3(0, 3.5, 0), Vector3(5, 1.6, 0.2), Color(0.02, 0.28, 0.16))
	var label := Label3D.new()
	label.text = top + "\n" + bottom
	label.font_size = 26
	label.pixel_size = 0.012
	label.position = position + Vector3(-2.3, 3.3, 0.12)
	add_child(label)

func car_setup():
	car = CharacterBody3D.new()
	car.name = "PlayerCar"
	car.position = Vector3(0, 1, 0)
	add_child(car)
	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(2, 1, 4)
	shape.shape = box_shape
	car.add_child(shape)
	var car_data := CarCatalog.car(GameManager.selected_car)
	if ResourceLoader.exists(car_data.path):
		var packed: Resource = load(car_data.path)
		if packed is PackedScene:
			var vehicle: Node = packed.instantiate()
			vehicle.scale = Vector3.ONE * 2.0
			car.add_child(vehicle)
	if car.find_children("*").is_empty():
		var fallback := MeshInstance3D.new()
		fallback.mesh = BoxMesh.new()
		car.add_child(fallback)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 5.2, 10.5)
	camera.rotation_degrees = Vector3(-18, 0, 0)
	camera.current = true
	car.add_child(camera)

func hud_setup():
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(24, 18)
	hud.add_theme_font_size_override("font_size", 21)
	hud.text = GameManager.mode_name(lang == "fa")
	layer.add_child(hud)
	speed = Label.new()
	speed.position = Vector2(24, 52)
	speed.add_theme_font_size_override("font_size", 19)
	layer.add_child(speed)
	status = Label.new()
	status.position = Vector2(24, 82)
	status.add_theme_font_size_override("font_size", 16)
	layer.add_child(status)
	countdown_label = Label.new()
	countdown_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	countdown_label.add_theme_font_size_override("font_size", 72)
	layer.add_child(countdown_label)
	var row := HBoxContainer.new()
	row.anchor_top = 1
	row.anchor_bottom = 1
	row.offset_top = -92
	row.offset_bottom = -18
	row.anchor_left = 0.05
	row.anchor_right = 0.95
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	layer.add_child(row)
	for item in [["◀", "left"], ["▶", "right"], ["ترمز", "brake"], ["گاز", "accelerate"], ["عقب", "reverse"], ["نیترو", "nitro"], ["دریفت", "drift"]]:
		var button := Button.new()
		button.text = item[0]
		button.custom_minimum_size = Vector2(94, 64)
		var action: String = item[1]
		button.button_down.connect(func(): Input.action_press(action))
		button.button_up.connect(func(): Input.action_release(action))
		row.add_child(button)
	var menu := Button.new()
	menu.text = "MENU"
	menu.anchor_left = 1.0
	menu.anchor_right = 1.0
	menu.offset_left = -112
	menu.offset_right = -20
	menu.offset_top = 18
	menu.offset_bottom = 62
	menu.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/menu.tscn"))
	layer.add_child(menu)

func start_countdown():
	if GameManager.selected_mode in ["sprint", "traffic"]:
		spawn_ai()
	var countdown_timer := get_tree().create_timer(0.1)
	await countdown_timer.timeout
	for value in ["3", "2", "1", t("بزن بریم!", "GO!")]:
		countdown_label.text = value
		var delay := get_tree().create_timer(0.75)
		await delay.timeout
		if value == "3" or value == "2" or value == "1":
			continue
		race_started = true
	countdown_label.text = ""

func spawn_ai():
	for i in range(5 if GameManager.selected_mode == "sprint" else 8):
		var rival := CharacterBody3D.new()
		rival.name = "Rival" + str(i)
		rival.position = Vector3(-4.0 + (i % 2) * 8.0, 1.0, 18.0 + i * 9.0)
		add_child(rival)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(1.8, 1, 3.8)
		collision.shape = shape
		rival.add_child(collision)
		var visual := MeshInstance3D.new()
		visual.mesh = BoxMesh.new()
		var material := StandardMaterial3D.new()
		material.albedo_color = [Color.ORANGE, Color.CYAN, Color.RED, Color.WHITE, Color.YELLOW, Color.GREEN, Color.HOT_PINK, Color.BLUE][i]
		visual.material_override = material
		rival.add_child(visual)
		ai_cars.append(rival)

func update_ai(delta: float):
	for rival in ai_cars:
		var target_z := rival.position.z - (14.0 + float(rival.get_index()) * 0.35) * delta
		rival.position.z = target_z
		rival.position.x = lerpf(rival.position.x, sin(Time.get_ticks_msec() * 0.0004 + rival.position.z * 0.02) * 4.5, delta * 0.35)
		if rival.position.z < -510:
			rival.position.z = 60
			rival.position.x = randf_range(-5.0, 5.0)
		rival.move_and_slide()

func _physics_process(delta):
	if car == null:
		return
	if race_started and not race_finished:
		elapsed += delta
		update_ai(delta)
		update_race(delta)
	var throttle := Input.get_action_strength("accelerate") - Input.get_action_strength("reverse")
	var braking := Input.get_action_strength("brake")
	var steer := Input.get_action_strength("right") - Input.get_action_strength("left")
	var boost := 1.0 + 0.45 * Input.get_action_strength("nitro")
	var drift_strength := Input.get_action_strength("drift")
	car.rotate_y(-steer * (1.15 + drift_strength * 0.65) * delta)
	var forward := -car.global_transform.basis.z
	var target := forward * throttle * 24.0 * boost
	car.velocity.x = move_toward(car.velocity.x, target.x, 20.0 * delta)
	car.velocity.z = move_toward(car.velocity.z, target.z, 20.0 * delta)
	if braking > 0:
		car.velocity.x = move_toward(car.velocity.x, 0, 32.0 * delta)
		car.velocity.z = move_toward(car.velocity.z, 0, 32.0 * delta)
	car.velocity.y -= 22.0 * delta
	car.move_and_slide()
	car.position.x = clamp(car.position.x, -7.0, 7.0)
	speed.text = t("سرعت: ", "SPEED: ") + str(int(Vector2(car.velocity.x, car.velocity.z).length() * 3.6)) + " km/h"
	update_drift(delta)

func update_drift(delta: float):
	if GameManager.selected_mode != "drift" or not race_started:
		return
	if Input.is_action_pressed("drift"):
		var velocity := Vector2(car.velocity.x, car.velocity.z).length()
		if velocity > 8:
			drift_score += velocity * delta * 12.0

func update_race(_delta: float):
	if next_checkpoint < checkpoint_z.size():
		if car.position.z <= checkpoint_z[next_checkpoint]:
			next_checkpoint += 1
			status.text = t("چک‌پوینت ", "CHECKPOINT ") + str(next_checkpoint) + "/" + str(checkpoint_z.size())
			if next_checkpoint == checkpoint_z.size():
				finish_race()

func finish_race():
	if race_finished:
		return
	race_finished = true
	race_started = false
	var reward := 0
	var title := ""
	if GameManager.selected_mode == "drift":
		title = t("امتیاز دریفت", "DRIFT SCORE")
		reward = int(max(drift_score * 0.05, 100))
	else:
		title = t("زمان مسیر", "ROUTE TIME")
		reward = int(max(800 - elapsed * 8, 150))
		best_lap = elapsed
		var key := GameManager.selected_mode
		var previous := float(GameManager.best_times.get(key, 0.0))
		if previous <= 0 or elapsed < previous:
			GameManager.best_times[key] = elapsed
	GameManager.credits += reward
	GameManager.save_profile()
	show_finish(title, reward)

func show_finish(title: String, reward: int):
	finish_overlay = Control.new()
	finish_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	finish_overlay.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	finish_overlay.add_child(center)
	var panel := VBoxContainer.new()
	panel.custom_minimum_size = Vector2(520, 0)
	center.add_child(panel)
	var heading := Label.new()
	heading.text = t("مسیر کامل شد", "FINISH")
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 44)
	panel.add_child(heading)
	var result := Label.new()
	if GameManager.selected_mode == "drift":
		result.text = title + ": " + str(int(drift_score))
	else:
		result.text = title + ": " + format_time(elapsed)
	result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result.add_theme_font_size_override("font_size", 24)
	panel.add_child(result)
	var credits := Label.new()
	credits.text = t("پاداش", "REWARD") + ": +" + str(reward)
	credits.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(credits)
	var again := Button.new()
	again.text = t("دوباره", "RACE AGAIN")
	again.pressed.connect(func(): get_tree().reload_current_scene())
	panel.add_child(again)
	var menu := Button.new()
	menu.text = t("منوی اصلی", "MAIN MENU")
	menu.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/menu.tscn"))
	panel.add_child(menu)
	add_child(finish_overlay)

func format_time(value: float) -> String:
	var minutes := int(value) / 60
	var seconds := int(value) % 60
	var millis := int((value - int(value)) * 1000)
	return "%02d:%02d.%03d" % [minutes, seconds, millis]
