extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene_path := "res://scenes/main.tscn"
	if not ResourceLoader.exists(scene_path):
		push_error("Smoke test failed: main scene not found: " + scene_path)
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
	if not is_instance_valid(instance):
		push_error("Smoke test failed: main scene instance is invalid.")
		quit(1)
		return
	print("ROAD OF PERSIA smoke test: main scene instantiated.")
	instance.queue_free()
	quit(0)
