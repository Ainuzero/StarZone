# Starship Paper-Craft Skin Kit (Godot 4)

## What this package solves
The video shows two representations of one ship: an explorable interior deck and an
exterior skin. During zoom-out, the exterior hull does not consistently follow the
interior deck footprint. This kit changes the construction rule:

**The interior's outer deck perimeter is the single source of truth.**
The exterior roof skin, keel/bottom skin, and side wall panels are generated from
that exact same perimeter. This prevents an independently-authored hull silhouette
from drifting away from the room layout.

## Package
- `art/source/papercraft_asset_sheet.png`: generated visual source sheet.
- `art/crops/*.png`: approximate grouped crops for hull, sides, wings, nose, engines.
- `config/ship_footprint.json`: editable starter footprint and panel parameters.
- `godot/PaperCraftHull.gd`: Godot 4 tool script generating roof, segmented side skin,
  and keel from the footprint.
- `tools/crop_asset_groups.py`: re-run grouped crop generation.
- `tools/validate_footprint.py`: checks duplicate points and self-intersections.

## Important: starter footprint vs actual ship
The included footprint is an approximate long, tapered deck matching the video silhouette.
It is NOT extracted from the project's actual interior geometry. Before merging:
1. Open your real interior scene.
2. Read the outermost deck boundary in the ship's local XZ coordinates.
3. Replace `deck_outline` in `config/ship_footprint.json` with those exact coordinates.
4. Keep the same local origin, scale, and rotation as the interior deck.
5. Run `python tools/validate_footprint.py`.

Do not tune the exterior hull points separately after this. If the interior changes,
update the footprint once and rebuild the skin.

## Install in an existing Godot project
Copy the `spaceship_skin` folder into the project's `res://` directory so paths become:
`res://spaceship_skin/config/...`, `res://spaceship_skin/godot/...`, etc.
Attach `PaperCraftHull.gd` to a Node3D named `ExteriorSkinBuilder`.
The builder uses `@export_tool_button`; click **Rebuild paper-craft hull** in the Inspector.
If the editor version does not support export tool buttons, call `rebuild_hull()` from
a temporary editor script or `_ready()` with `generate_on_ready=true`.

## How the paper-craft skin is built
- Roof: triangulated polygon surface, exactly matching the deck outline.
- Side skin: each outline edge is divided into short rectangular armor panels.
- Keel: bottom polygon uses the same footprint, dropped by `keel_drop`.
- Panel seams: `seam_gap` leaves small controlled breaks between side plates.
- Panel rhythm: `panel_length` controls the length of each side plate.

This is deliberately not a coarse low-poly hull approximation. The silhouette follows
the interior precisely; visual detail comes from the panel textures, bevel-like plate
edges, decals, vents, and layered trim.

## Recommended production construction
1. Use generated roof/side/keel meshes as alignment and fit baseline.
2. Replace grouped crop textures with individually cleaned transparent PNG panels.
3. Add separate mesh strips for chamfered top edges and corner folds (paper-craft tabs).
4. Add wings as optional appendages outside the footprint; never let them define the
   central fuselage footprint.
5. Keep all visible armor panel meshes children of `ExteriorSkinBuilder` so they share
   the same transform as the interior ship root.
6. Keep a small overlap between adjacent skin pieces to avoid cracks at oblique angles.
7. Use consistent panel scale and texel density across roof, sides, and underside.

## Debugging zoom mismatch
- Verify interior and exterior share the exact same parent transform.
- Disable independent scale/rotation on ExteriorSkinBuilder.
- Compare top-down orthographic view first, then side view, then gameplay camera.
- If roof boundary does not align: fix `deck_outline`, not camera zoom.
- If side panels float: verify `roof_height` and `keel_drop` against interior deck Y.
- If the whole ship shifts: align local origin/pivot, not individual pieces.

## Known limitations
The image model generated one composite sheet; current crops are grouped rectangles,
not automatically segmented individual sprites with transparent alpha. The GDScript
creates a functional geometric hull shell with mapped textures, but it does not infer
your project's actual deck outline, room coordinates, scene hierarchy, or existing
mesh transforms. A project-specific exact fit requires the real Godot project files.
