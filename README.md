# ROAD OF PERSIA-1 — The Birth of a Driver

**A mobile-first 3D racing game concept set in Iran.** Season 1 begins in Tehran and Alborz and introduces the connected six-season world of Road of Persia.

## Technology
- Godot 4.3+
- GDScript
- Landscape mobile layout with expandable viewport
- GL Compatibility renderer for broad device support

## Open the project
1. Download the ZIP for the `release/0.7-3d-garage-map-world` branch.
2. Extract it on your device.
3. In Godot, import the folder containing `project.godot`.
4. Run the project. The R brand intro leads to the main menu; choose **Start Race** to enter the driving scene.

## Version 0.7 work in progress
- Fixed mobile HUD anchoring: steering buttons on the lower-left; brake, gas and nitro on the lower-right.
- Added three selectable camera positions: chase, close chase and hood.
- Added a landscape-friendly expandable viewport and clearer speed/nitro HUD.
- Added a brand intro card: R mark → YUZ.GAME STUDIO → ROAD OF PERSIA → Persian tagline.
- Increased in-game touch-button dimensions and label sizes for easier phone operation.
- Increased menu button dimensions and heading typography.
- Rebuilt the main menu as a centered, larger console-style layout.
- Added explicit race-scene loading checks and on-screen diagnostics instead of silently failing.
- Removed reliance on Godot's global PlayerCar class cache by instantiating the preloaded script directly.
- Reorganized controls: steering on the left; brake, gas and nitro on the right.
- Added visible nitro exhaust flames and camera FOV response while boosting.
- Added a live 3D SubViewport showroom preview with key lighting and a rotating selected vehicle.
- Garage selection is saved locally and changes the selected car's paint/performance in the driving scene.
- Added a Season 01 route map with Tehran, Karaj and Damavand entry points plus later-season locked destinations.
- Added a Driver's Guide and Exit confirmation; Settings links to the guide and main map.
- Added procedural asphalt grain shader, roadside terrain, boulders, reflectors, pine trees and moving ambient traffic.
- Added a custom lofted mesh for the R-01 coupe body.
- Added procedural engine-rev audio and an original low-volume synthesized driving score.

## Current production status — important
This is an early playable foundation, **not a finished realistic racing game**. The current car and world are still procedural 3D assets, not photorealistic scanned or studio-authored PBR assets. The R-01 now uses a lofted body mesh and detailed components; the route adds shader asphalt, terrain, roadside props and moving ambient traffic, but remains a short test route. The R-01 does not yet have a production-grade sculpted 3D body, authentic cheetah animation, licensed/recorded cheetah roar, finished engine recordings, traffic AI, full open-world map, or Android device validation. The intro animates the R mark and presents the studio/game title; it is not yet the final cinematic cheetah sequence.

The immediate next production milestones are: (1) validate the build and touch controls on the target Android phone, (2) replace procedural car/environment assets with optimized production PBR assets, (3) build the animated cheetah cinematic and recorded engine/animal sound design, and (4) turn the three Season 01 map entries into distinct routes.

## Controls
- Touch: hold ◀ / ▶ to steer; hold GAS to accelerate; BRAKE to slow/reverse; NITRO to boost.
- CAMERA cycles chase, close and hood views.
- Keyboard: W/Up = accelerate, S/Down = brake, A/Left and D/Right = steering, Space = nitro.

## Downloads
[Open the mobile-controls branch](https://github.com/salehghaderi188-tech/ROAD-OF-PERSIA-1/tree/release/0.7-3d-garage-map-world)
[Download the branch ZIP](https://github.com/salehghaderi188-tech/ROAD-OF-PERSIA-1/archive/refs/heads/release/0.7-3d-garage-map-world.zip)


## Release 0.5 — 3D vehicle and world pass
- Procedural multi-part R-01 Cheetah coupe body with canopy, aero, lights and alloy wheels.
- Tehran-style roadside blocks, lit windows, street signs and layered Alborz ridges.
- This remains a procedural 3D prototype; professional imported assets and device testing are still pending.


## Release 0.6 validation note
The main driving scene is present at `scenes/main.tscn` and is loaded explicitly by the menu. Runtime verification on an Android device is still required. The car and environment remain procedural 3D prototype assets rather than final studio-grade imported models.


## Release 0.7 — 3D garage and world systems
- Live 3D garage preview, persistent vehicle selection and class-tuned performance presets.
- Interactive Season 01 route map, game guide and exit confirmation.
- Expanded 3D road dressing, procedural asphalt surface, moving ambient traffic, mountain terrain, rocks, reflectors and pines.
- Lofted custom R-01 body mesh plus procedural engine and synth score.
- Runtime validation on Godot/Android is still pending; the art is procedural and not yet photorealistic final production content.


## Release 0.8 — actual 3D vehicle asset integration
- Added compressed external R-01 Cheetah OBJ mesh under `assets/vehicles/` with sculpted body, windows, doors, mirrors, tires, alloy rims, grille R badge, aero parts and material groups.
- Runtime OBJ decompression/parser creates separate Godot mesh surfaces and materials; procedural car remains a fallback.
- Intro sequence now shows a GODOT ENGINE wordmark before R / YUZ.GAME STUDIO / ROAD OF PERSIA.
- Tap START RACE on the main menu to load `scenes/main.tscn`; the menu is the intended first screen.
- The Tehran–Alborz environment remains generated from GDScript 3D meshes. Android runtime and APK export are still untested; model is low-poly prototype rather than final photorealistic PBR.
