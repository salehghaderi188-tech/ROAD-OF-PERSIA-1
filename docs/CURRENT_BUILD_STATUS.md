# Rebuild Status — 2026-12-04

## Branch
`rebuild/godot-clean-foundation`

## Changes recorded
- Added FreeLLMAPI setup guidance; no API keys or provider credentials are stored.
- Added AI-agent safety and project-editing rules.
- Added GitHub Actions workflow for headless Godot import and launch.
- Added a dedicated 3D garage scene and script.
- Added garage class filtering, catalog selection, specification display, automatic GLB preview fitting, and saved prototype tuning levels.
- Added main menu scene and navigation to driving and garage.
- Set the project startup scene to the main menu.
- Added persistent master-volume setting.
- Connected the selected garage GLB model to the driving player when its resource loads.
- Connected saved engine and handling upgrade levels to the driving controller's acceleration and steering parameters.
- Added chase, hood and cockpit camera choices with an in-game camera-cycle button.
- Added a first Alborz road blockout dressing pass: safety barriers, roadside light poles and rocky silhouettes.
- Replaced the single test road with three selectable procedural 3D test environments: Alborz mountain pass, Tehran ring road and Dasht-e Kavir desert highway.
- Added environment-specific road dressing, skyline/buildings, mountain silhouettes, pine trees, desert dunes/shrubs, road signs and lighting.
- Documented the source asset inventory and current quality gates.

## CI and device validation
- The earlier CI run #26 passed import and default startup, but it did not prove the Garage scene or all scripts were error-free.
- Garage script newline corruption has been repaired in the current branch.
- The workflow now avoids the failing setup-godot cache service and explicitly tests menu, driving and garage scenes.
- A fresh CI run is required to confirm these fixes.

## Not yet verified
- No Godot executable was run in this editing environment.
- GitHub Actions run #26 completed successfully for the three-environment commit: Godot 4.3 resource import and headless main-scene launch both passed. This validates project import/startup in CI, not visual rendering, vehicle handling or Android device performance.
- No physical Android device test has been performed.
- GLB model appearance, scale, orientation, imported materials and performance remain unverified.
- Engine and handling tuning levels now affect the prototype driving controller; suspension tuning is saved but is not yet connected to a suspension simulation.
- The three selectable environments are procedural blockouts made from built-in Godot meshes; they are playable test spaces, not finished photorealistic scanned environments.
- Roadside assets and lighting have not yet been profiled on the target Android phone.

## Next implementation sequence
1. Obtain a clean Godot headless import and startup result.
2. Inspect each GLB model and fix import/scale/material issues.
3. Validate imported vehicle model orientation, fit, collision and visual quality on device; finish suspension and per-car physics tuning.
4. Replace procedural environment blockouts with optimized authored terrain, road meshes, material textures and detailed Tehran/Alborz landmarks.
5. Add gyro steering, robust touch controls and audio buses; profile roadside light count and mobile rendering cost.
6. Add race events, traffic/rival AI, progression and Android export.
