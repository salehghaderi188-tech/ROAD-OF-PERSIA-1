extends Node
class_name ROPRaceEventManager

const RIVAL_SCRIPT = preload("res://scripts/rival_driver.gd")
const ROUTE_POINTS: Array[Vector3] = [
	Vector3(0.0, 0.0, -340.0),
	Vector3(4.0, 0.0, -620.0),
	Vector3(9.0, 0.0, -930.0),
	Vector3(18.0, 0.0, -1350.0),
	Vector3(30.0, 0.0, -1790.0),
	Vector3(22.0, 0.0, -2180.0),
	Vector3(16.5, 16.0, -2450.0),
	Vector3(8.0, 0.0, -2660.0),
	Vector3(-12.0, 0.0, -3080.0),
	Vector3(8.0, 0.0, -3500.0)
]
const SECRET_POINTS: Array[Vector3] = [
	Vector3(27.0, 0.0, -2225.0),
	Vector3(43.0, 0.0, -2295.0),
	Vector3(48.0, 0.0, -2425.0),
	Vector3(43.0, 0.0, -2555.0),
	Vector3(8.0, 0.0, -2660.0),
	Vector3(-34.0, 1.0, -2840.0),
	Vector3(-39.0, 2.0, -2960.0),
	Vector3(-12.0, 0.0, -3080.0)
]
const MODES := {
	"sprint": {"title":"TEHRAN TO ALBORZ — SPRINT", "subtitle":"از تهران تا گردنه؛ سریع‌ترین زمان را ثبت کن.", "limit":190.0, "goal":10},
	"checkpoint": {"title":"CHECKPOINT RUSH", "subtitle":"از تمام دروازه‌های مسیر عبور کن؛ هیچ نقطه‌ای را جا نگذار.", "limit":210.0, "goal":10},
	"time_trial": {"title":"TIME ATTACK", "subtitle":"با زمان محدود، مسیر کامل فصل اول را تمام کن.", "limit":150.0, "goal":10},
	"drift": {"title":"TEHRAN DRIFT ARENA", "subtitle":"ترمز دستی را نگه دار، سرعت را حفظ کن و امتیاز دریفت جمع کن.", "limit":80.0, "goal":2400},
	"stunt": {"title":"B1 SKYBREAK", "subtitle":"با سرعت مناسب از رمپ پل B1 بپر و سالم روی دهانه بعدی فرود بیا.", "limit":95.0, "goal":1},
	"pursuit": {"title":"GHOST PURSUIT", "subtitle":"از راننده سایه فرار کن و خودت را به البرز برسان.", "limit":180.0, "goal":10},
	"duo": {"title":"ARIANA'S DUO RUN", "subtitle":"همراه هم‌تیمی هوش مصنوعی، از رقبا جلو بزن.", "limit":200.0, "goal":10},
	"group": {"title":"ALBORZ CREW GRAND PRIX", "subtitle":"در رقابت گروهی با سه راننده رقیب به خط پایان برس.", "limit":210.0, "goal":9},
	"secret": {"title":"THE HIDDEN ROAD", "subtitle":"جاده قدیمی کرج، تونل خدماتی و مسیر معدن را کشف کن.", "limit":190.0, "goal":8}
}

var player: CharacterBody3D
var hud: CanvasLayer
var cinematic: Node
var status_label: Label
var score_label: Label
var active := false
var current_mode := ""
var elapsed := 0.0
var checkpoint_index := 0
var drift_score := 0.0
var rivals: Array[Node3D] = []
var config := ConfigFile.new()
var completed_events: Array = []

func configure(car: CharacterBody3D, hud_layer: CanvasLayer, cutscene: Node) -> void:
	player = car
	hud = hud_layer
	cinematic = cutscene
	config.load("user://road_of_persia_events.cfg")
	completed_events = config.get_value("progress", "completed", [])
	_build_event_hud()

func _build_event_hud() -> void:
	if not is_instance_valid(hud):
		return
	status_label = Label.new()
	status_label.name = "RaceEventStatus"
	status_label.anchor_left = 0.25
	status_label.anchor_right = 0.75
	status_label.offset_top = 18.0
	status_label.offset_bottom = 54.0
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 22)
	status_label.add_theme_color_override("font_color", Color(1.0, 0.91, 0.7))
	status_label.visible = false
	hud.add_child(status_label)
	score_label = Label.new()
	score_label.name = "RaceEventScore"
	score_label.anchor_left = 0.25
	score_label.anchor_right = 0.75
	score_label.offset_top = 54.0
	score_label.offset_bottom = 86.0
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_label.add_theme_font_size_override("font_size", 18)
	score_label.visible = false
	hud.add_child(score_label)

func get_mode_catalogue() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for key in MODES.keys():
		var item: Dictionary = MODES[key].duplicate()
		item["id"] = str(key)
		item["completed"] = completed_events.has(str(key))
		result.append(item)
	return result

func start_event(mode_id: String) -> void:
	if not MODES.has(mode_id):
		return
	_clear_rivals()
	current_mode = mode_id
	elapsed = 0.0
	checkpoint_index = 0
	drift_score = 0.0
	active = false
	if is_instance_valid(player):
		if player.has_meta("b1_jump_started"):
			player.remove_meta("b1_jump_started")
		if player.has_meta("b1_jump_landed"):
			player.remove_meta("b1_jump_landed")
	var mode: Dictionary = MODES[mode_id]
	if is_instance_valid(cinematic) and cinematic.has_method("play"):
		cinematic.call("play", str(mode.title), str(mode.subtitle), Callable(self, "_begin_event"))
	else:
		_begin_event()

