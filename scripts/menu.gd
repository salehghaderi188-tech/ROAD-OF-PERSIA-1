extends Control

const SETTINGS_PATH := "user://road_of_persia_settings.cfg"
var settings_panel: PanelContainer

func _ready() -> void:
	var config := ConfigFile.new()
	var volume := 0.8
	if config.load(SETTINGS_PATH) == OK:
		volume = float(config.get_value("audio", "master_volume", 0.8))
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.001)))
	_build_ui(volume)

func _build_ui(volume: float) -> void:
	var background := ColorRect.new()
	background.color = Color(0.018, 0.032, 0.052)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var accent := ColorRect.new()
	accent.color = Color(0.78, 0.19, 0.075)
	accent.anchor_right = 0.012
	accent.anchor_bottom = 1.0
	add_child(accent)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(430, 0)
	column.add_theme_constant_override("separation", 14)
	center.add_child(column)
	var studio := Label.new()
	studio.text = "R-YUZ.GAME  |  PRESENTS"
	studio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	studio.add_theme_font_size_override("font_size", 17)
	studio.modulate = Color(0.92, 0.58, 0.35)
	column.add_child(studio)
	var title := Label.new()
	title.text = "ROAD OF PERSIA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	column.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "جاده‌های پارس — نبض آسفالت"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 23)
	column.add_child(subtitle)
	var tagline := Label.new()
	tagline.text = "DIFFERENT ROADS. ONE DESTINATION."
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tagline.add_theme_font_size_override("font_size", 13)
	tagline.modulate = Color(0.65, 0.72, 0.8)
	column.add_child(tagline)
	var spacer := Control.new()
	spacer.custom_minimum_size.y = 24
	column.add_child(spacer)
	_add_menu_button(column, "شروع رانندگی", _start_driving)
	_add_menu_button(column, "گاراژ سه‌بعدی و تیونینگ", _open_garage)
	_add_menu_button(column, "تنظیمات صدا", _toggle_settings)
	settings_panel = PanelContainer.new()
	settings_panel.visible = false
	column.add_child(settings_panel)
	var settings_box := VBoxContainer.new()
	settings_panel.add_child(settings_box)
	var volume_title := Label.new()
	volume_title.text = "صدای اصلی بازی"
	settings_box.add_child(volume_title)
	var volume_slider := HSlider.new()
	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.step = 0.01
	volume_slider.value = volume
	volume_slider.value_changed.connect(_on_volume_changed)
	settings_box.add_child(volume_slider)
	var status := Label.new()
	status.text = "نسخه بازسازی | مرحله توسعه و تست"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.modulate = Color(0.58, 0.67, 0.76)
	status.add_theme_font_size_override("font_size", 12)
	column.add_child(status)

func _add_menu_button(parent: VBoxContainer, caption: String, action: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 54)
	button.add_theme_font_size_override("font_size", 20)
	button.pressed.connect(action)
	parent.add_child(button)

func _start_driving() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _open_garage() -> void:
	get_tree().change_scene_to_file("res://scenes/garage.tscn")

func _toggle_settings() -> void:
	settings_panel.visible = not settings_panel.visible

func _on_volume_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(value, 0.001)))
	var config := ConfigFile.new()
	config.set_value("audio", "master_volume", value)
	config.save(SETTINGS_PATH)
