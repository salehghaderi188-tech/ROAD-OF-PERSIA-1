# AI Agent Rules — ROAD OF PERSIA

These rules apply when using an external coding agent with this repository.

## Project context

- Engine: Godot 4.3 project format (verify the installed editor version before changing compatibility settings).
- Language: GDScript.
- Target: Android landscape, with desktop editor testing.
- Renderer: GL Compatibility.
- Main scene: `res://scenes/main.tscn`.

## Required workflow

1. Inspect the existing files before editing.
2. Explain the suspected cause of an error and identify the exact files involved.
3. Make the smallest coherent change; do not regenerate the project.
4. Preserve imported source assets and GLB models.
5. Do not change the default branch or delete historical branches.
6. Never commit secrets, API keys, personal data, or local database files.
7. Run the Godot headless validation workflow and report actual results.
8. Summarize changed files, remaining risks, and manual phone tests still required.

## Asset rules

- Do not delete, rename, or move GLB, texture, audio, or source art files without explicit approval.
- Keep source assets separate from generated Godot import/cache data.
- Do not claim a model is realistic or production-ready without inspecting it in Godot.
- Check scale, orientation, materials, texture references, and collision separately.

## Game quality rules

- Do not replace requested 3D vehicles or environments with primitive placeholders and call them complete.
- Garage listing and 3D vehicle preview are separate requirements.
- Vehicle name/class/specification UI must not display an unwanted generic brand badge.
- Tuning controls must change actual vehicle configuration, not just decorative labels.
- Mobile controls must be tested in landscape on a physical device.
- AI tools are development-only and must not be required to launch or play the game.

## Required final report

For each task, report:
- Files changed.
- What was actually implemented.
- Validation command and pass/fail result.
- Known limitations.
- Manual tests needed on Android.
