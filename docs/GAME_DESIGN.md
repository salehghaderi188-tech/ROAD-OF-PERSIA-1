# ROAD OF PERSIA — Master Game Design

## Franchise structure
A six-season connected open-world racing saga. Each season expands the same long-term Iranian world map:
1. ROAD OF PERSIA-1 — Tehran & Alborz
2. ROAD OF PERSIA-2 — The North: forests, mountains and Caspian coast
3. ROAD OF PERSIA-3 — The South: Persian Gulf, ports and coastal roads
4. ROAD OF PERSIA-4 — The East: deserts and forgotten roads
5. ROAD OF PERSIA-5 — The West: Zagros and mountain passes
6. ROAD OF PERSIA-6 — The connected open world of Iran, including discoverable hidden routes

## Narrative premise: The Pulse of the Roads
A mysterious underground network known as The Shadow controls a hidden web of racing routes. The player returns to Tehran and enters street racing to prove their skill. A masked driver called The Ghost leaves clues that lead toward the Alborz mountains and the larger mystery. Each season reveals another region and another part of the network.

## Season 1: The Birth of a Driver
**Playable region:** Tehran, west and north Tehran, Karaj connection, Shemiranat, Damavand and selected Alborz mountain roads.

**Main cast**
- The Driver: player-created protagonist.
- Ariana: mechanic and vehicle engineer; garage guide.
- Arash: first major rival in Tehran.
- The Ghost: mysterious driver linking the seasons.
- Nika: race intelligence and route scout.

**Main story missions**
01 Return
02 First Encounter
03 Ariana's Garage
04 Central Rivalry
05 Night Run
06 Northern Route
07 Old Rival
08 Drift Trial
09 Crew Race
10 Ghost Trail
11 Forgotten Road
12 Alborz Test
13 Shadow Pursuit
14 R-Series Prototype
15 Underground Grand Prix
16 The Tunnel
17 Final Rival
18 The Ghost's Message

## Core gameplay pillars
- Skill-based driving: acceleration, braking, steering, grip, drift and nitro.
- Vehicle identity: distinct handling, audio, upgrades and visual customization.
- Exploration: discoverable roads, landmarks, shortcuts and hidden routes.
- Competition: circuit, sprint, point-to-point, drift, time attack, crew and pursuit events.
- Story: rival relationships, garage progression, unlocks and cinematic mission transitions.

## Vehicle identity
Original R-series vehicles draw inspiration from Iranian wildlife and natural forms. Initial concepts include:
- R-01 CHEETAH: balanced performance coupe inspired by the Persian cheetah.
- R-02 WOLF: aggressive street performance coupe.
- R-03 MOUNTAIN: off-road utility vehicle.
- R-04 FALCON: high-speed aerodynamic performance car.

These are design briefs, not completed production-grade 3D assets. Final vehicles require authored meshes, UVs, materials, interiors, wheel rigs, LODs, collision meshes and engine audio.

## Production quality requirements
The target is a real-time 3D mobile game, not a static mockup. Production assets must include optimized vehicle meshes, detailed regional environments, road networks, collision, traffic and rival AI, weather, time-of-day, engine and environment audio, music/radio, VFX, touch and gyroscope controls, save data and Android performance profiling.

## Release gates for Season 1
A build is not considered a playable milestone until it opens on target Android hardware and the following are tested:
- vehicle control and camera
- collision and road boundaries
- touch controls and adjustable sensitivity
- stable frame pacing and memory use
- mission start/finish loop
- audio playback
- save/load
- Android export and install

## Current repository milestone: test build 0.13
The test build has seven race challenges plus a story prologue, named AI crews, a police-pursuit prototype, a mine-tunnel shortcut and a canyon bridge route. It also has an automatic day/night cycle, selectable rain/fog/snow, roadside lights, generated engine/ambience/radio sound and skippable character-dialogue camera intros.

The driving route is still a procedural blockout. `tools/build_tehran_osm.py` downloads an attributed OpenStreetMap extract for Tehran, Karaj, Alborz roads, buildings and environmental context, but that GeoJSON is not yet used to create the playable level. Character models, animation, voice acting, production music, realistic vehicle physics, detailed authored environments and Android device profiling remain future work. This is a test build, not a final release.
