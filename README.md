# ROAD OF PERSIA | جاده‌های پارس — نبض آسفالت

**Different Roads. One Destination.**

A Godot 4, Android-landscape 3D racing game project inspired by Iran's roads, landscapes and wildlife-themed original vehicle concepts.

## Open the project

1. Install Godot 4.3 or a compatible Godot 4 release.
2. Download this branch or clone the repository.
3. In Godot Project Manager, import the folder containing `project.godot`.
4. Run the project. The main menu opens first.
5. Choose **Garage** to inspect the GLB vehicle catalog or **Start Driving** to enter the current driving blockout.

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
- The driving scene still uses a procedural placeholder vehicle and blockout road.
- The Tehran/Alborz environment is not yet a detailed production map.
- Vehicle GLBs have not yet been visually inspected and calibrated for scale, orientation, materials or performance in Godot.
- Tuning currently updates saved garage specification values; it is not yet connected to the driving physics.
- Cockpit camera, gyro steering, full audio mix, traffic, rival AI, missions, save progression and Android export are not complete.
- No successful physical Android device test or CI pass is claimed yet.

## Source assets

The root folder contains original GLB vehicle files and texture/import sidecars. Preserve source assets. Do not delete generated-looking PNGs or large JavaScript-named files until their role has been confirmed.

See:
- `docs/GAME_DESIGN.md`
- `docs/ASSET_INVENTORY.md`
- `docs/DEVELOPMENT_CHECKLIST.md`
- `docs/AI_TOOLING_FREELLMAPI.md`
- `docs/AI_AGENT_RULES.md`

## Validation

The GitHub Actions workflow runs a headless Godot import and a short headless launch. A workflow file is not proof of a successful run: check the Actions tab for the latest result.

Official Godot command-line reference:
https://docs.godotengine.org/en/4.3/tutorials/editor/command_line_tutorial.html
