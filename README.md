# ROAD OF PERSIA — Test Build 0.12

> **نسخه قابل بررسی و تست است؛ این build انتشار نهایی یا نسخه فروش عمومی نیست.**

This is a Godot 4.9 dev1 test build with a rebuilt racing foundation. It preserves the 11 vehicle GLB models, PNG texture exports, and JS-embedded glTF source models.

## Run
Download this branch ZIP, extract it, and import the folder containing `project.godot` in Godot 4.9 dev1 or newer. This build is intended for desktop and mobile feature testing, not store release.

## Included
- Bilingual Persian/English menu
- Time trial, Alborz sprint, drift battle and free traffic run
- Procedural 3D Alborz/Tehran-style test-road blockout
- Checkpoints, countdown, route timing, finish panel and rewards
- Keyboard and touch driving controls
- Simple AI rival/traffic movement
- 3D garage preview with 11 GLB entries and saved progression
- Tehran/Alborz map source and OSM extraction helper
- CI smoke validation on Godot 4.9 dev1

## Testing checklist
- Confirm menu navigation in Persian and English.
- Start every race mode and finish at least one route.
- Test keyboard controls and touch buttons.
- Verify AI vehicles do not block the start or obstruct the player.
- Verify vehicle selection, tuning preview and unlock rewards.
- Test portrait and landscape layouts on the target Android device.
- Report crashes, parse errors, missing assets and performance drops as issues.

## Accuracy and status
The current environment is a visual prototype blockout, not a geographically accurate Tehran/Alborz map. The road signs are illustrative, not a complete verified Iranian road-sign set. Vehicle dynamics are basic kinematic prototype movement, not production suspension/tire physics. Garage tuning is not yet connected to driving physics. Cockpit camera, gyro, AI traffic, story missions, audio and Android APK export are not implemented. Test rendering and performance on the target Android device before treating this as a playable release.
