# Tools

- Run the in-editor audit from **Project → Tools → ROAD OF PERSIA: Audit Project** after enabling the plugin in Project Settings → Plugins.
- Run import validation with `godot --headless --editor --path . --quit`.
- Run the headless scene smoke test with `godot --headless --path . --script res://tests/headless_smoke.gd`.

The audit checks GDScript parseability. It does not prove gameplay correctness, model quality, or Android performance.
