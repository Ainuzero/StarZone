# Planet Asset Bank

This directory is the source-of-truth catalog for planet art supplied by the project owner.

- `source/`: original reference boards, unchanged.
- `reference_panels/`: crops for visual inspection only.
- `planet_asset_bank.json`: biome taxonomy and camera/runtime notes.

IMPORTANT: the uploaded JPGs are presentation boards, not clean production sprite atlases. Their mockup panels contain labels, grid overlays, and baked backgrounds. Do not assign them directly to TileSetAtlasSource or use a full board as a game texture. Extract individual tiles/props from clean source art before runtime integration.

Put the eight original JPGs in `source/` using the filenames listed in the JSON, then run:
`python3 tools/import_planet_asset_boards.py`
