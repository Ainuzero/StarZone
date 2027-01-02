# Source audit

Inspected `Ainuzero/StarZone` main:
- `HANDOFF.md`
- `scripts/camera/hd2d_starclan.gd`
- `scripts/camera/hd2d_ship.gd`
- `assets/ship/parts/parts.json`
- `spaceship_skin/godot/PaperCraftHull.gd`
- `spaceship_skin/config/ship_footprint.json`

Confirmed:
- Interior deck `inside` rectangles are `[218,375,418,371]`, `[636,170,1179,764]`, `[1810,368,452,378]`.
- StarClan mapping is U=32, CX=1240, CY=552, OX=0.35, SX=155, SZ=139, YK=3.05, Y_LIFT=0.05.
- V1 disables the old tapered fuselage and replaces it with a triangulated stepped rectangle union.
- Wings still use fixed slab coordinates and do not derive their root edge from the new hull.

Interpretation:
The visual failure is a geometry/attachment mismatch, not just a texture problem. V2 uses a longitudinal hull width profile and samples that same profile for wing roots.

Caveat:
Station widths are a controlled starting approximation derived from the three interior rectangles and prior StarClan dimensions. They require top-view verification in Godot before acceptance.
