# Skill: Godot Error Triage

1. Capture full error text, file and line; note Godot version and renderer.
2. Open the exact source around the error and inspect related signal/API definitions.
3. Reproduce with editor import: `godot --headless --editor --path . --quit`.
4. Run smoke test: `godot --headless --path . --script res://tests/headless_smoke.gd`.
5. Fix root cause and add a regression check.
6. Re-run both commands; report exact output and any environment limitation.
