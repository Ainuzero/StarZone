# Handoff Star Zone v0.8.0
Repo Ainuzero/StarZone, main. Basis a9c9dc2 (v0.7.0). Godot 4.8, landscape 640x360.
## Status
BELUM di-push dan BELUM dijalankan di Godot/HP. Pasang dengan `tools/kirim_v08.sh` (Termux), lalu cek CI.
Konektor GitHub Claude hanya bisa membaca (403 saat membuat branch).
## Isi
- Editor: `joystick_pad.gd`, magnet (tepi/tengah benda, pintu ke dinding, grid 16), Putar = 4 arah atau balik. Layout: [nama,x,y,balik?].
- Semesta: `scripts/space/universe.gd` (5 supergugus, 15-30 gugus, 10-25 bintang, 3-7 planet; benih `useed`, lokasi `loc`).
- Peta `galaxy_map.gd`, sinematik `flight.gd`, visual `body.gd` + `space_body.gdshader`.
- Aset planet dari contoh pemilik: `assets/space/`, `assets/env/` (hiasan `deco_*`).
- `tools/patch_v08.sh` mengubah main.gd, surface.gd, workflow. Uji baru `tests/test_v08.gd`.
## Belum ada
Tile sungai/jalan/danau dari contoh (autotile), awan/badai/salju per bioma, ikon pesawat mini di peta.
## Ketentuan kerja
1. Riset, pelajari, kerjakan; cek repo terbaru, jangan ulang dari nol. Bahasa Indonesia, ramah ponsel.
2. Ikuti PROMPT-lanjutan.md (LPC dan kredit, 4 arah, uji, sebutkan yang belum diuji, jangan tulis token).
3. Akhir kerja: preview, handoff, push, link APK
https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk, zip proyek lengkap, prompt artifact, ketentuan ini.
## Prompt artifact
Buat preview interaktif peta semesta Star Zone v0.8.0 (Indonesia, ramah ponsel): 4 tingkat acak dari satu benih, kartu pop up, konfirmasi, animasi terbang.
