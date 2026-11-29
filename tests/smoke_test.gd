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
	assert(race.get_node_or_null("MobileHUD") != null, "Mobile HUD was not created")
	assert(race.get_node_or_null("CameraRig") == null or player.get_node_or_null("CameraRig") != null, "Camera rig was not attached to the player")
	print("ROAD OF PERSIA SMOKE TEST PASSED: race scene, player car, visual hierarchy and mobile HUD loaded.")
	quit(0)
