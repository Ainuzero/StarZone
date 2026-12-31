# Handoff Star Zone v0.9.0
Repo `Ainuzero/StarZone`, branch `main`. Godot 4.8, GDScript, gl_compatibility, landscape 640x360.
Preview: `docs/preview_v0.9.0.png`.
APK: https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk

- Prompt pembuatan aset: `docs/PROMPT-asset.md` + `docs/referensi_gaya_aset.png`.

## Selesai di v0.9.0
- Editor pesawat: `scripts/ui/dpad.gd` menggantikan joystick. Ketuk = geser 2 px; tahan = terus, makin cepat.
  Magnet ON menarik saat ketukan mendekati garis bantu (<= 6 px).
- Pintu lingkaran deploy jadi bagian lantai (Ryu menginjaknya).
- Planet bola: `scripts/planet/planet_data.gd` (benih (useed, planet), noise 3D, 7 sub-bioma, keliling 4096 ubin),
  `chunk_streamer.gd` (petak 16x16, maks 7x5 aktif, cache LRU 120, 2 petak per frame, TileMapLayer),
  `atmosphere.gd` + `assets/shaders/globe.gdshader` (peta jauh, awan, bola orbit siang-malam, rim Fresnel).
- Sinyal di `surface.gd`: `zoom_tier_changed(tier)`, `planet_loaded(planet_id)`, `pod_landing_finished()`.
- 8 reruntuhan per planet, kompas ke pod, O2 terisi lagi dekat pod.
- Uji: test_npc, test_game, test_v03, test_v08, test_v09.

## Catatan integrasi
- `ZoomCamera.free = true` untuk dunia tanpa tepi. Tingkat: surface >= 0.45, atmosphere >= 0.14, orbit di bawahnya.
- HUD cukup `set_status()`. Benda yang diambil disimpan sebagai id "cx:cy:i" di `data.mined`.

## Batasan / belum ada
- Belum diuji di HP (kelancaran, multitouch D-pad, lama muat bola).
- Peta jalan berbentuk silinder: tersambung timur-barat; kutub dibatasi tudung es (bukan cube-sphere).
- Gua/dungeon, cuaca, makhluk, persen eksplorasi flora/mineral, base/beacon.
- Tile sungai/jalan/danau (autotile).

## Berikutnya
1. Perbaiki temuan uji HP. 2. Gua prosedural `hash(planet_seed, cave_id)`. 3. Cuaca dan makhluk siang/malam.
4. Persentase eksplorasi di peta bintang. 5. Audio.

## Ketentuan kerja
1. Riset, pelajari, kerjakan; cek repo terbaru, jangan ulang dari nol. Bahasa Indonesia, ramah ponsel.
2. Ikuti PROMPT-lanjutan.md (aset LPC dan kredit, 4 arah, uji, sebutkan yang belum diuji, jangan tulis token).
3. Akhir kerja: preview, handoff, push, link APK, zip proyek lengkap, prompt artifact, ketentuan ini.

## Prompt artifact
Buat preview interaktif Star Zone v0.9.0 (Indonesia, ramah ponsel, satu file HTML): bola planet pixel-art dari satu benih
dengan noise 3D (hutan, gurun, es), zoom dari orbit lewat awan ke permukaan, dan editor kecil dengan tombol arah gaya
stik (ketuk = geser sedikit, tahan = terus) serta magnet.
