#!/usr/bin/python3
"""Offline structural checks for the ROAD OF PERSIA test build."""

from __future__ import annotations

import re
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
REQUIRED_FILES = [
    ROOT / "project.godot",
    ROOT / "scenes/opening.tscn",
    ROOT / "scenes/menu.tscn",
    ROOT / "scenes/garage.tscn",
    ROOT / "scenes/main.tscn",
    ROOT / "scripts/menu.gd",
    ROOT / "scripts/garage.gd",
    ROOT / "scripts/main.gd",
    ROOT / "scripts/game_manager.gd",
    ROOT / "scripts/car_catalog.gd",
    ROOT / "scripts/opening.gd",
    ROOT / "scripts/osm_map_builder.gd",
    ROOT / "scripts/steering_wheel.gd",
    ROOT / "tools/test_runtime.gd",
    ROOT / "tools/build_tehran_osm.py",
]
REQUIRED_MODES = ["time_trial", "sprint", "drift", "traffic", "crew", "pursuit", "checkpoint", "story"]
REQUIRED_INPUTS = ["accelerate", "brake", "reverse", "left", "right", "nitro", "drift"]


def fail(errors: list[str], message: str) -> None:
    errors.append(message)


def main() -> int:
    errors: list[str] = []
    for path in REQUIRED_FILES:
        if not path.is_file():
            fail(errors, f"missing required file: {path.relative_to(ROOT)}")

    project = (ROOT / "project.godot").read_text(encoding="utf-8")
    if "ROAD OF PERSIA" not in project:
        fail(errors, "project name is missing")
    if '"4.9"' not in project:
        fail(errors, "project is not configured for Godot 4.9")
    if 'config/version="0.14"' not in project:
        fail(errors, "project test version is not 0.14")
    if "GameManager=\"*res://scripts/game_manager.gd\"" not in project:
        fail(errors, "GameManager autoload is missing")

    menu = (ROOT / "scripts/menu.gd").read_text(encoding="utf-8")
    for mode in REQUIRED_MODES:
        if mode not in menu:
            fail(errors, f"menu does not expose mode: {mode}")

    main_script = (ROOT / "scripts/main.gd").read_text(encoding="utf-8")
    opening_script = (ROOT / "scripts/opening.gd").read_text(encoding="utf-8")
    if "R-YUZ.GAME" not in opening_script:
        fail(errors, "opening scene does not display R-YUZ.GAME")
    if "CheetahLeopardProfile" not in opening_script:
        fail(errors, "opening scene does not include the cheetah/leopard profile")
    for action in REQUIRED_INPUTS:
        if action not in main_script:
            fail(errors, f"racing script does not define input: {action}")
    for feature in [
        "checkpoint", "countdown", "finish_race", "update_ai", "drift_score",
        "update_pursuer", "update_shortcuts", "driver_roster", "build_shortcuts",
        "update_day_cycle", "cycle_weather", "audio_setup", "update_audio",
        "play_race_cinematic", "cinematic_lines",
        "OSMMapBuilder",
        "read_steering_value", "build_story_environment",
    ]:
        if feature not in main_script:
            fail(errors, f"racing script does not implement: {feature}")

    catalog = (ROOT / "scripts/car_catalog.gd").read_text(encoding="utf-8")
    car_entries = len(re.findall(r'\{"fa":', catalog))
    if car_entries != 11:
        fail(errors, f"car catalog should contain 11 entries, found {car_entries}")
    # Verify each garage entry resolves to one extracted GLB source.
    catalog_paths = re.findall(r'"path":"res://assets/vehicles_3d/([^"]+\.glb)"', catalog)
    if len(catalog_paths) != 11:
        fail(errors, f"car catalog should contain 11 extracted GLB paths, found {len(catalog_paths)}")
    if len(set(catalog_paths)) != len(catalog_paths):
        fail(errors, "car catalog contains duplicate GLB paths")
    source_dir = ROOT / "assets" / "vehicle_sources"
    source_stems = {path.stem for path in source_dir.glob("*.js")} if source_dir.is_dir() else set()
    catalog_stems = {Path(path).stem for path in catalog_paths}
    if catalog_stems != source_stems:
        missing = sorted(source_stems - catalog_stems)
        unknown = sorted(catalog_stems - source_stems)
        fail(errors, f"garage catalog/source mismatch (missing={missing}, unknown={unknown})")
    for old_path in re.findall(r'"path":"(res://assets/vehicles/[^\"]+)"', catalog):
        fail(errors, f"garage catalog points to non-extracted vehicle path: {old_path}")

    source_dir = ROOT / "assets" / "vehicle_sources"
    if not source_dir.is_dir():
        fail(errors, "vehicle source directory is missing")
    else:
        sources = list(source_dir.glob("*.js"))
        if len(sources) != 11:
            fail(errors, f"expected 11 vehicle source assets, found {len(sources)}")

    map_builder = (ROOT / "tools/build_tehran_osm.py").read_text(encoding="utf-8")
    for map_feature in ['way["highway"]', 'way["building"]', 'way["waterway"]', '"ODbL"']:
        if map_feature not in map_builder:
            fail(errors, f"OSM map extraction is missing {map_feature}")

    workflow = ROOT / ".github" / "workflows" / "godot-validation.yml"
    if workflow.is_file():
        workflow_text = workflow.read_text(encoding="utf-8")
        if "4.9-dev1_linux.x86_64" not in workflow_text:
            fail(errors, "CI does not install Godot 4.9 dev1")
        if "tools/test_project.py" not in workflow_text:
            fail(errors, "CI does not run structural project checks")
        if "tools/test_runtime.gd" not in workflow_text:
            fail(errors, "CI does not run gameplay runtime checks")
    if "OSMMapBuilder.load_file" not in main_script:
        fail(errors, "main scene does not load optional georeferenced OSM context")

    if errors:
        print("PROJECT TEST FAILED")
        for error in errors:
            print(f"- {error}")
        return 1

    print("PROJECT TEST PASSED")
    print(f"- 11 vehicle catalog entries")
    print(f"- 8 race modes/story intro")
    print(f"- 7 required input actions")
    print(f"- menu, garage and racing scenes present")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
