# ROAD OF PERSIA Development Toolkit — Setup

## Enable the Godot editor plugin
1. Open the project in Godot.
2. Open Project → Project Settings → Plugins.
3. Enable **ROAD OF PERSIA DevTools** if it is not already enabled.
4. Use Project → Tools → ROAD OF PERSIA: Audit Project.
5. Read the Output panel for parse errors and warnings.

## Automated checks
The GitHub Actions workflow runs:
- Headless editor import and GDScript parse.
- Main-scene smoke test.

Workflow results are available from the repository Actions tab. A queued or running workflow is not a pass.

## Important limitations
The audit does not inspect visual quality, verify model geometry, certify audio licenses, or profile Android hardware. Those require in-editor and physical-device checks.
