# Prompt Handoff — Star Zone

Salin seluruh isi file ini ke coding agent.

---
Kamu melanjutkan game Android **Star Zone** (Godot 4.8, GDScript, renderer gl_compatibility, landscape 640x360).
Repo utama: `Ainuzero/StarZone`, branch `main` (keputusan pemilik). `Ainuzero/Star-Zone` tidak dipakai lagi.
Baca dulu: `GDD.md`, `PROJECT_CONTEXT.md`. `TUBUHAN.md` sudah usang di bagian status. Isi lama repo ada di `arsip/`.

## Kondisi sekarang (v0.2.0)
- Kapal Apollo 01: latar `assets/ship/apollo01_cutout.png` + bintang, pintu geser, kru/NPC, `scripts/ship/ship.gd`.
- Alur: pindai planet (Kokpit) → pakai EVA → Airlock → planet (`scripts/planet/`) → tambang/panen → Lander.
- Workshop (rakit sel energi), rak hidroponik, pantry, tidur ganti hari, tombol TAS dan LARI.
- Simpan: `user://save.json` (pemain) dan `user://crew.json` (kru, hari).
- Aset lingkungan sementara: `assets/env/` dari `tools/make_env_assets.py` (boleh diganti PNG ukuran sama).
- NPC: `scripts/npc/`; aset LPC lewat `tools/export_pixelforge.py`. Hanya NPC dewasa.
- Uji: `godot --headless --path . -s tests/test_npc.gd` dan `tests/test_game.gd`.
- APK: workflow `build-android.yml`; keystore debug dari secret `DEBUG_KEYSTORE_B64`.
  Link tetap: https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-debug.apk

## Tugas berikutnya (urut)
1. Perbaiki temuan uji HP: tabrakan, ukuran karakter, zoom, multitouch.
2. Sprite perabot terpisah agar Ryu bisa lewat di belakangnya (y-sort).
3. NPC: pathfinding antar ruangan, jadwal harian, efek peran kru.
4. Audio, misi, dan aset lingkungan yang lebih bagus.

## Aturan
- Konten build utama netral (aman untuk umum).
- Uji impor headless tanpa ERROR sebelum commit; commit kecil; push ke main; pastikan CI hijau.
- Jangan pernah menulis token atau kunci ke repo atau log.

## Ketentuan kerja dari pemilik proyek
1. Riset, pelajari, kerjakan. Jangan buat ulang dari nol. Balas dan buat antarmuka dalam bahasa Indonesia, nyaman di ponsel.
2. Art karakter dari Universal LPC (asli atau turunan); kredit dan lisensi wajib tampil. Jangan pakai aset game komersial atau karakter bermerek.
3. Sel 64x64; baris belakang, kiri, depan, kanan; jalan 9 frame, frame 0 diam. Gerakan baru harus 4 arah.
4. Jika aset tidak ada, buat sendiri dengan aset yang ada sebagai referensi.
5. Sebelum selesai jalankan uji, lihat hasil tiap arah, sebutkan yang belum diuji.
6. Di akhir: push ke GitHub, berikan link APK untuk tes manual, zip proyek lengkap, dan prompt lanjutan beserta ketentuan ini.
