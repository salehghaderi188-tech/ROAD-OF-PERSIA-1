@tool
extends EditorPlugin

const AUDIT_SCRIPT := "res://addons/rop_devtools/project_audit.gd"
const VEHICLE_AUDIT_SCRIPT := "res://tools/vehicle_asset_audit.gd"

func _enter_tree() -> void:
	add_tool_menu_item("ROAD OF PERSIA: Audit Project", _run_audit)
	add_tool_menu_item("ROAD OF PERSIA: Audit Vehicle Assets", _run_vehicle_audit)

func _exit_tree() -> void:
	remove_tool_menu_item("ROAD OF PERSIA: Audit Project")
	remove_tool_menu_item("ROAD OF PERSIA: Audit Vehicle Assets")

func _run_audit() -> void:
	var script := load(AUDIT_SCRIPT)
	if script == null:
		push_error("ROAD OF PERSIA DevTools: audit script not found.")
		return
	var audit = script.new()
	var report: Dictionary = audit.run_audit()
	print("\n========== ROAD OF PERSIA PROJECT AUDIT ==========")
	print("Scanned scripts: ", report.get("scanned_scripts", 0))
	print("Errors: ", report.get("errors", 0))
	print("Warnings: ", report.get("warnings", 0))
	for issue in report.get("issues", []):
		print(issue)
	print("==================================================\n")

func _run_vehicle_audit() -> void:
	var script := load(VEHICLE_AUDIT_SCRIPT)
	if script == null:
		push_error("ROAD OF PERSIA DevTools: vehicle audit tool not found.")
		return
	var audit = script.new()
	var report: Dictionary = audit.run_audit()
	print("\n========== ROAD OF PERSIA VEHICLE AUDIT ==========")
	print("Models in manifest: ", report.get("models", 0))
	print("Available sources: ", report.get("available", 0))
	print("Missing sources: ", report.get("missing", 0))
	for issue in report.get("issues", []):
		print(issue)
	print("==================================================\n")
