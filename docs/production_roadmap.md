# ROAD OF PERSIA — Production Roadmap

## Guiding target
A mobile-first, third-person Iranian open-world racing game with original creature-inspired vehicles, Tehran–Alborz as Season 1, and later regional expansions. A professional visual target is a direction, not a claim that the current test build is photorealistic.

## Work order
### Phase A — Development foundation
- [x] Define specialized agent roles and repeatable skills.
- [x] Add in-editor GDScript audit tool and headless smoke-test script.
- [ ] Validate tools on the user's exact Godot 4.8 Android editor/runtime.
- [ ] Repair current v0.10 parser/runtime errors.

### Phase B — Vehicle pipeline
- Inspect every repository model and identify actual JS/GLB formats.
- Build a manifest, import pipeline, scale/orientation normalization and garage previews.
- Add per-vehicle physics tuning and validated wheel/collision setup.

### Phase C — World production
- Build a detailed Tehran–Alborz road network using modular chunks.
- Add districts, interchanges, landmarks, tunnels, bridges, foothills and mountain roads.
- Add traffic, rivals, checkpoints and hidden routes.
- Use streaming/LOD and test mobile memory budgets.

### Phase D — Driving, UI and audio
- Complete touch, gyro calibration, virtual wheel and hybrid controls.
- Implement chase/close/hood/cockpit cameras; cockpit needs a real interior asset.
- Add engine recordings/layers, tire/road/wind/environment sounds and radio playlists with cleared rights.
- Finish settings, garage class filters, vehicle stats and story/map navigation.

### Phase E — Cinematic and release
- Produce original cheetah and YUZ car intro with studio mark.
- Add skippable intro and main menu transition.
- Profile target Android hardware and produce signed export only after a real export test.

## Release gates
- Gate 1: editor import succeeds with zero parser errors.
- Gate 2: main scene starts and remains responsive.
- Gate 3: vehicle drives, steers, brakes and collides correctly.
- Gate 4: all menu settings persist and function.
- Gate 5: target-phone performance and export verified.

## Honest status
The current repository branch is a test foundation. This toolkit adds workflows and audit helpers; it does not create missing high-quality 3D models, licensed audio, a full geographic map, or autonomous AI agents by itself.

## v0.10 world and event expansion update

### Connected in the current development branch
- [x] Add B1/Bilghan-inspired elevated bridge with a central stunt gap, launch and landing triggers, pylon piers, stay cables, approach ramps, lane markings and river gorge.
- [x] Add old Karaj loop, old Chalous backroad, service tunnel, west Tehran underpass, Karaj flyover and abandoned quarry route segments.
- [x] Connect race-event selection to the main menu: Sprint, Checkpoint, Time Attack, Drift, Stunt Jump, Pursuit, Duo-with-AI, Group-with-AI and Secret Road.
- [x] Add checkpoint progression, drift score, timer, local event completion tracking and lightweight AI rivals/teammate.
- [x] Add skippable in-engine camera title sequences for event starts.
- [x] Extend headless smoke test for bridge triggers, route nodes, event catalogue and mission catalogue.

### Still not a finished release
- [ ] Validate B1 approach/landing collision and every road junction while driving on Android.
- [ ] Replace blockout props and primitive rival cars with final optimized 3D assets and PBR materials.
- [ ] Add full traffic/police AI, advanced rival tactics, damage, rewards and campaign branching.
- [ ] Add real human multiplayer (local split-screen or online networking).
- [ ] Produce full character models, facial/body animation, voice acting and rendered cinematic videos.
- [ ] Verify mobile frame rate, memory, draw calls, heat and export on the target phone.
