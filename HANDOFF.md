# Handoff Star Zone v0.3.0 — Apollo 01 Interior Redesign

## Repo / branch
github.com/Ainuzero/Starzone — branch `main` (canonical `Ainuzero/StarZone`)

## Engine
Godot 4.8, GDScript, gl_compatibility, landscape 640×360

## Apa yang dikerjakan (v0.3.0)
- **Redesign interior Apollo 01**: 4 ruang atas + 4 ruang bawah, urut kanan → kiri (dari kokpit menuju mesin).
  - Batas atas (kiri→kanan): Meeting Table, Pantry, Kamar Ryu (MC + kamar mandi), Kamar Kru (2 ranjang + kamar mandi)
  - Bawah (kiri→kanan): Deploy Pad, Produksi (kebun/herb/bioreaktor), Gudang & Workshop, Medis (body-scan pod)
  - Tidak ada label teks di dalam ruangan (sesuai spesifikasi).
  - Partisi kaca/logam halus, lantai tegel basah (wet-tile), threshold pintu, bayangan ambient occlusion subtil.
- **ship.gd**: WALK/BLOCK/SPOTS/DOORS/LIGHTS diupdate ke denah baru. SPOTS cocok dengan `main.gd` match case.
- **main.gd**: mapping interaksi ruang baru (Kamar Kru, Kamar Ryu, Ruang Rapat, Deploy Pad, Medis, dll.).
- **UI/UX/HUD**: MobileHUD baru dengan joystick teal/cyan, tombol chunky (AKSI, TAS, LARI), panel status HP/O2/Energy, safe-area handling, multitouch.
- **CI**: workflow `.github/workflows/build-android.yml` → APK bernama `StarZone-test.apk`, Godot 4.8 template, release "Latest Test APK".

## Status CI
Run: https://github.com/Ainuzero/StarZone/actions/runs/52791737212
APK target: `build/StarZone-test.apk` → GitHub Release `latest`

## Tes yang belum bisa dijalankan di sini
- Godot CLI tidak bisa dijalankan di perangkat Android ini (TLS segment underaligned). Build & uji APK dilakukan melalui GitHub Actions.
- APK jadi akan di-download manual dari release `latest`, lalu di-install & uji di HP.

## File
- Zip proyek lengkap: sertakan bersama handoff ini.
- Preview: lihat render denah baru (layout) di lampiran.

## Wajib akhir pekerjaan
1. Preview isi game ✅
2. Prompt handoff (file ini) ✅
3. Push ke GitHub main ✅ (force)
4. Link APK untuk tes manual: dari release `latest` setelah CI hijau
5. Zip proyek lengkap ✅

Tanggal: 30 Des 2026
