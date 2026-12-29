extends Node

var selected_mode := "time_trial"
var selected_car := 0
var language := "fa"
var control_mode := "touch"
var camera_mode := "chase"
var graphics_quality := "standard"
var gyro_sensitivity := 1.0
var gyro_center_x := 0.0
var credits := 2500
var best_times := {}
var car_unlocks := [true, false, false, false, false, false, false, false, false, false, false]

func _ready():
	load_profile()

func mode_name(fa: bool) -> String:
	match selected_mode:
		"sprint":
			return "اسپرینت البرز" if fa else "ALBORZ SPRINT"
		"drift":
			return "دریفت گردنه" if fa else "MOUNTAIN DRIFT"
		"traffic":
			return "رانندگی آزاد ترافیک" if fa else "FREE TRAFFIC RUN"
		"crew":
			return "چالش گروهی" if fa else "CREW SHOWDOWN"
		"pursuit":
			return "فرار از تعقیب" if fa else "POLICE PURSUIT"
		"checkpoint":
			return "شکار امتیاز" if fa else "CHECKPOINT SCORE"
		"story":
			return "فصل یک: نبض جاده" if fa else "CHAPTER 1: ROAD PULSE"
		_:
			return "دو زمانی" if fa else "TIME TRIAL"

func start_mode(mode: String):
	selected_mode = mode
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func unlock_cost(car_index: int) -> int:
	return 1000 + car_index * 500

func buy_or_select(car_index: int) -> bool:
	if car_index < 0 or car_index >= car_unlocks.size():
		return false
	if not car_unlocks[car_index]:
		var cost := unlock_cost(car_index)
		if credits < cost:
			return false
		credits -= cost
		car_unlocks[car_index] = true
	selected_car = car_index
	save_profile()
	return true

func save_profile():
	var cfg := ConfigFile.new()
	cfg.set_value("profile", "credits", credits)
	cfg.set_value("profile", "selected_car", selected_car)
	cfg.set_value("profile", "best_times", best_times)
	cfg.set_value("profile", "unlocks", car_unlocks)
	cfg.set_value("profile", "control_mode", control_mode)
	cfg.set_value("profile", "camera_mode", camera_mode)
	cfg.set_value("profile", "graphics_quality", graphics_quality)
	cfg.set_value("profile", "gyro_sensitivity", gyro_sensitivity)
	cfg.set_value("profile", "gyro_center_x", gyro_center_x)
	cfg.set_value("ui", "lang", language)
	cfg.save("user://rop.cfg")

func load_profile():
	var cfg := ConfigFile.new()
	if cfg.load("user://rop.cfg") != OK:
		return
	credits = int(cfg.get_value("profile", "credits", credits))
	selected_car = int(cfg.get_value("profile", "selected_car", 0))
	control_mode = str(cfg.get_value("profile", "control_mode", control_mode))
	camera_mode = str(cfg.get_value("profile", "camera_mode", camera_mode))
	graphics_quality = str(cfg.get_value("profile", "graphics_quality", graphics_quality))
	gyro_sensitivity = float(cfg.get_value("profile", "gyro_sensitivity", gyro_sensitivity))
	gyro_center_x = float(cfg.get_value("profile", "gyro_center_x", gyro_center_x))
	language = str(cfg.get_value("ui", "lang", "fa"))
	best_times = cfg.get_value("profile", "best_times", {})
	var saved_unlocks: Array = cfg.get_value("profile", "unlocks", car_unlocks)
	if saved_unlocks.size() == car_unlocks.size():
		car_unlocks = saved_unlocks
