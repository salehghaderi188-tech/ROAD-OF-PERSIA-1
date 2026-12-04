# ROAD OF PERSIA — v0.10 vehicle and world repair

Godot 4.7.2 | Android landscape | GL Compatibility

This branch continues the existing v0.10 project. It preserves the previous release branches and changes the actual showroom, garage, vehicle loading, mobile HUD and procedural test environment.

## Open the correct project root
Import the repository folder that contains this `project.godot` file. Do not open a nested asset folder or an older local copy of `road_of_persia_010`.

## Toolkit locations
- `addons/rop_devtools/`: Godot editor plugin.
- `agents/`: seven role prompts and development contracts.
- `skills/`: repeatable development checklists.
- `tools/`: project and vehicle audit scripts.
- `assets/vehicles/vehicle_manifest.json`: exact GLB source paths, game-balance specs and target dimensions.
- `scripts/game_menu.gd`: separate showroom, specification page, 3D garage and tuning.
- `scripts/main.gd`: world scene, HUD and mobile-only touch controls.

There is no `project_settings/` directory. Godot project settings are stored in `project.godot` and edited through Project → Project Settings.

## Vehicle flow
1. **Showroom:** filter vehicles by class and open a separate specification page.
2. **Specification page:** shows class, top speed, 0–100 time, horsepower, torque, weight, drivetrain and handling.
3. **3D Garage:** independent lit SubViewport with a rotating imported GLB, paint color selection and performance tuning for engine, handling, brakes and nitro.
4. **Select for driving:** loads the same GLB model into the player car and applies the selected vehicle's game stats and tuning.

The numerical performance specifications are fictional game-balance estimates, not measured real-world vehicle specifications.

## Vehicle normalization
The source GLBs have valid GLB 2.0 headers and embedded PNG textures. Their mesh bounds are unit-normalized and nearly cubic, so uniform scaling made the vehicle proportions unrealistic. The loader now fits width, height and length independently to per-class target dimensions. This is a visual fitting correction; it cannot add missing geometry or separate wheels from a single combined mesh.

## Mobile controls
Touch buttons are created only when Godot reports the mobile feature:
- Left/right steering on the left.
- Gas and brake/reverse on the right.
- Nitro and drift/handbrake on the right.
- Larger button and HUD text.

Desktop keyboard controls remain available without touch overlays.

## World
The current Tehran–Alborz road is an improved procedural test environment with asphalt, curbs, sidewalks, facade windows, streetlights, roadside trees and distant mountain silhouettes. It is not yet a photorealistic, geographically accurate Tehran map. Photorealistic results require higher-detail vehicle meshes, separated wheel geometry, and licensed high-quality environment models and PBR textures.

## Validation
GitHub Actions uses Godot 4.7.2 to match the target editor. The headless smoke test loads the main scene and all 11 manifest GLBs, then checks that each has mesh geometry and can be fitted to its target dimensions. CI success does not replace visual testing on the Android phone.
