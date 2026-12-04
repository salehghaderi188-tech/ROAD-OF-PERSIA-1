# Season 1 — Tehran & Alborz

This is the production map plan for the first season. The first playable milestone should prioritize a compact, connected driving area rather than a huge empty terrain.

## Build order
1. Main highway corridor and one interchange.
2. Urban blocks and recognizable Tehran skyline silhouettes.
3. Northbound climb into Alborz foothills.
4. Mountain pass with switchbacks, tunnels and overlooks.
5. Side streets, shortcuts and hidden route entrances.
6. Race checkpoints, traffic paths and rival spawn points.

## Detail layers
- Terrain: heightfield/mesh, rock faces, soil and terrain transitions.
- Roads: lane mesh, markings, shoulders, barriers, signs, drainage and collision.
- City: block footprints, building shells, roof silhouettes, windows and street props.
- Nature: scrub, trees, boulders, dry riverbeds and seasonal foliage.
- Lighting: sun, sky, streetlights, emissive signs, fog and night visibility.
- Gameplay: spawn zones, checkpoints, race gates, pursuit zones and hidden routes.

## Performance
Use 250–500 m world chunks as an initial profiling hypothesis, not a fixed final value. Tune chunk size from device measurements. Add distance LOD, occlusion, collision simplification and texture budgets before adding decorative density.
