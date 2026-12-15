extends SceneTree

const PlayerCarScript = preload("res://scripts/player_car.gd")
const MenuScript = preload("res://scripts/game_menu.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var race_event_script = load("res://scripts/race_event_manager.gd")
	if race_event_script == null:
		push_error("Smoke test failed: race event manager script could not be loaded; inspect the parser error above.")
		quit(1)
		return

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
	var region_signs := regional_world.find_children("RegionSignText", "Label3D", true, false)
	if region_signs.size() < 7:
		push_error("Smoke test failed: regional road signs are missing.")
		instance.queue_free()
		quit(1)
		return
	var detail_layer := instance.get_node_or_null("Season01_Tehran_Alborz_Details")
	if detail_layer == null or detail_layer.get_child_count() < 7:
		push_error("Smoke test failed: detailed regional environment layer is missing.")
		instance.queue_free()
		quit(1)
		return
	var traffic_signals := detail_layer.find_children("TrafficSignal_Red_*", "MeshInstance3D", true, false)
	var crosswalks := detail_layer.find_children("Crosswalk_Stripe_*", "MeshInstance3D", true, false)
	var checkpoints := detail_layer.find_children("RaceCheckpointLabel", "Label3D", true, false)
	if traffic_signals.size() < 6 or crosswalks.size() < 18 or checkpoints.size() < 7:
		push_error("Smoke test failed: detail counts signals=%d crossings=%d checkpoints=%d." % [traffic_signals.size(), crosswalks.size(), checkpoints.size()])
		instance.queue_free()
		quit(1)
		return
	var route_expansion := instance.get_node_or_null("Season01_Routes_B1_And_Hidden_Roads")
	if route_expansion == null:
		push_error("Smoke test failed: B1 bridge and connected route expansion is missing.")
		instance.queue_free()
		quit(1)
		return
	var b1_bridge := route_expansion.get_node_or_null("B1_BILGHAN_JUMP_BRIDGE")
	if b1_bridge == null or b1_bridge.get_node_or_null("B1_JumpLaunchTrigger") == null or b1_bridge.get_node_or_null("B1_JumpLandingZone") == null:
		push_error("Smoke test failed: B1 jump bridge deck, launch trigger or landing zone is missing.")
		instance.queue_free()
		quit(1)
		return
	for route_name in ["SECRET_OLD_KARAJ_ROAD_LOOP", "SECRET_OLD_CHALOUS_BACKROAD", "WEST_TEHRAN_UNDERPASS", "KARAJ_ELEVATED_OVERPASS", "SECRET_SERVICE_TUNNEL", "HIDDEN_QUARRY_CUTTHROUGH"]:
		if route_expansion.get_node_or_null(route_name) == null:
			push_error("Smoke test failed: connected route is missing: " + route_name)
			instance.queue_free()
			quit(1)
			return
	var missions_path := "res://missions/season01_missions.json"
	if not FileAccess.file_exists(missions_path):
		push_error("Smoke test failed: Season 1 mission catalogue is missing.")
		instance.queue_free()
		quit(1)
		return
	var mission_data = JSON.parse_string(FileAccess.get_file_as_string(missions_path))
	if not (mission_data is Dictionary) or mission_data.get("missions", []).size() < 9:
		push_error("Smoke test failed: Season 1 mission catalogue is incomplete.")
		instance.queue_free()
		quit(1)
		return

	var player := instance.get_node_or_null("R01_CHEETAH") as PlayerCarScript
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

	var event_manager := instance.get_node_or_null("RaceEventManager")
	var cinematic_director := instance.get_node_or_null("CinematicDirector")
	if event_manager == null or cinematic_director == null:
		push_error("Smoke test failed: race event manager or cinematic director is missing.")
		instance.queue_free()
		quit(1)
		return
	var event_catalogue = event_manager.call("get_mode_catalogue")
	if not (event_catalogue is Array) or event_catalogue.size() < 9:
		push_error("Smoke test failed: race mode catalogue is incomplete.")
		instance.queue_free()
		quit(1)
		return

	var menu: MenuScript = null
	for child in instance.get_children():
		if child is MenuScript:
			menu = child as MenuScript
			break
	if menu == null:
		push_error("Smoke test failed: game menu was not created.")
		instance.free()
		quit(1)
		return

	var hud := instance.get_node_or_null("GameplayHUD") as CanvasLayer
	if hud == null:
		push_error("Smoke test failed: gameplay HUD is missing.")
		instance.free()
		quit(1)
		return
	var touch_controls := hud.find_children("TouchControl_*", "Button", true, false)
	if touch_controls.size() < 6:
		push_error("Smoke test failed: mobile touch controls are incomplete.")
		instance.free()
		quit(1)
		return
	var audio_manager := instance.get_node_or_null("RoadAudioManager")
	if audio_manager == null:
		push_error("Smoke test failed: audio manager is missing.")
		instance.free()
		quit(1)
		return
	var music_player := audio_manager.get_node_or_null("MenuMusicGenerator") as AudioStreamPlayer
	if music_player == null or not music_player.playing:
		push_error("Smoke test failed: synthesized menu music is not playing.")
		instance.free()
		quit(1)
		return

	menu.call("_garage")
	await process_frame
	var garage_entries = menu.get("garage_entries")
	if not (garage_entries is Array) or garage_entries.size() < 19:
		push_error("Smoke test failed: vehicle catalogue does not contain all 19 vehicle entries.")
		instance.free()
		quit(1)
		return
	var thumbnails := menu.find_children("VehicleThumbnail_*", "SubViewport", true, false)
	if thumbnails.size() < 19:
		push_error("Smoke test failed: vehicle catalogue is missing 3D image previews.")
		instance.free()
		quit(1)
		return
	for thumbnail in thumbnails:
		var thumbnail_meshes := thumbnail.find_children("*", "MeshInstance3D", true, false)
		if thumbnail_meshes.is_empty():
			push_error("Smoke test failed: a vehicle thumbnail viewport contains no loaded 3D mesh: " + thumbnail.name)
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
	var showroom_meshes := preview_model.find_children("*", "MeshInstance3D", true, false)
	if showroom_meshes.is_empty():
		push_error("Smoke test failed: showroom root exists but contains no visible 3D vehicle meshes.")
		instance.free()
		quit(1)
		return
	print("ROAD OF PERSIA smoke test: regional map, default YUZ GLB, 19 rendered vehicle meshes, showroom, mobile controls and menu music loaded.")
	instance.queue_free()
	quit(0)
