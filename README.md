# ROAD OF PERSIA-1 — The Birth of a Driver

**A 3D open-world mobile racing project set in Iran.** Season 1 begins in Tehran and Alborz.

## Technology
- Godot 4.3 project
- GDScript
- Landscape-first mobile layout
- GL Compatibility renderer

## Open the upgrade branch
1. Download this branch: `upgrade/0.10-garage-mobile-world`.
2. Open the folder containing `project.godot` in Godot 4.3.
3. Let Godot finish importing the GLB vehicle files.
4. Run `scenes/main.tscn`.
5. Press GARAGE to open the separate 3D vehicle selection scene.

## Current 0.10 upgrade work
- Replaced the previous always-visible touch controls with a mobile/touchscreen-only control layer. Desktop keyboard testing remains available.
- Mobile layout: accelerator, brake/reverse, nitro, left/right steering, and drift/handbrake.
- Larger touch buttons and HUD text.
- Player car now attempts to instantiate the existing Yuz Sport GLB instead of always showing the old blockout. A simple fallback is retained if the asset cannot load.
- Added a separate garage scene listing the 11 vehicle GLB assets found in the repository, grouped by vehicle class, with a 3D preview and vehicle specification panel.
- Garage engine/speed upgrade levels are saved locally and applied to player acceleration and top speed.
- Added a richer procedural Tehran/Alborz test-road backdrop, lighting, buildings, windows, trees and mountain silhouettes.

## Important quality and test status
This is an implementation pass on the existing repository, not a claim that the game is finished. The environment is still procedural test geometry, not a surveyed, photorealistic Tehran open world. Vehicle specification figures in the garage are design targets, not measured simulation results. The garage currently provides persistent performance tuning; full body-part customization, paint/decals, suspension tuning, wheel swaps and interior upgrades remain to be built. The project has not been run through the Godot editor or validated on a physical Android device in this change session, so please treat it as a test branch until it is opened and checked in Godot.

## Desktop test controls
- W / Up: accelerate
- S / Down: brake and reverse
- A / Left: steer left
- D / Right: steer right
- Space: nitro
- Shift: drift / handbrake

## Project structure
- `scenes/main.tscn` — driving scene
- `scenes/garage.tscn` — separate 3D garage
- `scripts/main.gd` — environment, HUD and controls
- `scripts/player_car.gd` — vehicle loading and driving
- `scripts/garage.gd` — vehicle list, 3D preview and saved tuning
- `docs/GAME_DESIGN.md` — six-season vision and Season 1 story
