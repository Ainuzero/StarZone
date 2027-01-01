# Handoff Star Zone v1.0.0 — Planet Asset Bank

Repo: Ainuzero/StarZone, branch main. Engine Godot 4.8, GDScript, GL Compatibility, landscape 640x360.

## Dasar project
- Melanjutkan main setelah v0.9.0 (jangan menerapkan patch ZIP v0.8.0 karena sudah tertinggal).
- v0.9.0 tetap menjadi dasar: planet spherical zoom, 3 procedural presets, chunk streaming, Y-sort props, Android workflow dan tests.

## Pekerjaan v1.0.0
- Audit visual 8 papan aset planet yang diberikan pemilik.
- Keputusan kamera: 2D orthographic top-down dengan oblique depth ringan; bukan isometric penuh.
- Menambahkan katalog 8 keluarga bioma: river, cliffs/mining, jungle, desert, grassland, lake, coast, swamp.
- Menambahkan panduan kamera dan aturan render/asset extraction.
- Menambahkan script crop panel untuk review, beserta metadata koordinat panel.
- Tidak mengganti runtime terrain generator v0.9.0 sebelum atlas tile bersih tersedia.

## Batasan yang harus diketahui
- Delapan upload merupakan presentation/reference boards, bukan clean sprite atlases. Mockup berisi teks, garis grid, panel preview, dan prop sheet. Crop dari board tetap reference-only.
- File sumber JPG belum dapat di-commit lewat konektor GitHub ini karena konektor yang tersedia hanya menerima teks/base64 blob dan tidak menyediakan upload file lokal langsung. Simpan JPG di assets/planet/source/ lalu jalankan script; README di folder menjelaskan nama yang dibutuhkan.
- Paket StarZone-v0_8_0-patch.zip yang diberikan adalah patch lama. Tidak diterapkan ke main karena repo saat ini sudah v0.9.0; menerapkannya berisiko menimpa perubahan terbaru.
- Belum ada uji Godot/Android untuk aset baru karena belum ada file sumber di repo dan belum ada runtime tileset yang diekstrak.

## Alur kerja selanjutnya
1. Upload 8 JPG asli ke assets/planet/source/ (nama sesuai README).
2. Jalankan python3 tools/import_planet_asset_boards.py.
3. Dari panel referensi, ekstrak tiap tile/prop menjadi PNG bersih; hapus grid/label/background dengan inspeksi manual.
4. Bangun TileSet atlas 32x32 untuk ground/water/transitions; cliff faces dan props menjadi Sprite2D/scene dengan foot anchors.
5. Tambah runtime biome satu per satu, update planet_data + chunk_streamer mapping, tambah test deterministik dan test visual.
6. Jalankan Godot headless import/tests, Android ARM64 build, lalu tes manual di HP.

## Ketentuan kerja berkelanjutan
- Bahasa Indonesia, ramah ponsel; jangan buat ulang dari nol.
- Periksa main terbaru sebelum mengedit; DIFF-only pada file yang sudah ada.
- Jangan tulis token/kunci ke repo atau log.
- Uji import headless tanpa ERROR sebelum commit; catat apa yang belum diuji.
- Setiap pekerjaan: preview, prompt handoff, push, APK, ZIP proyek lengkap; bila tidak bisa, jelaskan.

## Prompt artifact
Lanjutkan integrasi asset planet Star Zone dari 8 papan referensi pemilik. Jangan ubah kamera menjadi isometrik. Pertahankan orthographic top-down 3/4 ringan dan tile 32px. Baca HANDOFF.md, HANDOFF-v1.0.0.md, PROJECT_CONTEXT.md, PROMPT-lanjutan.md. Setelah JPG sumber tersedia, crop panel, ekstrak clean tiles, buat TileSetAtlasSource per keluarga terrain, lalu integrasikan bertahap ke planet_data.gd dan chunk_streamer.gd dengan uji. Jangan menimpa runtime v0.9.0 dengan patch ZIP v0.8.0.