func _begin_event() -> void:
	if not is_instance_valid(player):
		return
	active = current_mode != "free_drive"
	if current_mode == "free_drive":
		status_label.text = "FREE DRIVE  •  نقشه آزاد"
		status_label.visible = true
		score_label.visible = false
		return
	if current_mode == "duo":
		_spawn_rival("ARIANA • TEAMMATE", Color(0.05, 0.38, 0.72), 36.0, ROUTE_POINTS, null, Vector3(-3.5, 0.2, 9.0))
		_spawn_rival("RIVAL 01", Color(0.58, 0.10, 0.08), 37.0, ROUTE_POINTS, null, Vector3(3.5, 0.2, 17.0))
	elif current_mode == "group":
		_spawn_rival("RIVAL 01", Color(0.65, 0.12, 0.08), 39.0, ROUTE_POINTS, null, Vector3(-5.0, 0.2, 10.0))
		_spawn_rival("RIVAL 02", Color(0.12, 0.35, 0.62), 37.0, ROUTE_POINTS, null, Vector3(0.0, 0.2, 17.0))
		_spawn_rival("RIVAL 03", Color(0.68, 0.48, 0.08), 38.0, ROUTE_POINTS, null, Vector3(5.0, 0.2, 24.0))
	elif current_mode == "pursuit":
		_spawn_rival("SHADOW • PURSUER", Color(0.035, 0.045, 0.06), 38.0, Array[Vector3](), player, Vector3(-3.0, 0.2, 90.0))
		_spawn_rival("SHADOW 02", Color(0.10, 0.12, 0.15), 35.0, Array[Vector3](), player, Vector3(3.0, 0.2, 120.0))
	status_label.visible = true
	score_label.visible = true
	_update_labels()

func _process(delta: float) -> void:
	if not active or not is_instance_valid(player):
		return
	elapsed += delta
	var mode: Dictionary = MODES[current_mode]
	match current_mode:
		"drift":
			if Input.is_action_pressed("handbrake") and absf(float(player.get("speed_value"))) > 10.0:
				drift_score += absf(float(player.get("speed_value"))) * delta * 18.0
			if drift_score >= float(mode.goal):
				_finish_event(true, "DRIFT SCORE %05d" % int(drift_score))
		"stunt":
			if player.has_meta("b1_jump_landed"):
				_finish_event(true, "B1 JUMP LANDED")
		"secret":
			_update_checkpoints(delta, SECRET_POINTS)
		_:
			if current_mode != "free_drive":
				_update_checkpoints(delta, ROUTE_POINTS)
	if active and elapsed >= float(mode.limit):
		_finish_event(false, "TIME LIMIT")
	if active and current_mode == "pursuit":
		for rival in rivals:
			if is_instance_valid(rival) and rival.global_position.distance_to(player.global_position) < 5.5:
				_finish_event(false, "CAUGHT BY SHADOW")
				break
	_update_labels()

func _update_checkpoints(_delta: float, points: Array[Vector3]) -> void:
	if checkpoint_index >= points.size():
		_finish_event(true, "FINISH LINE")
		return
	var target_point: Vector3 = points[checkpoint_index]
	var player_point := player.global_position
	player_point.y = target_point.y
	if player_point.distance_to(target_point) < 19.0:
		checkpoint_index += 1
		if checkpoint_index >= points.size():
			_finish_event(true, "FINISH LINE")

func _update_labels() -> void:
	if not is_instance_valid(status_label) or not is_instance_valid(score_label):
		return
	var mode: Dictionary = MODES.get(current_mode, {})
	if mode.is_empty():
		return
	status_label.text = "%s  •  %03d s" % [str(mode.title), int(elapsed)]
	if current_mode == "drift":
		score_label.text = "DRIFT SCORE  %05d / %05d" % [int(drift_score), int(mode.goal)]
	elif current_mode == "stunt":
		score_label.text = "B1 JUMP  •  reach the bridge and land"
	else:
		var goal := int(mode.goal)
		score_label.text = "CHECKPOINT  %02d / %02d" % [mini(checkpoint_index + 1, goal), goal]

func _finish_event(success: bool, reason: String) -> void:
	if not active:
		return
	active = false
	_clear_rivals()
	if success and not completed_events.has(current_mode):
		completed_events.append(current_mode)
		config.set_value("progress", "completed", completed_events)
		config.save("user://road_of_persia_events.cfg")
	status_label.text = ("MISSION COMPLETE  ✓" if success else "MISSION FAILED  ✕") + "  •  " + reason
	score_label.text = "TIME %03d s  •  SCORE %05d" % [int(elapsed), int(drift_score)]
	status_label.visible = true
	score_label.visible = true

func _spawn_rival(name_value: String, color_value: Color, speed_value: float, route: Array[Vector3], chase: Node3D, offset: Vector3) -> void:
	var rival: CharacterBody3D = RIVAL_SCRIPT.new() as CharacterBody3D
	rival.call("configure", name_value, color_value, speed_value, route, chase)
	rival.position = player.global_position + offset
	get_parent().add_child(rival)
	rivals.append(rival)

func _clear_rivals() -> void:
	for rival in rivals:
		if is_instance_valid(rival):
			rival.queue_free()
	rivals.clear()

func stop_event() -> void:
	active = false
	_clear_rivals()
	if is_instance_valid(status_label):
		status_label.visible = false
	if is_instance_valid(score_label):
		score_label.visible = false
