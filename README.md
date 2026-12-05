# ROAD OF PERSIA | جاده‌های پارس — نبض آسفالت

**Different Roads. One Destination.**

A Godot 4, Android-landscape 3D racing game project inspired by Iran's roads, landscapes and wildlife-themed original vehicle concepts.

## Download and open the Android test project

1. Download the ZIP from the branch link: https://github.com/salehghaderi188-tech/ROAD-OF-PERSIA-1/archive/refs/heads/rebuild/godot-clean-foundation.zip
2. Extract the ZIP on your phone.
3. In Godot 4.3, import the extracted folder that contains `project.godot`.
4. Open and run the project. The main menu is the startup scene.
5. Choose Garage to inspect the vehicle catalog, or Start Driving to test the three procedural environments.

Use the same Godot major/minor version (4.3) for this test build. This is a source-project ZIP, not an APK.

## Current rebuild branch

This branch is an incremental rebuild, not a finished commercial game.

Implemented in this branch:
- Main menu scene with working navigation to driving and garage.
- Dedicated 3D garage scene that loads the catalog's GLB files when available.
- Vehicle name, class and specification display.
- Persistent prototype tuning levels for engine, handling and suspension.
- Persistent master-volume setting.
- FreeLLMAPI developer-tooling guide and safe AI-agent rules.
- GitHub Actions workflow for headless Godot import and launch validation.

Still in development:
- Three selectable procedural driving blockouts are present: Alborz mountain pass, Tehran ring road and Dasht-e Kavir desert highway.
- Vehicle GLBs are listed in the catalog, but their file paths and import results still need a complete asset-by-asset audit.
- Engine and handling tuning affect the prototype controller; suspension remains a saved level without a suspension simulation.
- Camera modes include chase, hood and cockpit; mobile gyro, traffic, rival AI, missions, progression and Android APK export are not complete.
- CI validation is automated; physical Android device rendering, controls and performance still require user-device testing.

## Source assets

The root folder contains original GLB vehicle files and texture/import sidecars. Preserve source assets. Do not delete generated-looking PNGs or large JavaScript-named files until their role has been confirmed.

See:
- `docs/GAME_DESIGN.md`
- `docs/ASSET_INVENTORY.md`
- `docs/DEVELOPMENT_CHECKLIST.md`
- `docs/AI_TOOLING_FREELLMAPI.md`
- `docs/AI_AGENT_RULES.md`

## Validation

The GitHub Actions workflow imports/parses project resources and launches the menu, driving and garage scenes headlessly. Check the Actions tab for the latest run. This does not replace a visual test on the target Android phone.

Official Godot command-line reference:
https://docs.godotengine.org/en/4.3/tutorials/editor/command_line_tutorial.html
