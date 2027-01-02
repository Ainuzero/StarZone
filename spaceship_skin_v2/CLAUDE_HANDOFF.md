# Claude handoff — Apollo Paper-Craft Skin V2

Repository inspected: `Ainuzero/StarZone`, branch `main`, Godot 4.8.

## Root cause found in main
- `hd2d_starclan.gd`: `LEGACY_FUSELAGE = false` disables the earlier tapered Body/Head/Tail assembly.
- V1 `PaperCraftHull.gd` triangulates the union of three `inside` rectangles into a flat stepped roof and straight side walls. It removes the tapered nose/tail.
- Wings remain the old fixed rectangular slabs, independent of the new V1 hull outline. Their roots do not sample the new hull edge.
- `hd2d_ship.gd` expects one `_faceted` Node3D and manages visibility through `_sync_shell`; preserve this lifecycle and do not change camera clipping for the first test.

## V2 files
- `scripts/ApolloPaperCraftV2.gd`: station-based continuous hull, beveled cross section, tapered shoulders, swept trapezoid wings attached by sampling the same hull width function.
- `assets/textures/*.png`: newly drawn modular high-detail panel textures.
- `config/apollo_papercraft_v2.json`: source coordinate contract and station profile.
- `docs/SOURCE_AUDIT.md` and `docs/INTEGRATION.md`.

## Integration
1. Keep V1 and current scene intact; add V2 behind a temporary builder flag.
2. Add `const V2 = preload("res://spaceship_skin_v2/scripts/ApolloPaperCraftV2.gd")` to `hd2d_starclan.gd`.
3. In `build(root)`, choose V2 OR the existing builder, never both. V2 should return one Node3D shell root assigned to `_faceted`.
4. Do not modify `_w()` coordinate constants or the camera/zoom lifecycle initially.
5. Compare top orthographic projection against the three interior `inside` rectangles in `assets/ship/parts/parts.json`.
6. Check both wing roots touch/overlap the hull, the nose and engine end taper, and no deck footprint is exposed outside the hull.
7. Test zoom far, mid, near and inside/outside transition. Capture screenshots and update HANDOFF.md.
8. If station widths need adjustment, measure actual plan extents; do not change interior layout to fit the hull.
9. Keep V2 experimental until it is run in Godot and verified on the user's phone.

## Do not claim
This ZIP has not been run in the user's Godot project. No runtime fit or APK test is claimed.
