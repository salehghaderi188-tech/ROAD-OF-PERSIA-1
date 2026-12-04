extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene_path := "res://scenes/main.tscn"
	if not ResourceLoader.exists(scene_path):
		push_error("Smoke test failed: main scene not found: " + scene_path)
		quit(1)
		return

	var manifest_path := "res://assets/vehicles/vehicle_manifest.json"
	if not FileAccess.file_exists(manifest_path):
		push_error("Smoke test failed: vehicle manifest missing.")
		quit(1)
		return
	var manifest = JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
	if not (manifest is Dictionary) or not manifest.has("models"):
		push_error("Smoke test failed: vehicle manifest is invalid.")
		quit(1)
		return
	for item in manifest.get("models", []):
		if item is Dictionary:
			var source := str(item.get("source", ""))
			if source == "" or not FileAccess.file_exists(source):
				push_error("Smoke test failed: manifest source missing: " + source)
				quit(1)
				return

	var packed := load(scene_path) as PackedScene
	if packed == null:
		push_error("Smoke test failed: main scene could not be loaded.")
		quit(1)
		return
	var instance := packed.instantiate()
	root.add_child(instance)
	await process_frame
	await process_frame

	var player := instance.get_node_or_null("PLAYER_VEHICLE") as PlayerCar
	if player == null:
		push_error("Smoke test failed: player car node was not created.")
		instance.queue_free()
		quit(1)
		return
	if not player.vehicle_model_loaded:
		push_error("Smoke test failed: default YUZ GLB did not load; fallback vehicle was used.")
		instance.queue_free()
		quit(1)
		return
	if player.visual_root == null or player.visual_root.get_child_count() == 0:
		push_error("Smoke test failed: vehicle visual hierarchy is empty.")
		instance.queue_free()
		quit(1)
		return

	print("ROAD OF PERSIA smoke test: scene, manifest and default YUZ GLB loaded.")
	instance.queue_free()
	quit(0)
