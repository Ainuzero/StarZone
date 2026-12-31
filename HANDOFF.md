# Handoff Star Zone v1.0.0 — Planet Asset Bank

Repo: Ainuzero/StarZone, branch main. Engine Godot 4.8, GDScript, GL Compatibility, landscape 640x360.
APK test link: https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk

## Baseline
- Latest baseline before this task: v0.9.0, commit 0a933e2939f2e042664b51a859b4468455d597b1.
- The uploaded StarZone-v0_8_0-patch.zip is stale; it was not applied over main.
- Existing planet runtime remains in scripts/planet: spherical zoom, 3 procedural presets, 32px tile, 16x16 streamed chunks, TileMapLayer, Y-sort props.

## Done in v1.0.0
- Audited all 8 owner-provided planet art boards.
- Camera decision: 2D orthographic top-down with restrained 3/4 oblique depth, not full isometric.
- Added planet asset bank taxonomy for river, cliffs/mining, jungle, desert, grassland, lake, coast, swamp.
- Added art direction, import policy, immutable source folder instructions, and crop-panel script.
- Preserved current runtime and v0.9 generator; no risky wholesale replacement.

## Not yet done / important limitation
- The 8 boards are presentation/reference sheets with labels, panel borders and grid overlays, not clean sprite atlases.
- GitHub connector cannot upload local binary files directly. The source JPGs are therefore NOT yet in repository; owner must upload them to assets/planet/source/ using names listed in its README.
- Crop script has not been run because source JPGs are not yet in repository.
- Individual clean tile/prop extraction, runtime TileSet integration, new biome activation, visual preview, Godot headless tests and Android build are pending.
- No claim that new planet art is already running in game.

## Files added
- assets/planet/README.md
- assets/planet/source/README.md
- assets/planet/planet_asset_bank.json
- docs/planet-camera-art-direction.md
- tools/import_planet_asset_boards.py
- tests/test_planet_asset_bank.gd

## Next workflow
1. Upload source JPGs: 1128504.jpg (river), 1128505.jpg (cliffs), 1128506.jpg (jungle), 1128507.jpg (desert), 1128508.jpg (grassland), 1128509.jpg (lake), 1128518.jpg (coast), 1128519.jpg (swamp).
2. Run: python3 tools/import_planet_asset_boards.py
3. Inspect crops; extract individual clean tiles/props (remove labels/grid/background) and create 32x32 TileSet atlases.
4. Integrate terrain families gradually into planet_data.gd and chunk_streamer.gd; retain fallback presets.
5. Add deterministic and visual tests, run Godot headless import/tests, Android ARM64 CI, then manual HP test.

## Persistent rules
- Indonesian, mobile-friendly; inspect current main before editing; DIFF-only.
- No tokens/keys in repository or logs.
- Headless import must have no ERROR before commit; state tests not run.
- Every task: preview, updated handoff/prompt, push, APK link, complete project ZIP. If unavailable, state why.

## Prompt artifact
Lanjutkan integrasi 8 papan aset planet dari pemilik proyek. Kamera tetap orthographic top-down oblique ringan, bukan isometrik. Jangan mengaktifkan bioma baru sebelum clean tile atlas dan props tersedia. Jalankan crop script, inspeksi hasil, ekstrak tile 32px dan cliff faces, lalu integrasikan per keluarga terrain dengan test.
