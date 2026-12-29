extends SceneTree

var failures: Array[String] = []

func _initialize():
	call_deferred("run_tests")

func check(condition: bool, message: String):
	if not condition:
		failures.append(message)

func run_tests():
	var game_manager = root.get_node("GameManager")
	game_manager.selected_mode = "pursuit"
	var packed: PackedScene = load("res://scenes/main.tscn")
	var main = packed.instantiate()
	root.add_child(main)
	await create_timer(0.2).timeout

	check(main.ai_cars.size() == 2, "pursuit mode should spawn two highway units")
	check(main.cinematic_lines().size() == 2, "pursuit intro should include two dialogue lines")
	for _weather in range(4):
		main.cycle_weather()
	check(main.weather_index == 0, "weather cycle should wrap after four states")
	main.toggle_radio()
	check(main.radio_player.stream_paused, "radio toggle should mute playback")
	main.toggle_radio()
	check(not main.radio_player.stream_paused, "radio toggle should restore playback")

	main.car.position = Vector3(-12, 1, -150)
	main.update_shortcuts()
	check(main.used_shortcuts.has("mine"), "mine route should be discoverable")
	main.car.position = Vector3(12, 1, -340)
	main.update_shortcuts()
	check(main.used_shortcuts.has("bridge"), "bridge route should be discoverable")

	await create_timer(6.0).timeout
	check(not main.cinematic_active, "intro should return control to the follow camera")
	check(main.race_started, "race should begin after cinematic and countdown")
	for checkpoint in main.checkpoint_z:
		main.car.position.z = checkpoint - 1.0
		main.update_race(0.0)
	check(main.race_finished, "crossing all checkpoints should finish the event")

	if failures.is_empty():
		print("RUNTIME TEST PASSED")
		quit(0)
	else:
		for failure in failures:
			printerr("RUNTIME TEST FAILED: " + failure)
		quit(1)
