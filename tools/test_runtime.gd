extends SceneTree

var failures: Array[String] = []

func _initialize():
	call_deferred("run_tests")

func check(condition: bool, message: String):
	if not condition:
		failures.append(message)

func run_tests():
	var game_manager = root.get_node("GameManager")
	var menu_scene: PackedScene = load("res://scenes/menu.tscn")
	var menu = menu_scene.instantiate()
	root.add_child(menu)
	await process_frame
	await process_frame
	var menu_scroll: ScrollContainer = menu.find_child("MenuScroll", true, false)
	check(menu_scroll != null, "menu should be scrollable on short screens")
	if menu_scroll:
		check(menu_scroll.get_v_scroll_bar().max_value > 0.0, "menu content should scroll when it exceeds viewport height")
	menu.queue_free()
	await process_frame
	game_manager.selected_mode = "pursuit"
	var packed: PackedScene = load("res://scenes/main.tscn")
	var main = packed.instantiate()
	root.add_child(main)
	await create_timer(0.2).timeout

	check(main.ai_cars.size() == 2, "pursuit mode should spawn two highway units")
	check(main.cinematic_lines().size() == 2, "pursuit intro should include two dialogue lines")
	var map_fixture := Node3D.new()
	root.add_child(map_fixture)
	var map_features := [
		{"properties": {"highway": "primary"}, "geometry": {"type": "LineString", "coordinates": [[51.0, 35.0], [51.001, 35.0]]}},
		{"properties": {"waterway": "river"}, "geometry": {"type": "LineString", "coordinates": [[51.0, 35.0], [51.001, 35.0]]}},
		{"properties": {"building": "yes", "building:levels": "3"}, "geometry": {"type": "Polygon", "coordinates": [[[51.0, 35.0], [51.0001, 35.0], [51.0001, 35.0001], [51.0, 35.0001], [51.0, 35.0]]]}},
		{"properties": {"natural": "water"}, "geometry": {"type": "Polygon", "coordinates": [[[51.0, 35.0], [51.0001, 35.0], [51.0001, 35.0001], [51.0, 35.0001], [51.0, 35.0]]]}}
	]
	var map_counts: Dictionary = OSMMapBuilder.build(map_fixture, map_features, 35.0, 51.0, 1000.0)
	check(map_counts.roads == 1, "OSM road segments should be converted")
	check(map_counts.buildings == 1, "OSM buildings should be converted")
	check(map_counts.waterways == 2, "OSM water lines and polygons should be converted")
	check(map_fixture.get_node_or_null("OSM_primary") != null, "OSM roads should be batched into a map mesh")
	map_fixture.queue_free()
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
