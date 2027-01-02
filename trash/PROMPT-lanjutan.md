# Prompt Handoff — Star Zone v1.0.0

Salin seluruh isi file ini ke coding agent.

---
Kamu melanjutkan game Android **Star Zone** (Godot 4.8, GDScript, gl_compatibility, landscape 640x360).
Repo: `Ainuzero/StarZone`, branch `main`. `Ainuzero/Star-Zone` tidak dipakai lagi.
Baca dulu: `GDD.md`, `PROJECT_CONTEXT.md`, `HANDOFF.md`, file ini.

## Aturan
- Konten build utama netral (aman untuk umum). Hanya NPC dewasa.
- Uji impor headless tanpa ERROR sebelum commit; commit kecil; push ke main; CI hijau.
- Jangan pernah menulis token atau kunci ke repo atau log.

## Ketentuan kerja dari pemilik proyek
1. Riset, pelajari, kerjakan. Jangan buat ulang dari nol. Balas dan buat antarmuka dalam bahasa Indonesia, nyaman di ponsel.
2. Art karakter dari Universal LPC (asli atau turunan); kredit dan lisensi wajib tampil. Jangan pakai aset game komersial atau karakter bermerek.
3. Sel 64x64; baris belakang, kiri, depan, kanan; jalan 9 frame, frame 0 diam. Gerakan baru harus 4 arah.
4. Jika aset tidak ada, buat sendiri dengan aset yang ada sebagai referensi.
5. Sebelum selesai jalankan uji, lihat hasil tiap arah, sebutkan yang belum diuji.

## Planet art direction (v1.0)
- Kamera permukaan planet: orthographic 2D top-down dengan oblique/depth ringan ala Stardew Valley; bukan isometrik penuh.
- Pertahankan grid tile 32x32, jangan diamond-grid, jangan shear/rotate seluruh dunia.
- Ground/water tetap top-down; cliff faces, bank, stairs, docks, bridge dan front faces menjadi layer terpisah.
- Props tinggi memakai foot/base anchor dan Y-sort; collision hanya pada footprint.
- Baca `docs/planet-camera-art-direction.md` dan `assets/planet/planet_asset_bank.json`.
- 8 board referensi: river, cliffs, jungle, desert, grassland, lake, coast, swamp.
- Board presentasi bukan clean sprite atlas. Jangan gunakan crop board sebagai texture runtime.
- Simpan JPG asli tanpa edit di `assets/planet/source/`, lalu jalankan `python3 tools/import_planet_asset_boards.py`.
- Runtime v0.9.0 tetap memakai 3 preset hingga clean tiles/props diekstrak dan diuji.

## Wajib di akhir SETIAP pekerjaan
1. Buat preview isi game tentang apa yang dikerjakan.
2. Buat prompt handoff (beserta ketentuan ini) dan push ke GitHub proyek.
3. Push seluruh pekerjaan ke GitHub proyek.
4. Selalu berikan link APK untuk tes manual:
   https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk
5. Sertakan zip proyek lengkap.
Jika salah satu tidak bisa dilakukan, katakan terus terang beserta alasannya.
