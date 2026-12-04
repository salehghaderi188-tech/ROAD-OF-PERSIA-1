# ROAD OF PERSIA — YUZ.GAME STUDIO

A mobile-first 3D racing game project set in Iran. Season 1 begins on a Tehran–Alborz test route.

## Engine and target
- Godot 4.3+
- GDScript, 3D scene workflow
- GL Compatibility renderer
- Landscape mobile layout

## Import
1. Download the ZIP for branch `release/0.9-runtime-repair-car-controls`.
2. Extract it into a new folder.
3. In Godot, import the folder containing `project.godot`.
4. Run the project. After the studio intro, choose **START RACE** to load `scenes/main.tscn`.

## 0.9 runtime repair
- Replaced the malformed `scripts/player_car.gd` that contained duplicate function definitions and a recursive fallback.
- OBJ face parsing now triangulates polygon faces before creating Godot mesh surfaces.
- The vehicle loader has one deterministic path: create visual root, try the compressed R-01 OBJ, then build a non-recursive fallback if the asset is unavailable.
- Confirmed the compressed vehicle asset exists at `assets/vehicles/r01_cheetah.obj.gz`.
- Kept the existing 3D Tehran–Alborz driving scene, mobile HUD, traffic props, camera modes, procedural engine audio and synthesized score.
- Bumped project version to 0.9.0.

## Controls
- Hold ◀ / ▶ on the lower-left to steer.
- Hold BRAKE, GAS and NITRO on the lower-right.
- CAMERA cycles chase, close chase and hood views.
- Keyboard: W/Up accelerate, S/Down brake, A/Left and D/Right steer, Space nitro.

## Honest production status
This is still an early 3D playable foundation, not a finished photorealistic racing game. The R-01 mesh is a low-poly custom prototype; the Tehran–Alborz route is assembled from procedural 3D geometry. The current traffic vehicles are simple traffic proxies. The intro is a typographic studio/game reveal, not the requested animated Persian-cheetah cinematic. Recorded animal roar, recorded engine sound, production PBR environment assets, detailed vehicle interiors, full traffic AI, unique regional routes and Android device validation remain outstanding.

## Validation
The repository structure and source files were inspected and the duplicate/recursive vehicle-script defect was corrected. A Godot executable is not available in this work environment, so no editor parse, runtime launch, APK export or physical-phone test has been performed. Please treat 0.9 as a source repair candidate until it is imported and run on the phone.

## Previous releases
Earlier branches are retained for comparison. Do not delete your existing project folder until 0.9 has been imported and tested.
