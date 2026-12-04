@tool
extends RefCounted

func run_audit() -> Dictionary:
	var report := {"scanned_scripts": 0, "errors": 0, "warnings": 0, "issues": []}
	_scan_directory("res://", report)
	return report

func _scan_directory(path: String, report: Dictionary) -> void:
	var directory := DirAccess.open(path)
	if directory == null:
		report.warnings += 1
		report.issues.append("WARN: Cannot open directory: " + path)
		return
	directory.list_dir_begin()
	var entry := directory.get_next()
	while entry != "":
		if entry.begins_with(".") or entry == ".godot":
			entry = directory.get_next()
			continue
		var full_path := path.path_join(entry)
		if directory.current_is_dir():
			if entry not in ["addons", "agents", "skills", "docs", "tests", "tools", "scripts", "scenes", "assets", "world", "vehicles", "audio", "cinematics"]:
				entry = directory.get_next()
				continue
			_scan_directory(full_path, report)
		elif entry.ends_with(".gd"):
			_check_script(full_path, report)
		entry = directory.get_next()
	directory.list_dir_end()

func _check_script(path: String, report: Dictionary) -> void:
	report.scanned_scripts += 1
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		report.errors += 1
		report.issues.append("ERROR: Cannot read " + path)
		return
	var script := GDScript.new()
	script.source_code = file.get_as_text()
	var error := script.reload()
	if error != OK:
		report.errors += 1
		report.issues.append("ERROR: GDScript parse failed: " + path + " (code " + str(error) + ")")
