# ROAD OF PERSIA — Test Build 0.14

> **نسخه قابل بررسی و تست است؛ این build انتشار نهایی یا نسخه فروش عمومی نیست.**

This is a Godot 4.9 dev1 test build with a rebuilt racing foundation. It preserves the 11 vehicle GLB models, PNG texture exports, and JS-embedded glTF source models.

## Run
Download this branch ZIP, extract it, run `python3 tools/extract_vehicle_models.py`, then import the folder containing `project.godot` in Godot 4.9 dev1 or newer. To add the optional mapped Tehran context, also run `python3 tools/build_tehran_osm.py` on a network that can access an Overpass API. This build is intended for desktop and mobile feature testing, not store release.

## Included
- Studio opening with R-YUZ.GAME identity and a stylized cheetah/leopard profile
- Story cinematic with forest, mountains, tent, campfire and twilight atmosphere
- Bilingual Persian/English menu
- Time trial, Alborz sprint, drift battle, traffic run, crew showdown, police pursuit, checkpoint score and story prologue
- Procedural 3D Alborz/Tehran-style test-road blockout
- Checkpoints, countdown, route timing, finish panel and rewards
- Keyboard and touch driving controls
- Touch-button, on-screen wheel and optional device-tilt steering, with calibration and touch fallback
- Chase, hood and prototype cockpit camera choices
- Low/standard/high performance presets, expandable aspect ratio and landscape orientation
- Named AI drivers with distinct color/personality profiles, crew teams and pursuit units
- Mine tunnel and canyon bridge shortcuts connecting back to the main route
- Automatic day/night cycle, selectable rain/fog/snow and roadside lighting
- Original synthesized prototype engine, ambience and radio audio
- Short cinematic intros with Nika, Ariana, Arash and the Ghost
- OpenStreetMap extract tool covering Tehran, Karaj, Alborz roads, buildings and water/landuse context
- Optional georeferenced OSM road/building/water meshes when the local extract exists
- 3D garage preview with 11 GLB entries and saved progression
- Tehran/Alborz map source and OSM extraction helper
- CI smoke validation on Godot 4.9 dev1

## Technology and supporting tools
- **Game engine:** Godot 4.9 dev1, GL Compatibility renderer
- **Map tooling:** Python + OpenStreetMap/Overpass + GeoJSON
- **Source models:** Existing GLB/PNG assets and generated vehicle import validation
- **Validation:** Python structural checks and Godot headless runtime smoke tests
- **CI/CD:** GitHub Actions on the repository
- **Git:** GitHub Releases and branches for test-build distribution planning

## Testing checklist
- Confirm menu navigation in Persian and English.
- Start every race mode and finish at least one route.
- Review the cinematic intro and try skipping it.
- Test clear/rain/fog/snow and observe the automatic day/night transition.
- Toggle radio and verify engine/ambient audio.
- Test keyboard controls and touch buttons.
- Verify AI vehicles do not block the start or obstruct the player.
- Verify vehicle selection, tuning preview and unlock rewards.
- Test portrait and landscape layouts on the target Android device.
- Report crashes, parse errors, missing assets and performance drops as issues.

## Accuracy and status
The playable route still has a procedural blockout. If `data/tehran_alborz.geojson` is present, the game adds georeferenced local OpenStreetMap roads, buildings and water context around west Tehran; the race route itself remains the blockout. Generate the extract with `python3 tools/build_tehran_osm.py`; the source and export carry OpenStreetMap contributor attribution and ODbL licensing. The road signs are illustrative, not a complete verified Iranian road-sign set. Vehicle dynamics and AI are prototypes, not production suspension/tire simulation or competitive racing logic. Weather visuals, engine tone, ambience, radio and character cinematics are generated prototypes, not final authored effects, music, animation or voice acting. Cockpit camera, gyro, full story missions and Android APK export are not implemented. Test rendering and performance on target Android devices before treating this as a playable release.
