#!/usr/bin/env python3
"""Build a mobile-sized Greater Tehran and southern Alborz OSM GeoJSON extract."""
import json
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

# Mobile-sized regional extract covering Greater Tehran and southern Alborz.
SOUTH, WEST, NORTH, EAST = 35.45, 50.90, 36.10, 51.80
ENDPOINTS = [
    "https://overpass-api.de/api/interpreter",
    "https://overpass.kumi.systems/api/interpreter",
    "https://overpass.nchc.org.tw/api/interpreter",
]
QUERY = f"""[out:json][timeout:180];
(
  way["highway"]({SOUTH},{WEST},{NORTH},{EAST});
  way["building"]({SOUTH},{WEST},{NORTH},{EAST});
);
out body geom;
"""

def main():
    os.makedirs("road_of_persia_010/data", exist_ok=True)
    request = urllib.request.Request(
        ENDPOINTS[0],
        data=QUERY.encode("utf-8"),
        headers={"Content-Type": "application/x-www-form-urlencoded",
                 "User-Agent": "RoadOfPersiaMapBuilder/1.0"},
        method="POST",
    )
    payload = None
    errors = []
    for endpoint in ENDPOINTS:
        try:
            request = urllib.request.Request(
                endpoint, data=QUERY.encode("utf-8"),
                headers={"Content-Type": "application/x-www-form-urlencoded",
                         "User-Agent": "RoadOfPersiaMapBuilder/1.0"},
                method="POST")
            with urllib.request.urlopen(request, timeout=240) as response:
                payload = json.loads(response.read().decode("utf-8"))
            break
        except Exception as exc:
            errors.append(f"{endpoint}: {exc}")
            time.sleep(3)
    if payload is None:
        raise RuntimeError("All Overpass endpoints failed: " + " | ".join(errors))

    roads, buildings = [], []
    for element in payload.get("elements", []):
        if element.get("type") != "way" or not element.get("geometry"):
            continue
        tags = element.get("tags", {})
        coords = [[point["lon"], point["lat"]] for point in element["geometry"]]
        if len(coords) < 2:
            continue
        if tags.get("highway"):
            roads.append({"type": "Feature",
                          "properties": {**tags, "osm_id": element.get("id")},
                          "geometry": {"type": "LineString", "coordinates": coords}})
        elif tags.get("building") and coords[0] == coords[-1] and len(coords) >= 4:
            buildings.append({"type": "Feature",
                              "properties": {**tags, "osm_id": element.get("id")},
                              "geometry": {"type": "Polygon", "coordinates": [coords]}})

    # Preserve all road ways first; cap total to match the mobile importer budget.
    features = roads[:1500] + buildings[:max(0, 2500 - min(len(roads), 1500))]
    if not features:
        raise RuntimeError("Overpass returned no usable road/building ways.")
    collection = {
        "type": "FeatureCollection",
        "name": "Tehran_Alborz_OSM",
        "metadata": {
            "source": "OpenStreetMap contributors",
            "license": "ODbL",
            "bbox_south_west_north_east": [SOUTH, WEST, NORTH, EAST],
            "coverage": "Greater Tehran and southern Alborz regional extract",
            "roads_available": len(roads),
            "buildings_available": len(buildings),
            "features_exported": len(features),
        },
        "features": features,
    }
    path = "road_of_persia_010/data/tehran_alborz.geojson"
    with open(path, "w", encoding="utf-8") as output:
        json.dump(collection, output, ensure_ascii=False, separators=(",", ":"))
    size = os.path.getsize(path)
    print(f"Wrote {path}: {len(roads)} roads, {len(buildings)} buildings, "
          f"{len(features)} exported features, {size / 1024 / 1024:.1f} MiB")
    if len(roads) == 0:
        raise RuntimeError("OSM extract contains no road features.")
    if size > 90 * 1024 * 1024:
        raise RuntimeError("Extract exceeds the 90 MiB safety limit; reduce the bbox.")

if __name__ == "__main__":
    main()
