@tool
extends RefCounted

func run_audit() -> Dictionary:
	var report := {"models": 0, "available": 0, "missing": 0, "issues": []}
	var manifest_path := "res://assets/vehicles/vehicle_manifest.json"
	if not FileAccess.file_exists(manifest_path):
		report.missing = 1
		report.issues.append("ERROR: Vehicle manifest is missing: " + manifest_path)
		return report

	var parsed = JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
	if not (parsed is Dictionary) or not parsed.has("models"):
		report.missing = 1
		report.issues.append("ERROR: Vehicle manifest JSON is invalid or has no models array.")
		return report

	for item in parsed.get("models", []):
		if not (item is Dictionary):
			report.missing += 1
			report.issues.append("ERROR: Invalid vehicle entry in manifest.")
			continue
		report.models += 1
		var name := str(item.get("name", "Unnamed vehicle"))
		var source := str(item.get("source", ""))
		var backup := str(item.get("backup", ""))
		var selected := source
		if selected == "" or not FileAccess.file_exists(selected):
			if backup != "" and FileAccess.file_exists(backup):
				selected = backup
				report.issues.append("WARN: %s uses backup source: %s" % [name, backup])
			else:
				report.missing += 1
				report.issues.append("ERROR: %s source not found: %s" % [name, source])
				continue

		if selected.get_extension().to_lower() == "glb":
			var file := FileAccess.open(selected, FileAccess.READ)
			if file == null or file.get_length() < 20:
				report.missing += 1
				report.issues.append("ERROR: %s GLB is unreadable or too small: %s" % [name, selected])
				continue
			var header := file.get_buffer(12)
			var actual_size := file.get_length()
			file.close()
			if header.size() < 12 or header.decode_u32(0) != 0x46546C67:
				report.missing += 1
				report.issues.append("ERROR: %s does not have a valid GLB header: %s" % [name, selected])
				continue
			if header.decode_u32(8) > actual_size:
				report.missing += 1
				report.issues.append("ERROR: %s GLB header length exceeds file size: %s" % [name, selected])
				continue
		report.available += 1

	if report.models == 0:
		report.issues.append("WARN: Manifest contains no vehicle entries.")
	return report
