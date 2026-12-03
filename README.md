# ROAD OF PERSIA — Version 0.10 Test Build

Godot 4.3+ | Android landscape | GL Compatibility

This is the v0.10 playable test milestone on the existing test branch. It does not delete or replace earlier 0.9 work.

## Run
1. Download the repository branch ZIP.
2. Open Godot 4.3 or newer.
3. Import the folder containing project.godot.
4. Run the project and choose Start Race.

Branch: release/v0.10-test-build

## Included in v0.10
- Landscape 3D driving test with an extended Tehran–Alborz-inspired road, mountain silhouettes, roadside blocks, barriers, lane markings and street lights.
- R-01 vehicle model module loading from the included yuz.js GLB module, with procedural fallback.
- Garage selector for model modules available in the repository.
- Touch and keyboard controls, nitro and handbrake.
- Touch, tilt/gyroscope, steering-wheel and hybrid control settings.
- Chase, close chase, hood and cockpit camera settings.
- Steering sensitivity, master/music/SFX volume, weather and day/night settings with local persistence.
- Procedural original engine tone and ambient score generated at runtime.
- Season 1 story overview and game guide.

## Known test limitations
This is a playable vertical-slice test, not a finished photorealistic open-world release. Roadside architecture and distant mountains are procedural test assets. Full Tehran map data, traffic, rival AI, full missions, damage, advanced weather effects and Android profiling remain production tasks. Cockpit view is a camera position and does not guarantee a finished modeled interior. Gyroscope must be calibrated on a physical Android device. The model loader currently supports the repository's base64 GLB JavaScript modules; ordinary GLB files require a separate import route.

## Controls
W / Up accelerate; S / Down brake/reverse; A / Left steer left; D / Right steer right; Space nitro; Shift handbrake; Esc menu.
