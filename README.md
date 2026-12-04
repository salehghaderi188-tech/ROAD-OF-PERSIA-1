# ROAD OF PERSIA-1 — The Birth of a Driver

**A mobile-first 3D racing game concept set in Iran.** Season 1 begins in Tehran and Alborz and introduces the connected six-season world of Road of Persia.

## Technology
- Godot 4.3+
- GDScript
- Landscape mobile layout with expandable viewport
- GL Compatibility renderer for broad device support

## Open the project
1. Download the ZIP for the `release/0.6-race-scene-controls-menu` branch.
2. Extract it on your device.
3. In Godot, import the folder containing `project.godot`.
4. Run the project. The R brand intro leads to the main menu; choose **Start Race** to enter the driving scene.

## Version 0.6 work in progress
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
- Kept the showroom, story chapter, settings and original synthesized radio demo.

## Current production status — important
This is an early playable foundation, **not a finished realistic racing game**. The current car is still procedural blockout geometry; the Tehran–Alborz road is a small test route built from primitive geometry. The R-01 does not yet have a production-grade sculpted 3D body, authentic cheetah animation, licensed/recorded cheetah roar, finished engine recordings, traffic AI, full open-world map, or Android device validation. The intro animates the R mark and presents the studio/game title; it is not yet the final cinematic cheetah sequence.

The immediate next production milestones are: (1) validate the touch controls on the target Android phone, (2) replace the blockout vehicle with a proper optimized 3D car asset, (3) build the cheetah/R-Series cinematic intro and recorded sound design, and (4) expand the Tehran–Alborz environment.

## Controls
- Touch: hold ◀ / ▶ to steer; hold GAS to accelerate; BRAKE to slow/reverse; NITRO to boost.
- CAMERA cycles chase, close and hood views.
- Keyboard: W/Up = accelerate, S/Down = brake, A/Left and D/Right = steering, Space = nitro.

## Downloads
[Open the mobile-controls branch](https://github.com/salehghaderi188-tech/ROAD-OF-PERSIA-1/tree/release/0.6-race-scene-controls-menu)
[Download the branch ZIP](https://github.com/salehghaderi188-tech/ROAD-OF-PERSIA-1/archive/refs/heads/release/0.6-race-scene-controls-menu.zip)


## Release 0.5 — 3D vehicle and world pass
- Procedural multi-part R-01 Cheetah coupe body with canopy, aero, lights and alloy wheels.
- Tehran-style roadside blocks, lit windows, street signs and layered Alborz ridges.
- This remains a procedural 3D prototype; professional imported assets and device testing are still pending.


## Release 0.6 validation note
The main driving scene is present at `scenes/main.tscn` and is loaded explicitly by the menu. Runtime verification on an Android device is still required. The car and environment remain procedural 3D prototype assets rather than final studio-grade imported models.
