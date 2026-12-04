# ROAD OF PERSIA — v0.10 repair and audit build

Godot 4.x | Target editor: Godot 4.7.2 | Android landscape | GL Compatibility

This branch continues the existing v0.10 project. It does not replace or delete the earlier v0.9 or v0.10 release branches.

## Open the correct project root
Import the repository folder that contains this `project.godot` file. Do not open a nested asset folder or a second copy of `road_of_persia_010`.

## Toolkit locations
- `addons/rop_devtools/`: Godot editor plugin (enabled in `project.godot`).
- `agents/`: seven role prompts and development contracts.
- `skills/`: repeatable checklists for Godot, vehicles, world chunks and mobile release.
- `tools/`: audit scripts and project helper tools.
- `docs/PROJECT_STRUCTURE_FA.md`: Persian explanation of the project tree.
- `assets/vehicles/vehicle_manifest.json`: exact model source paths.

There is no `project_settings/` directory. Godot project settings are stored in `project.godot` and edited through Project → Project Settings.

## Run the editor audits
1. Open Project → Project Settings → Plugins and confirm **ROAD OF PERSIA DevTools** is enabled.
2. Use Project → Tools → **ROAD OF PERSIA: Audit Project**.
3. Use Project → Tools → **ROAD OF PERSIA: Audit Vehicle Assets**.
4. Read the Output panel for missing files and script errors.

The files in `agents/` and `skills/` are prompt/checklist resources for assisted development, not autonomous agents running inside Godot.

## v0.10 repair work in this branch
- Default player model now points to the exact YUZ Sport GLB filename in the repository.
- Manifest paths preserve leading spaces in the source filenames.
- Vehicle normalization uses horizontal footprint bounds and grounds the model instead of scaling by the tallest dimension.
- Camera distance, field of view and vehicle starting height have been adjusted for a larger, grounded on-screen car.
- Garage has a 3D SubViewport preview, model rotation, previous/next navigation and selection for driving.
- Vehicle asset audit checks manifest entries, source existence and GLB file headers.
- Headless smoke test checks the manifest paths and whether the default YUZ GLB actually loaded.

## Validation status
The GitHub Actions workflow runs editor import and the expanded headless smoke test. A passing CI result still does not certify visual quality on the Android phone. Each model needs visual review for orientation, wheels, materials and scale; the environment remains a procedural test world, not a finished photorealistic Tehran map.
