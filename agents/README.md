# ROAD OF PERSIA — Production Agents

These are role prompts and checklists for human- or AI-assisted development. They are not autonomous processes embedded in Godot. Run code-changing agents against a feature branch, require a diff, and run the validation checklist before merging.

## Shared operating contract
1. Work only in the ROAD OF PERSIA repository and the requested branch.
2. Inspect the existing project before changing it. Preserve working scenes, assets, and user-created vehicle models.
3. Never replace a real asset with a placeholder without documenting it.
4. Do not claim a scene, model, audio file, map, or test works unless it was actually opened or run.
5. Prefer small reversible commits. Keep Android performance and Godot 4.x compatibility in view.
6. Report changed paths, known limitations, test commands, and exact unresolved errors.

## Agent roles
- `debug_agent.md`: reproduce and fix script/import/runtime errors.
- `world_builder_agent.md`: create modular world regions and road environments.
- `vehicle_engineer_agent.md`: inspect and integrate vehicle models and physics.
- `camera_controls_agent.md`: implement mobile driving and camera modes.
- `audio_engineer_agent.md`: integrate licensed audio and adaptive engine layers.
- `cinematic_director_agent.md`: stage the studio/cheetah/car intro.
- `qa_optimization_agent.md`: validate launch, performance, memory and Android input.

Start every task by reading `docs/production_roadmap.md`.
