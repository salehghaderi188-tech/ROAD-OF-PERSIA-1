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


## v0.10 connected runtime detail layer

The main scene loads `tehran_alborz_world.gd` and then `tehran_alborz_detail_pack.gd`. The detail layer adds Persian/English district and route boards, speed-limit boards, zebra crossings and stop lines, traffic/pedestrian signals, a bus shelter, urban side-street intersection, shopfront labels, hillside retaining walls and drains, scenic pull-outs, suburban median reflectors, service plaza, highway gantry and merge markings, Karaj toll/service props, Alborz village houses, dry riverbed, tunnel interior lights and walls, hairpin chevrons, and race checkpoint gates.

These are connected procedural game props for the v0.10 blockout. They are not a surveyed reconstruction, traffic signal AI, or final photorealistic assets. The OSM fetch utility is a separate source-data workflow; its GeoJSON is not silently treated as a GPS-accurate replacement for the designed route.
