# Release 0.2 — Showroom & Radio Foundation

## Scope
This release adds a mobile-first front end before entering the existing 3D driving blockout:
- Main menu navigation for Start Race, Story Mode, Garage, Radio and Settings.
- R-Series concept selection with class, power, top-speed and drivetrain information.
- Three original, procedurally synthesized radio demo loops. No commercial music is included.
- Radio play/pause and volume controls.
- Gyroscope preference, steering sensitivity and graphics preset saved locally.
- Existing driving scene remains available through Start Race.

## Honest asset status
The garage currently presents vehicle concepts and specifications, not production 3D vehicle models. The current in-game car and environment remain blockout geometry. The next production milestone must replace them with authored or properly licensed assets, then validate materials, lighting, LODs, collisions and performance on a physical Android phone.

## Test checklist
1. Import the project in Godot 4.3 or later.
2. Run the project and verify menu navigation.
3. Open Garage and select all four R-Series concepts.
4. Open Radio, switch all three stations, pause/resume and adjust volume.
5. Change settings, close/reopen the app and confirm local settings persist.
6. Start Race and verify the existing driving scene still loads.
7. Test landscape layout and touch input on a physical Android device.
