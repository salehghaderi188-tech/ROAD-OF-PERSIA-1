@tool
extends EditorPlugin

const AUDIT_SCRIPT := "res://addons/rop_devtools/project_audit.gd"

func _enter_tree() -> void:
	add_tool_menu_item("ROAD OF PERSIA: Audit Project", _run_audit)

func _exit_tree() -> void:
	remove_tool_menu_item("ROAD OF PERSIA: Audit Project")

func _run_audit() -> void:
	var script := load(AUDIT_SCRIPT)
	if script == null:
		push_error("ROAD OF PERSIA DevTools: audit script not found.")
		return
	var audit = script.new()
	var report: Dictionary = audit.run_audit()
	print("\n========== ROAD OF PERSIA AUDIT ==========")
	print("Scanned scripts: ", report.get("scanned_scripts", 0))
	print("Errors: ", report.get("errors", 0))
	print("Warnings: ", report.get("warnings", 0))
	for issue in report.get("issues", []):
		print(issue)
	print("==========================================\n")
