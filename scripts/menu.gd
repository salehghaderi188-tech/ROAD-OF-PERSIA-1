extends Control

const SETTINGS_PATH := "user://road_of_persia_settings.cfg"
var language := "fa"
var volume_value := 0.8
var settings_panel: PanelContainer
var settings_box: VBoxContainer

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		volume_value = clampf(float(config.get_value("audio", "master_volume", 0.8)), 0.0, 1.0)
		language = str(config.get_value("ui", "language", "fa"))
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume_value, 0.001)))
	_build_ui()

func _tr(fa: String, en: String) -> String:
	return fa if language == "fa" else en

func _build_ui() -> void:
	var background := ColorRect.new()
	background.color = Color(0.012, 0.022, 0.038)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var accent := ColorRect.new()
	accent.color = Color(0.82, 0.20, 0.075)
	accent.anchor_left = 0.988
	accent.anchor_right = 1.0
	accent.anchor_bottom = 1.0
	add_child(accent)

	var language_button := Button.new()
	language_button.text = "EN" if language == "fa" else "فا"
	language_button.anchor_left = 1.0
	language_button.anchor_right = 1.0
	language_button.offset_left = -112
	language_button.offset_top = 20
	language_button.offset_right = -24
	language_button.offset_bottom = 66
	language_button.pressed.connect(_toggle_language)
	add_child(language_button)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(460, 0)
	column.add_theme_constant_override("separation", 10)
	center.add_child(column)

	var studio := Label.new()
	studio.text = "R-YUZ.GAME  |  PRESENTS"
	studio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	studio.add_theme_font_size_override("font_size", 17)
	studio.modulate = Color(0.94, 0.57, 0.32)
	column.add_child(studio)

	var title := Label.new()
	title.text = "ROAD OF PERSIA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	column.add_child(title)

	var subtitle := Label.new()
	subtitle.text = _tr("جاده‌های پارس — نبض آسفالت", "ROADS OF PERSIA — THE PULSE OF ASPHALT")
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 20)
	column.add_child(subtitle)

	var tagline := Label.new()
	tagline.text = "DIFFERENT ROADS. ONE DESTINATION."
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tagline.add_theme_font_size_override("font_size", 13)
	tagline.modulate = Color(0.65, 0.72, 0.8)
	column.add_child(tagline)

	var spacer := Control.new()
	spacer.custom_minimum_size.y = 10
	column.add_child(spacer)

	_add_menu_button(column, _tr("شروع رانندگی", "START DRIVING"), _start_driving)
	_add_menu_button(column, _tr("مسابقه سریع", "QUICK RACE"), _start_driving)
	_add_menu_button(column, _tr("گاراژ سه‌بعدی و تیونینگ", "3D GARAGE & TUNING"), _open_garage)
	_add_menu_button(column, _tr("تنظیمات بازی و کنترل", "GAME & CONTROL SETTINGS"), _toggle_settings)
	_add_menu_button(column, _tr("راهنمای نقشه و محیط‌ها", "MAP & ENVIRONMENT GUIDE"), _show_map_guide)
	_add_menu_button(column, _tr("حالت داستانی", "STORY MODE"), _show_story_notice)
	_add_menu_button(column, _tr("خروج از بازی", "EXIT GAME"), _exit_game)

	settings_panel = PanelContainer.new()
	settings_panel.visible = false
	column.add_child(settings_panel)
	settings_box = VBoxContainer.new()
	settings_panel.add_child(settings_box)
	_build_settings_contents()

	var status := Label.new()
	status.text = _tr("نسخه 0.11 | نسخه آزمایشی توسعه", "VERSION 0.11 | DEVELOPMENT TEST BUILD")
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.modulate = Color(0.58, 0.67, 0.76)
	status.add_theme_font_size_override("font_size", 12)
	column.add_child(status)

func _build_settings_contents() -> void:
	for child in settings_box.get_children():
		child.queue_free()
	var volume_title := Label.new()
	volume_title.text = _tr("صدای اصلی بازی", "MASTER VOLUME")
	settings_box.add_child(volume_title)
	var volume_slider := HSlider.new()
	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.step = 0.01
	volume_slider.value = volume_value
	volume_slider.value_changed.connect(_on_volume_changed)
	settings_box.add_child(volume_slider)
	var gyro_button := Button.new()
	gyro_button.text = _tr("کنترل ژیروسکوپ: در حال توسعه", "GYROSCOPE STEERING: IN DEVELOPMENT")
	gyro_button.disabled = true
	settings_box.add_child(gyro_button)
	var camera_note := Label.new()
	camera_note.text = _tr("حالت دوربین در محیط رانندگی با دکمه CAM تغییر می‌کند.", "Change camera mode in driving with the CAM button.")
	camera_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	settings_box.add_child(camera_note)

func _add_menu_button(parent: VBoxContainer, caption: String, action: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 46)
	button.add_theme_font_size_override("font_size", 17)
	button.pressed.connect(action)
	parent.add_child(button)

func _toggle_language() -> void:
	language = "en" if language == "fa" else "fa"
	_save_settings()
	for child in get_children():
		child.queue_free()
	_build_ui()

func _start_driving() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _open_garage() -> void:
	get_tree().change_scene_to_file("res://scenes/garage.tscn")

func _toggle_settings() -> void:
	settings_panel.visible = not settings_panel.visible

func _show_map_guide() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = _tr("راهنمای محیط‌های آزمایشی", "TEST ENVIRONMENTS")
	dialog.dialog_text = _tr("البرز: مسیر کوهستانی آزمایشی با صخره و درخت.\nتهران: بزرگراه شهری آزمایشی با ساختمان و جداکننده.\nکویر: جاده بیابانی آزمایشی با تپه‌های شنی.\nاین‌ها هنوز نقشه جغرافیایی دقیق و کامل ایران نیستند.", "ALBORZ: mountain-road blockout.\nTEHRAN: urban-highway blockout.\nDESERT: desert-road blockout.\nThese are not yet a geographically accurate full map of Iran.")
	add_child(dialog)
	dialog.popup_centered()

func _show_story_notice() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = _tr("حالت داستانی", "STORY MODE")
	dialog.dialog_text = _tr("مأموریت‌های داستانی هنوز در حال توسعه هستند.", "Story missions are still in development.")
	add_child(dialog)
	dialog.popup_centered()

func _exit_game() -> void:
	get_tree().quit()

func _on_volume_changed(value: float) -> void:
	volume_value = value
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(value, 0.001)))
	_save_settings()

func _save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "master_volume", volume_value)
	config.set_value("ui", "language", language)
	config.save(SETTINGS_PATH)
