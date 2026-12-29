# Test Build 0.14

This build is for validation only. It is not a final release candidate.

## Desktop test
1. Open the project with Godot 4.9 dev1.
2. Run `res://scenes/menu.tscn`.
3. Switch language and start each of the eight race/story modes.
4. Use `W/A/S/D`, `S`, `X`, `Shift`, and `Space`.
5. Confirm all menu entries remain reachable by scrolling on short displays.
6. Skip or watch the R-YUZ.GAME opening and confirm the cheetah/leopard profile.
7. Start story mode and confirm forest, tent, campfire, twilight and character dialogue.

## Automated project checks
Run `python3 tools/test_project.py` to verify required scenes, modes, inputs,
vehicle assets and Godot CI configuration without opening the engine.
Run `godot --headless --path . --script res://tools/test_runtime.gd` to exercise
weather, radio, shortcuts, pursuit intro and race completion at runtime.

## Controls
- `W`: accelerate
- `S`: brake
- `X`: reverse
- `A/D`: steer
- `Shift`: nitro
- `Space`: drift
- Touch buttons and the on-screen wheel provide the same actions on mobile; gyro/tilt is optional.
- Settings include camera choice, tilt calibration and low/standard/high performance presets.
- Devices without a gravity sensor retain touch steering; test quality presets on low-, mid- and high-end phones.
- Top-right `WEATHER` cycles clear, rain, fog and snow; `RADIO` toggles the original synthesized radio motif.
- Day and night transition automatically during a race.

## Expected behavior
- A three-second countdown precedes the race.
- Checkpoints are crossed in order.
- Race completion shows time or drift score and reward.
- Profile credits, unlocks and best times persist between runs.
- Missing vehicle models are reported without crashing the scene.
- Mine and bridge shortcuts can be entered from the left/right branch lanes.
- Pursuit heat rises when police units close in and falls when the player opens distance.
- Crew members and rivals appear with distinct names/colors in crew events.
- Story/race intros show character dialogue and can be skipped.
- The canyon shortcut passes above the river, and the mine route reconnects to the main road.

## Known limitations
- Vehicle physics are prototype kinematics, not production-grade suspension or tire simulation.
- AI rivals use simple route-following behavior, not competitive race logic.
- The Alborz/Tehran route is a procedural blockout, not surveyed geography.
- Models and textures are imports for testing and may require licensing and performance review.
- Android export is not validated as a store-ready APK yet.

## Real map source
`python3 tools/build_tehran_osm.py` downloads a test-region GeoJSON extract covering Tehran,
Karaj, Alborz roads, buildings and environment context. The generated extract is intentionally
not committed because it can be large. OpenStreetMap attribution and ODbL terms apply.
When the file exists, the race scene batches nearby mapped roads and water lines and adds
approximate 3D building masses; the main race route remains a separate test blockout.
