# ROAD OF PERSIA — YUZ.GAME STUDIO
## Build 0.6 · Godot 4.7 · Season 01: Tehran & Alborz

This branch starts the cinematic/mobile vertical slice for the original Iranian street-racing game.

### Build 0.6 features
- 10-second cinematic opening: side-profile reveal of the YUZ R-01 cheetah-inspired coupe, followed by three-quarter camera movement. Tap to skip.
- Main menu: Start Race, Story Mode, Garage, Radio / Music, Settings and Exit.
- Procedural YUZ R-01 vehicle blockout with rounded body volumes, canopy, wheel arches, alloy-style rims, cheetah-inspired flank marks and R badge.
- Procedural cinematic synth bed and speed-responsive engine tone (generated at runtime; no copyrighted soundtrack).
- Tehran–Alborz test road, lane markings, skyline blocks, mountain silhouettes, dynamic sun and atmospheric fog.
- Mobile touch controls, speed/nitro HUD, camera cycling and pause-to-menu.
- Godot 4.7 project configuration with Compatibility renderer as the broad-compatibility baseline.

### Open the project
1. Download this branch as ZIP using GitHub's **Code → Download ZIP**.
2. Extract the folder.
3. Open Godot 4.7 → Import → choose `project.godot`.
4. Wait for import, open the project and press Play.

### Mobile controls
- Left side: steering left / right.
- Right side: Brake, Gas and Nitro.
- CAM: cycle camera views.
- Tap during intro to skip.

### Honest build status
Build 0.6 is an early playable vertical-slice foundation, **not a finished photorealistic AAA game and not an APK release**. The vehicle is a procedural blockout, the test route is not the full Tehran map, and vehicle handling is still arcade-style. Realistic tire/suspension simulation, production vehicle art, detailed environment assets, damage, AI rivals, full story missions, recorded engine/ambience audio, optimization and device testing remain production tasks.

### Engineering references
See [docs/BUILD_06_TECHNICAL_REVIEW_FA.md](docs/BUILD_06_TECHNICAL_REVIEW_FA.md) for the research basis, renderer decision, vehicle-physics caveats and staged production gates.
