# ROAD OF PERSIA — Godot 4

**جاده‌های پارس — نبض آسفالت**  
Different Roads. One Destination.

## Current upgrade branch: 0.10 vehicle/garage/mobile pass

This branch replaces the original cube-car blockout flow with a connected vehicle catalog and imported GLB models.

### Implemented in this upgrade
- Central vehicle catalog in `scripts/car_catalog.gd`, using the GLB files already stored in the repository root.
- Vehicle selection page with class and performance specifications.
- Separate 3D garage preview using a SubViewport, with model rotation, paint-color choices, and tuning sliders.
- Race scene loads the selected GLB vehicle instead of always creating the red cube placeholder.
- Driving inputs include throttle, brake/reverse, steering, nitro, and handbrake/drift.
- Touch buttons are created only on Android/iOS. No on-screen touch buttons are added to the web/desktop build.
- Larger touch targets and HUD text, plus a procedural road, lane markings, guardrails, distant terrain forms, sky, lighting, and day/night-ready environment setup.

### Vehicle assets
The catalog currently references the GLB assets in the repository root:
Yuz Sport, Yuz Tuning, Shahin, Golden Eagle, Turtle, Bee, Fly, Mosquito, Vulture, Boar, and Mountain.

If a model does not load, check the exact filename and allow Godot to finish importing the GLB assets before running the project.

## Open in Godot
1. Download the repository branch `upgrade-0-10-real-garage-mobile`.
2. Open the folder containing `project.godot` in Godot 4.
3. Wait for the GLB import process to finish.
4. Run `scenes/main.tscn`.

## Controls
- Android/iOS: on-screen left/right, gas, brake/reverse, nitro, and drift buttons.
- Keyboard/web: W or Up = gas; S or Down = brake/reverse; A/D or arrows = steering; Space = nitro; Shift = drift/handbrake.

## Important validation note
This is a functional upgrade pass, not a claim of a finished photorealistic open world or a tested Android release. The road and distant landscape are currently procedural geometry. Imported GLB quality, scale, orientation, and material appearance still need to be checked on the target phone after Godot import. The garage tuning controls currently adjust session parameters; persistent upgrades, full part swapping, and detailed physics simulation remain future work.
