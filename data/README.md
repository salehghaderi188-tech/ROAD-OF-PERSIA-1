# Tehran–Alborz real-map data

The Godot runtime can now load a clipped GeoJSON FeatureCollection at:

`res://data/tehran_alborz.geojson`

The importer reads OpenStreetMap features tagged with `highway` and `building`.
Road widths are approximated from road class; building heights use `height` or
`building:levels`, with a conservative fallback when the source has no height.

## First playable area

Use a small first extract around central/western Tehran. Keep the extract clipped
to a manageable area for Android; expand the boundary only after profiling on a phone.
The importer origin currently defaults to latitude `35.7000`, longitude `51.4000`.
Change those two exported values in `scripts/osm_world_builder.gd` to match the
center of the selected extract.

## Preparing the GeoJSON

1. Open https://overpass-turbo.eu/ in a browser.
2. Run an Overpass query for the chosen Tehran boundary, requesting ways tagged
   `highway` and `building` (include their geometry).
3. Export the result as GeoJSON.
4. Save it as `data/tehran_alborz.geojson` in this repository.
5. Open the project in Godot 4.3. When the file exists, the race scene loads the
   OSM-derived roads/buildings; otherwise it deliberately keeps the old test road
   as a fallback.

Do not claim this is a complete or survey-grade reconstruction: OSM coverage,
building heights, and road attributes vary by neighborhood. Terrain elevation
requires a separate DEM source and is not yet included in this importer.

## Attribution and license

Map data © OpenStreetMap contributors, available under the Open Database License
(ODbL). When distributing a build that contains OSM-derived data, include clear
attribution to OpenStreetMap contributors and comply with ODbL share-alike terms.

Attribution: https://www.openstreetmap.org/copyright
License: https://opendatacommons.org/licenses/odbl/
