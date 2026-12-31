#!/usr/bin/env python3
"""Crop owner-provided planet asset reference boards into review panels.

These are NOT clean sprite sheets. Output is reference-only; never import the
crops as runtime TileSet atlases. Requires Pillow: pip install pillow.
"""
from pathlib import Path
from PIL import Image
import json

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "assets/planet/source"
OUT = ROOT / "assets/planet/reference_panels"
BOARDS = {
    "river": ("1128504.jpg", {
        "preview": (40, 155, 435, 465),
        "autotile": (470, 150, 805, 465),
        "transitions": (830, 145, 1090, 620),
        "props": (1095, 145, 1520, 455),
    }),
    "cliffs": ("1128505.jpg", {
        "preview": (35, 80, 545, 465),
        "autotile": (555, 85, 930, 425),
        "cliffs": (940, 80, 1245, 625),
        "props": (1250, 80, 1525, 450),
    }),
    "jungle": ("1128506.jpg", {
        "preview": (35, 135, 435, 410),
        "autotile": (475, 135, 790, 420),
        "transitions": (475, 435, 795, 625),
        "props": (805, 135, 1525, 625),
    }),
    "desert": ("1128507.jpg", {
        "preview": (570, 10, 955, 205),
        "autotile": (25, 220, 500, 625),
        "transitions": (520, 220, 825, 625),
        "props": (835, 215, 1525, 625),
    }),
    "grassland": ("1128508.jpg", {
        "preview": (25, 80, 515, 455),
        "autotile": (520, 85, 870, 410),
        "transitions": (875, 85, 1110, 415),
        "props": (1115, 80, 1525, 455),
    }),
    "lake": ("1128509.jpg", {
        "preview": (30, 125, 435, 505),
        "autotile": (470, 135, 795, 420),
        "transitions": (470, 435, 820, 625),
        "props": (830, 120, 1525, 470),
    }),
    "coast": ("1128518.jpg", {
        "preview": (30, 115, 440, 465),
        "autotile": (470, 125, 815, 435),
        "transitions": (470, 440, 1210, 625),
        "props": (825, 115, 1525, 435),
    }),
    "swamp": ("1128519.jpg", {
        "preview": (30, 130, 435, 425),
        "autotile": (470, 135, 800, 425),
        "transitions": (470, 435, 800, 625),
        "props": (810, 130, 1525, 625),
    }),
}

def main():
    OUT.mkdir(parents=True, exist_ok=True)
    report = {"reference_only": True, "boards": {}}
    for biome, (filename, panels) in BOARDS.items():
        source = SOURCE / filename
        if not source.exists():
            print(f"MISSING: {source}")
            continue
        image = Image.open(source).convert("RGB")
        target = OUT / biome
        target.mkdir(parents=True, exist_ok=True)
        report["boards"][biome] = {"source": str(source.relative_to(ROOT)), "size": list(image.size), "panels": {}}
        for name, bounds in panels.items():
            crop = image.crop(bounds)
            out = target / f"{name}.jpg"
            crop.save(out, quality=92, optimize=True)
            report["boards"][biome]["panels"][name] = {
                "path": str(out.relative_to(ROOT)), "bounds": list(bounds), "size": list(crop.size)
            }
            print(f"OK: {out.relative_to(ROOT)} {crop.size}")
    (OUT / "import_report.json").write_text(json.dumps(report, indent=2), encoding="utf-8")
    print("Selesai. Panel adalah referensi visual, bukan aset runtime.")

if __name__ == "__main__":
    main()
