# ROAD OF PERSIA-1 — The Birth of a Driver

**A 3D open-world mobile racing game set in Iran.** Season 1 begins in Tehran and Alborz and introduces the connected six-season world of Road of Persia.

## Technology
- Godot 4
- GDScript
- Mobile-first landscape layout
- GL Compatibility renderer for broad device support

## Open the project
1. Install Godot 4.
2. Download or clone this repository.
3. Import the folder containing `project.godot`.
4. Run `scenes/main.tscn`.

Desktop test controls: W / Up = accelerate, S / Down = brake/reverse, A / Left = steer left, D / Right = steer right, Space = nitro. On-screen touch controls are included in the current blockout.

## Project structure
- `scenes/` — game scenes
- `scripts/` — gameplay scripts
- `docs/GAME_DESIGN.md` — six-season vision and Season 1 story
- `assets/` — production art, audio and environment assets (to be added)

## Current milestone: 0.1 foundation
This first repository milestone contains a procedural 3D driving blockout, basic vehicle movement, chase camera, HUD, touch buttons and a simple day/night lighting cycle. The car and scenery are temporary geometry placeholders. This is **not yet** a finished realistic car model, finished Tehran environment, or Android release. The project has not yet been validated on a physical phone.

## Production roadmap
1. Replace the vehicle blockout with a production-quality R-01 CHEETAH model.
2. Build the Tehran–Alborz road network and detailed regional environment.
3. Add robust vehicle physics, traffic, rival AI and race events.
4. Add garage, tuning, story missions and progression.
5. Add weather, audio, radio, VFX and mobile optimization.
6. Test and package an installable Android build.

See [the full game design](docs/GAME_DESIGN.md).
