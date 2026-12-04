# ROAD OF PERSIA — Release 0.8: actual 3D asset integration

## New vehicle asset
- Added `assets/vehicles/r01_cheetah.obj.gz`, a compressed low-poly OBJ mesh asset for the R-01 Cheetah.
- The OBJ contains a sculpted tapered body shell, roof, side glazing, doors, mirrors, four tires, alloy rims and gold R hubs, LED elements, front grille with R emblem, front splitter, rear diffuser and rear wing.
- `scripts/player_car.gd` decompresses and parses the OBJ at runtime, builds material-separated ArrayMesh surfaces, and assigns the R-Series paint/material palette.
- The previous procedural model remains as a fallback if the imported asset cannot be read.
- The R emblem is placed at the front grille and wheel hubs; the cockpit/steering-wheel R detail still needs a separate interior model pass.

## Intro sequence
- Added a GODOT ENGINE wordmark fade before the R mark, YUZ.GAME STUDIO and ROAD OF PERSIA title sequence.
- This is a text-based engine wordmark, not the official Godot logo artwork.
- A rendered cheetah animation and recorded roar are still not included.

## Existing Season 01 driving world
- The race scene is `scenes/main.tscn`, loaded from the START RACE menu action.
- It builds a 3D Tehran–Alborz test highway, sky and lighting, road shader, mountain ridges, Tehran-style blocks, roadside trees/rocks, ambient traffic, player vehicle, touch HUD and procedural audio.
- The startup screen intentionally shows the menu first. Tap START RACE to enter the driving scene.

## Honest validation status
- Repository now contains a real external 3D vehicle mesh file; the assets/vehicles folder is no longer empty.
- The environment is still generated from 3D meshes in GDScript, not a separate authored environment mesh pack.
- No Godot editor/CLI runtime test or Android APK build has been run in this environment. The compressed OBJ loader must be verified on the target phone before calling this a tested release.
- The vehicle is a low-poly custom game mesh prototype, not a final photorealistic PBR production model.
