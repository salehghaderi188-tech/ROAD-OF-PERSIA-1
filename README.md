# ROAD OF PERSIA — v0.10 functional garage and world repair

Godot 4.7.2 target | Android/iOS landscape controls | GL Compatibility

This is a repair branch for the existing v0.10 project, not a new game restart. Earlier release branches remain unchanged. This commit repairs the actual garage inventory path and model brand-mark removal; it does not claim a finished photorealistic world or physical-phone validation.

## What changed in this repair pass

### Vehicle collection and showroom
- The vehicle collection is a separate catalogue page showing only the vehicle name, class and game-performance specifications.
- The 3D showroom is a separate page with a rotating SubViewport model preview.
- The showroom includes body-paint presets and live tuning sliders for engine power, brakes, handling and top speed.
- The model list validates every manifest path before displaying it, uses a valid backup when the primary GLB is absent, and scans root-level GLB/GLTF/JS files for additional vehicles.
- Vehicle logo, emblem, badge and standalone R-mark nodes are removed from the imported model hierarchy and showroom preview.
- Vehicle statistics in the catalogue are game-balancing values, not certified real-world specifications.

### Driving controls
- Native Android/iOS builds show the touch HUD; desktop and web builds do not.
- Left/right steering, gas, brake/reverse, nitro and drift/handbrake have larger touch targets and labels.
- Keyboard actions remain available for desktop testing.

### Environment
- Replaced the blank blockout street with a more detailed procedural Tehran-style street: asphalt surface variation, lane markings, curbs, sidewalks, building facades, windows, shopfronts, trees, streetlights and distant Alborz silhouettes.
- The scene is still a procedural visual-development environment. It is not yet a photogrammetry/PBR-quality reproduction of Tehran.
- Final realism depends on the quality, orientation, materials and topology of each imported GLB model and on visual review on the target phone.

## Open the correct project
Open the repository root containing `project.godot`. Do not open a nested assets folder.

## Toolkit folders
- `addons/rop_devtools/`: Godot editor plugin.
- `agents/`: role prompts and development contracts.
- `skills/`: repeatable development checklists.
- `tools/`: project and asset audit helpers.
- `assets/vehicles/vehicle_manifest.json`: model paths and game specifications.
- `scripts/`: runtime code.
- `scenes/`: main scene.
- `tests/`: headless smoke test.

There is no `project_settings/` folder. Project settings are stored in `project.godot` and edited through Project → Project Settings.

## Validation
GitHub Actions is configured to use the Godot 4.7.2 CI image to avoid the previous 4.3 editor crash. A successful headless import/smoke test does not replace visual validation on Android. The showroom, paint material matching, model orientation and mobile frame rate must still be checked in the actual Godot Android run.


## Tehran–Alborz environment work branch

The branch `upgrade/v0.10-tehran-alborz-world` adds a connected seven-zone procedural Season 1 blockout: Central Tehran, North Tehran, East Tehran, West Tehran, the Tehran–Karaj corridor, Alborz foothills and an Alborz pass with switchback road segments. It adds road collision, lane markings, shoulders, reflective markers, guardrails, regional direction boards, an overpass, tunnel portal, viewpoint props, urban facades, streetlights, trees and mountain rock formations.

This is a playable environment-development blockout, not a finished photorealistic or survey-accurate recreation. Traffic AI, complete intersection networks, surveyed OSM alignment, final PBR art, and Android-device visual/performance validation remain release gates. The original repair branch is unchanged.
