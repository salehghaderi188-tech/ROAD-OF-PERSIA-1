#!/usr/bin/env python3
"""Download a small Tehran OSM extract and convert ways to GeoJSON."""
import json
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

# Test region covers Tehran, Karaj and the first Alborz mountain roads.
SOUTH, WEST, NORTH, EAST = 35.65, 50.85, 36.05, 51.60
ENDPOINTS = [
    "https://overpass-api.de/api/interpreter",
    "https://overpass.kumi.systems/api/interpreter",
    "https://overpass.nchc.org.tw/api/interpreter",
]
QUERY = f"""[out:json][timeout:180];
(
  way["highway"]({SOUTH},{WEST},{NORTH},{EAST});
  way["building"]({SOUTH},{WEST},{NORTH},{EAST});
  way["waterway"]({SOUTH},{WEST},{NORTH},{EAST});
  way["natural"="water"]({SOUTH},{WEST},{NORTH},{EAST});
  way["landuse"]({SOUTH},{WEST},{NORTH},{EAST});
  way["railway"]({SOUTH},{WEST},{NORTH},{EAST});
);
out body geom;
"""

def main():
    os.makedirs("data", exist_ok=True)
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

    roads, buildings, context = [], [], []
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
        else:
            geometry_type = "Polygon" if coords[0] == coords[-1] and len(coords) >= 4 else "LineString"
            geometry = ({"type": "Polygon", "coordinates": [coords]}
                        if geometry_type == "Polygon"
                        else {"type": "LineString", "coordinates": coords})
            context.append({"type": "Feature",
                            "properties": {**tags, "osm_id": element.get("id")},
                            "geometry": geometry})

    # Prioritize the road network, then buildings and natural/transport context.
    features = roads[:8000] + buildings[:3000] + context[:1000]
    if not features:
        raise RuntimeError("Overpass returned no usable road/building ways.")
    collection = {
        "type": "FeatureCollection",
        "name": "Tehran_Karaj_Alborz_OSM",
        "metadata": {
            "source": "© OpenStreetMap contributors",
            "license": "ODbL",
            "bbox_south_west_north_east": [SOUTH, WEST, NORTH, EAST],
            "roads_available": len(roads),
            "buildings_available": len(buildings),
            "context_available": len(context),
            "features_exported": len(features),
        },
        "features": features,
    }
    path = "data/tehran_alborz.geojson"
    with open(path, "w", encoding="utf-8") as output:
        json.dump(collection, output, ensure_ascii=False, separators=(",", ":"))
    size = os.path.getsize(path)
    print(f"Wrote {path}: {len(roads)} roads, {len(buildings)} buildings, "
          f"{len(context)} water/landuse/rail features, "
          f"{len(features)} exported features, {size / 1024 / 1024:.1f} MiB")
    if size > 90 * 1024 * 1024:
        raise RuntimeError("Extract exceeds the 90 MiB safety limit; reduce the bbox.")

if __name__ == "__main__":
    main()
