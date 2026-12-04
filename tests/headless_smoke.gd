extends SceneTree

const MODEL_LOADER = preload("res://scripts/runtime_model_loader.gd")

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
	if not (manifest is Dictionary) or not (manifest.get("models", []) is Array):
		push_error("Smoke test failed: vehicle manifest is invalid.")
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
		push_error("Smoke test failed: player vehicle node was not created.")
		instance.queue_free()
		quit(1)
		return
	if not player.vehicle_model_loaded:
		push_error("Smoke test failed: default YUZ GLB did not load. Reason: " + player.load_failure_reason)
		instance.queue_free()
		quit(1)
		return

	var loaded_count := 0
	var failed_sources: Array[String] = []
	for item in manifest.get("models", []):
		if not (item is Dictionary):
			continue
		var source := str(item.get("source", ""))
		if source == "" or not FileAccess.file_exists(source):
			failed_sources.append(source)
			continue
		var model := MODEL_LOADER.load_module_model(source, "smoke_" + str(item.get("id", loaded_count)))
		if model == null:
			failed_sources.append(source)
			continue
		MODEL_LOADER.fit_model_to_dimensions(
			model,
			float(item.get("target_width_m", 1.95)),
			float(item.get("target_height_m", 1.32)),
			float(item.get("target_length_m", 4.4))
		)
		if _count_meshes(model) == 0:
			failed_sources.append(source + " (no mesh)")
			model.free()
			continue
		loaded_count += 1
		model.free()

	if not failed_sources.is_empty():
		push_error("Smoke test failed. Vehicle models not loadable: " + ", ".join(failed_sources))
		instance.queue_free()
		quit(1)
		return
	if loaded_count != manifest.get("models", []).size():
		push_error("Smoke test failed: not all manifest vehicles were loaded.")
		instance.queue_free()
		quit(1)
		return
	print("ROAD OF PERSIA smoke test passed: scene, default player, and all ", loaded_count, " vehicle GLBs loaded and fitted.")
	instance.queue_free()
	quit(0)

func _count_meshes(node: Node) -> int:
	var count := 1 if node is MeshInstance3D and (node as MeshInstance3D).mesh != null else 0
	for child in node.get_children():
		count += _count_meshes(child)
	return count
