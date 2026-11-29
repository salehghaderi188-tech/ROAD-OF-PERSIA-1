extends SceneTree

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	assert(packed != null, "Could not load the 3D race scene")
	var race := packed.instantiate()
	root.add_child(race)
	await process_frame
	var player := race.get_node_or_null("R01_CHEETAH")
	assert(player != null, "Player vehicle was not spawned")
	assert(player.get_child_count() > 0, "Player vehicle has no visual hierarchy")
	var hud := race.get_node_or_null("MobileHUD")
	assert(hud != null, "Mobile HUD was not created")
	var map_status := hud.get_node_or_null("MapSourceStatus") as Label
	assert(map_status != null, "Map source status is missing from the HUD")
	assert(map_status.text == "OSM MAP ACTIVE" or map_status.text == "TEST TRACK  •  MAP DATA MISSING", "Map source status is invalid")
	assert(race.get_node_or_null("CameraRig") == null or player.get_node_or_null("CameraRig") != null, "Camera rig was not attached to the player")
	print("ROAD OF PERSIA SMOKE TEST PASSED: race scene, player car, visual hierarchy and mobile HUD loaded.")
	quit(0)
