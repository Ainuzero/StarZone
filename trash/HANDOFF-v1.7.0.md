# Handoff Star Zone v1.7.0 — perumahan abad pertengahan
Repo Ainuzero/StarZone, main. Basis 87cf2ff (v1.6.0). Godot 4.8.
## Selesai
- `tools/make_medieval_housing.py` memotong lembar asli di `assets/env/modular/belum_dipakai/` -> `assets/medieval_housing/` + `data/houses.json`.
- `scripts/medieval_housing/medieval_house.gd`: state luar/masuk/dalam/keluar, AKSI untuk masuk, keluar, naik, turun; atap hilang; tabrakan per lantai.
- Prefab: Pondok (1 lantai, 2 atap), Rumah Kota (2 lantai, 2 atap), Rumah Saudagar (3 lantai). Menggantikan 6 jenis rumah_*.
- Benda pemukiman disingkirkan dari lahan rumah.
- Tes: test_housing (baru), test_v16, test_game, test_npc, test_v03, test_v08, test_v09, test_v13, test_v14, test_planet_asset_bank.
## Belum / penyimpangan dari master prompt
- Belum diuji di HP. Akademi dan istana masih memakai `house.gd` lama.
- Perapian (gambar v1.6) dan tangga (dirakit dari tekstur lantai) tidak ada di lembar aset.
- Satu skrip pengendali, bukan 8 skrip/.tscn terpisah; konfigurasi di data/houses.json (dihasilkan oleh tool).
- Posisi di dalam rumah tidak disimpan di save. Perabot belum bisa diinteraksi. Tampak 4 arah belum dipakai.
- Warga masih bisa berjalan ke dalam rumah saat pemain di dalam.
## Ketentuan kerja
1. Riset, pelajari, kerjakan; cek repo terbaru, jangan ulang dari nol. Bahasa Indonesia, ramah ponsel.
2. Ikuti PROMPT-lanjutan.md (LPC dan kredit, 4 arah, uji, sebutkan yang belum diuji, jangan tulis token).
3. Akhir kerja: preview, handoff, push, link APK
https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk, zip proyek lengkap, prompt artifact, ketentuan ini.
## Prompt artifact
Buat preview interaktif rumah Star Zone v1.7.0 (Indonesia, ramah ponsel): pilih Pondok, Rumah Kota, atau Rumah Saudagar, masuk lewat pintu, naik turun lantai, dari assets/medieval_housing dan data/houses.json.
