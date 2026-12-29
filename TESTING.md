# Test Build 1.12

This build is for validation only. It is not a final release candidate.

## Desktop test
1. Open the project with Godot 4.9 dev1.
2. Run `res://scenes/menu.tscn`.
3. Switch language and start each race mode.
4. Use `W/A/S/D`, `S`, `X`, `Shift`, and `Space`.

## Automated project checks
Run `python3 tools/test_project.py` to verify required scenes, modes, inputs,
vehicle assets and Godot CI configuration without opening the engine.

## Controls
- `W`: accelerate
- `S`: brake
- `X`: reverse
- `A/D`: steer
- `Shift`: nitro
- `Space`: drift
- Touch buttons provide the same actions on mobile.

## Expected behavior
- A three-second countdown precedes the race.
- Checkpoints are crossed in order.
- Race completion shows time or drift score and reward.
- Profile credits, unlocks and best times persist between runs.
- Missing vehicle models are reported without crashing the scene.

## Known limitations
- Vehicle physics are prototype kinematics, not production-grade suspension or tire simulation.
- AI rivals use simple route-following behavior, not competitive race logic.
- The Alborz/Tehran route is a procedural blockout, not surveyed geography.
- Models and textures are imports for testing and may require licensing and performance review.
- Android export is not validated as a store-ready APK yet.
