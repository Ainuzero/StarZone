# Claude implementation handoff — Paper-Craft exterior skin

Task: integrate `spaceship_skin/` into the existing Godot project and fix the zoom-out
exterior/interior mismatch shown in the supplied gameplay video.

Non-negotiable design rule:
- Treat the existing interior deck's OUTER perimeter as the authoritative footprint.
- Do not invent a second independent hull silhouette.
- Exterior roof, underside, and side armor panels must be derived from the same local
  coordinates and transform as the interior deck.
- Wings/fins/engines are optional appendages, not the source of fuselage dimensions.

Required workflow:
1. Inspect the existing Godot scene tree and identify the ship root, interior deck mesh,
   room layout, camera, and current exterior skin generation.
2. Extract the actual deck perimeter in ship-local XZ coordinates. Do not use the
   sample footprint in this package as production truth.
3. Update `config/ship_footprint.json` with the actual points and correct winding.
4. Confirm shared origin, scale, rotation, and vertical offsets.
5. Run `tools/validate_footprint.py` (or port equivalent validation if Python unavailable).
6. Integrate `godot/PaperCraftHull.gd`, then rebuild the skin.
7. Create panelized top/side/bottom plates with paper-craft folds/chamfers and controlled
   seams. Keep panel details at a consistent texel density.
8. Ensure no gaps or floating panels at corners; use small overlap where needed.
9. Test top-down alignment, oblique camera, and the same zoom-out distance that exposed
   the original glitch. Verify the hull stays aligned with the interior silhouette.
10. Update HANDOFF.md and relevant docs with exact files changed, tests run, screenshots,
    known limitations, and next steps.

Do not:
- replace the interior layout to fit an unrelated generated exterior;
- scale the exterior independently to hide mismatch;
- make the hull excessively low-poly;
- claim completion without running the project and checking zoom-out;
- overwrite unrelated project work.

The starter footprint is illustrative only. If the actual interior outline cannot be
extracted safely, stop and report the missing scene/resource instead of guessing.
