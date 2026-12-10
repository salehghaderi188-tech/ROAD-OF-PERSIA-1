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

	var regional_world := instance.get_node_or_null("Season01_Tehran_Alborz")
	if regional_world == null or regional_world.get_child_count() < 7:
		push_error("Smoke test failed: seven-zone Tehran-Alborz world was not generated.")
		instance.queue_free()
		quit(1)
		return
	var region_signs := regional_world.find_children("RegionSignText_*", "Label3D", true, false)
	if region_signs.size() < 7:
		push_error("Smoke test failed: regional road signs are missing.")
		instance.queue_free()
		quit(1)
		return
	var speed_signs := regional_world.find_children("RegionTrafficSpeedLabel_*", "Label3D", true, false)
	if speed_signs.size() < 7:
		push_error("Smoke test failed: zone speed-limit signs are missing.")
		instance.queue_free()
		quit(1)
		return

	var player := instance.get_node_or_null("R01_CHEETAH") as PlayerCar
	if player == null:
		push_error("Smoke test failed: player car node was not created.")
		instance.free()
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

	var menu: RoadOfPersiaMenu = null
	for child in instance.get_children():
		if child is RoadOfPersiaMenu:
			menu = child as RoadOfPersiaMenu
			break
	if menu == null:
		push_error("Smoke test failed: game menu was not created.")
		instance.free()
		quit(1)
		return
	menu.call("_garage")
	await process_frame
	var garage_entries = menu.get("garage_entries")
	if not (garage_entries is Array) or garage_entries.size() < 11:
		push_error("Smoke test failed: vehicle catalogue does not contain all 11 GLB entries.")
		instance.free()
		quit(1)
		return
	var thumbnails := menu.find_children("*", "SubViewport", true, false)
	if thumbnails.size() < 11:
		push_error("Smoke test failed: vehicle catalogue 3D thumbnails were not created.")
		instance.free()
		quit(1)
		return
	menu.call("_open_vehicle_showroom", 0)
	await process_frame
	await process_frame
	var preview_model = menu.get("garage_preview_model")
	if preview_model == null or not is_instance_valid(preview_model):
		push_error("Smoke test failed: 3D showroom did not instantiate the first vehicle model.")
		instance.free()
		quit(1)
		return
	var preview_viewport = menu.get("garage_preview_viewport") as SubViewport
	if preview_viewport == null or preview_viewport.find_child("GarageInterior", true, false) == null:
		push_error("Smoke test failed: detailed 3D garage interior was not created.")
		instance.free()
		quit(1)
		return
	var garage_interior = preview_viewport.find_child("GarageInterior", true, false)
	if garage_interior.find_child("VehicleDisplayPlatform", true, false) == null or garage_interior.find_child("GarageBrandSign", true, false) == null or garage_interior.find_children("ShowroomCeilingLight", "OmniLight3D", true, false).size() < 3:
		push_error("Smoke test failed: garage platform, brand signage or showroom lighting is missing.")
		instance.free()
		quit(1)
		return
	print("ROAD OF PERSIA smoke test: default YUZ GLB, 11-car catalogue, 3D vehicle preview and detailed garage interior loaded.")
	instance.queue_free()
	quit(0)
