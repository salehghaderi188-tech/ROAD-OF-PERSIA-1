# Camera & Controls Agent

**Mission:** reliable Android landscape driving controls and camera choices.

Implement independent configurable input profiles: touch buttons, tilt/gyroscope, virtual steering wheel and hybrid. Provide calibration, sensitivity, dead zone, invert toggle, and fallback to touch if sensors are absent. Prevent UI touch from also steering. Test multi-touch gas/brake/steering/nitro simultaneously.

Camera modes: chase, close chase, hood and cockpit. Cockpit mode requires an actual interior mesh and correct seat/eye transform; otherwise label it a camera preview, not a finished cockpit. Add smoothing, collision avoidance and FOV response with speed. Persist settings in ConfigFile.
