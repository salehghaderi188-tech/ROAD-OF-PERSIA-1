extends CanvasLayer
class_name ROPCinematicDirector

var camera_rig: Node3D
var camera: Camera3D
var title_label: Label
var subtitle_label: Label
var skip_button: Button
var top_bar: ColorRect
var bottom_bar: ColorRect
var _finish_callback: Callable = Callable()
var _original_rig_position := Vector3.ZERO
var _original_camera_rotation := Vector3.ZERO
var _sequence_id := 0
var _active := false

func configure(rig: Node3D, active_camera: Camera3D) -> void:
	camera_rig = rig
	camera = active_camera

func _ready() -> void:
	layer = 12
	visible = false
	top_bar = ColorRect.new()
	top_bar.color = Color(0.0, 0.0, 0.0, 0.88)
	top_bar.anchor_right = 1.0
	top_bar.offset_bottom = 58.0
	add_child(top_bar)
	bottom_bar = ColorRect.new()
	bottom_bar.color = Color(0.0, 0.0, 0.0, 0.88)
	bottom_bar.anchor_top = 1.0
	bottom_bar.anchor_right = 1.0
	bottom_bar.offset_top = -62.0
	add_child(bottom_bar)
	title_label = Label.new()
	title_label.anchor_left = 0.08
	title_label.anchor_right = 0.92
	title_label.anchor_top = 0.38
	title_label.anchor_bottom = 0.52
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 34)
	title_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.67))
	add_child(title_label)
	subtitle_label = Label.new()
	subtitle_label.anchor_left = 0.08
	subtitle_label.anchor_right = 0.92
	subtitle_label.anchor_top = 0.52
	subtitle_label.anchor_bottom = 0.65
	subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle_label.add_theme_font_size_override("font_size", 20)
	add_child(subtitle_label)
	skip_button = Button.new()
	skip_button.text = "SKIP  »"
	skip_button.anchor_left = 1.0
	skip_button.anchor_right = 1.0
	skip_button.offset_left = -150.0
	skip_button.offset_right = -24.0
	skip_button.offset_top = 74.0
	skip_button.custom_minimum_size = Vector2(126.0, 54.0)
	skip_button.pressed.connect(skip)
	add_child(skip_button)

func play(title_text: String, subtitle_text: String, on_finished: Callable = Callable()) -> void:
	_sequence_id += 1
	var this_sequence := _sequence_id
	_active = true
	_finish_callback = on_finished
	if is_instance_valid(camera_rig):
		_original_rig_position = camera_rig.position
	if is_instance_valid(camera):
		_original_camera_rotation = camera.rotation
	title_label.text = title_text
	subtitle_label.text = subtitle_text
	visible = true
	if is_instance_valid(camera_rig):
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(camera_rig, "position", _original_rig_position + Vector3(0.0, 2.4, 4.2), 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		if is_instance_valid(camera):
			tween.tween_property(camera, "rotation_degrees", Vector3(-17.0, 0.0, 0.0), 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await get_tree().create_timer(2.8).timeout
	if this_sequence == _sequence_id and _active:
		_finish()

func skip() -> void:
	if _active:
		_sequence_id += 1
		_finish()

func _finish() -> void:
	if not _active:
		return
	_active = false
	visible = false
	if is_instance_valid(camera_rig):
		camera_rig.position = _original_rig_position
	if is_instance_valid(camera):
		camera.rotation = _original_camera_rotation
	var callback := _finish_callback
	_finish_callback = Callable()
	if callback.is_valid():
		callback.call()
