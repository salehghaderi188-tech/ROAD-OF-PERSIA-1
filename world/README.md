# World Production

All playable regions are split into streamable chunks. Visual terrain, collision, road network, race navigation and landmarks must remain separate resources.

## Season 1
See `world/tehran_alborz/region_manifest.json` for the planned playable districts and road corridors.

## Coordinate and scale convention
- Godot units represent meters.
- X: east/west; Y: elevation; Z: north/south.
- Vehicle forward: local -Z.
- Chunk origin is its southwest ground-level corner.
- Keep chunk dimensions consistent and avoid duplicated boundary geometry.

## Accuracy policy
The current v0.10 road is a procedural test environment, not a surveyed map. A geographically faithful city requires verified road/terrain source data and a documented asset source/license. The manifest describes production scope, not completed geography.
