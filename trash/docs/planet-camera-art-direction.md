# Planet Camera & Art Direction — v1.0

## Camera verdict
Keep the current planet surface as a **2D orthographic top-down view with a restrained 3/4/oblique depth treatment**. The supplied mockups are compatible with this camera family. They show the ground from above while exposing the vertical front face of cliffs, banks, and raised terrain. They are not a true isometric projection.

Do not rotate/shear the whole map into diamond-shaped isometric coordinates. Keep the existing square 32 px tile grid and the current 640x360 landscape viewport.

## Render rules
1. Ground and water are flat top-down surfaces; tile edges stay aligned to the square grid.
2. Cliff walls, river banks, ledges, stairs, docks, and building fronts are separate depth-face layers.
3. Anchor tall props at their feet/base; use Y-sort for trees, large rocks, stumps, and characters.
4. Keep collision on the footprint/base, not the full visual rectangle.
5. Use nearest-neighbour filtering and integer-friendly scaling. No texture blur.
6. Bridges, docks, stairs, and mine entrances are traversable only where their walkable footprint says so.
7. Keep camera zoom and world coordinates unchanged; adapt art to the camera, not vice versa.

## Source board review
Eight owner-supplied boards have been catalogued: river, cliffs/mining, jungle, desert, grassland, lake, coast, swamp. The boards include mockup screenshots, autotile previews, props, decals, labels and grid lines. They are **not clean sprite atlases**. Cropped panels are for reference and planning only; do not ship them as live game textures.

## Asset extraction pipeline
- Preserve original boards under `assets/planet/source/`.
- Run `tools/import_planet_asset_boards.py` to make panel crops and an import report.
- Extract individual tiles/props from the cleanest source art, removing labels/grid/background only after visual verification.
- Create dedicated TileSet atlas resources per terrain family; keep cliff faces and props as Sprite2D/scene assets.
- Add a runtime biome only after its ground, transition, cliff and prop assets exist and a Godot import test passes.

## Existing runtime compatibility
Current v0.9.0 planet runtime uses 32 px tiles, 16x16 streamed chunks, three procedural biome presets (forest/desert/ice), TileMapLayer, nearest filtering, and Y-sorted props. This pipeline remains intact until clean production atlases are ready.
