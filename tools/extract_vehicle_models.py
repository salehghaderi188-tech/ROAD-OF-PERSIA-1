#!/usr/bin/env python3
"""Extract embedded binary glTF payloads from the vehicle source wrappers.

The source files are JavaScript wrappers containing an exported base64 GLB
string, not executable vehicle gameplay scripts.
"""
from __future__ import annotations

import base64
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE_DIR = ROOT / "assets" / "vehicle_sources"
OUTPUT_DIR = ROOT / "assets" / "vehicles_3d"
PATTERN = re.compile(r"""export\s+default\s+(['"])([A-Za-z0-9+/=_-]+)\1\s*;?""", re.DOTALL)


def extract(source: Path, destination: Path) -> None:
    text = source.read_text(encoding="utf-8")
    match = PATTERN.search(text)
    if not match:
        raise ValueError(f"{source.name}: expected an exported base64 payload")
    encoded = match.group(2)
    # URL-safe base64 is accepted too; normalize padding before decoding.
    encoded = encoded.replace("-", "+").replace("_", "/")
    encoded += "=" * ((-len(encoded)) % 4)
    data = base64.b64decode(encoded, validate=True)
    if len(data) < 12 or data[:4] != b"glTF":
        raise ValueError(f"{source.name}: decoded data is not a binary glTF (GLB)")
    version = int.from_bytes(data[4:8], "little")
    declared_length = int.from_bytes(data[8:12], "little")
    if version != 2 or declared_length != len(data):
        raise ValueError(
            f"{source.name}: invalid GLB header (version={version}, "
            f"declared={declared_length}, actual={len(data)})"
        )
    destination.write_bytes(data)
    print(f"OK {source.name} -> {destination.relative_to(ROOT)} ({len(data):,} bytes)")


def main() -> int:
    sources = sorted(SOURCE_DIR.glob("*.js"))
    if not sources:
        print(f"No vehicle source files found in {SOURCE_DIR}", file=sys.stderr)
        return 2
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    expected = {f"{source.stem}.glb" for source in sources}
    for stale in OUTPUT_DIR.glob("*.glb"):
        if stale.name not in expected:
            stale.unlink()
            print(f"REMOVED stale {stale.relative_to(ROOT)}")
    failures = []
    for source in sources:
        try:
            extract(source, OUTPUT_DIR / f"{source.stem}.glb")
        except Exception as exc:  # report all broken source assets in one run
            failures.append(str(exc))
    if failures:
        for failure in failures:
            print(f"ERROR {failure}", file=sys.stderr)
        return 1
    print(f"Extracted and validated {len(sources)} vehicle GLB files.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
