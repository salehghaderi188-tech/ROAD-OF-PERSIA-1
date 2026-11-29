# ROAD OF PERSIA 0.9 — Runtime repair

## Defect found in 0.8
The vehicle script contained duplicated definitions of `_build_procedural_cheetah_vehicle` and `_load_compressed_obj`. One duplicated fallback attempted to call itself recursively when the OBJ file could not be loaded. This made the vehicle source invalid/unreliable and could prevent the driving scene from loading correctly.

## Fix
- Replaced the vehicle script with a single definition for every function.
- Kept one root node for the vehicle visual hierarchy.
- Added deterministic fallback geometry with no recursive call.
- Triangulated OBJ polygon faces using a triangle fan before committing mesh surfaces.
- Kept material groups for paint, carbon, glass, alloy, R-gold, LED and rubber.
- Preserved the nitro flames, nitro light, touch/keyboard driving and configurable gyro steering.

## Asset presence
The compressed OBJ is present at `assets/vehicles/r01_cheetah.obj.gz`. It is a low-poly prototype mesh, not a final photorealistic production vehicle.

## Scene flow
- Startup: `scenes/menu.tscn`
- Race: `scenes/main.tscn`
- Race script: `scripts/main.gd`
- Vehicle script: `scripts/player_car.gd`

## Verification boundary
Source files and asset path were inspected through GitHub. Godot is not installed in the execution environment, so no Godot parser/runtime, Android export or device test was possible. This release must be imported and tested on the target phone before being called verified.
