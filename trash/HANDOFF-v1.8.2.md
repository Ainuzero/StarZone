# Handoff Star Zone v1.8.2

Repo: Ainuzero/StarZone, branch main. Godot 4.8, gl_compatibility, landscape 640x360.
Basis: v1.8.1. APK otomatis dari CI: https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk

## Perbaikan di v1.8.2
- Kabut HD-2.5D memakai `SCREEN_UV`, bukan `UV`. Pada ColorRect, `UV` tidak memberi koordinat layar,
  sehingga noise dan gradasi kedalaman kabut tidak bekerja. (`assets/shaders/hd25d_fog.gdshader`)
- Konfirmasi masuk rumah (v1.8.1): dialog pemukiman diteruskan ke rumah.
- `ShipInteractable` sudah terverifikasi di `scripts/ship/interactable.gd`.

## Status HD-2.5D terhadap permintaan awal
- Sudah ada: kamera mengikuti dengan smoothing dan memimpin arah gerak; siklus siang-malam; kabut; partikel debu;
  lampu hangat di rumah pemukiman; parallax bukit (polygon sederhana).
- Belum ada: kamera 3/4 top-down (masih ortografis 2D); bayangan realistis; ambient occlusion; sinar cahaya;
  lampu obor/lampu jalan selain rumah; parallax dengan aset pixel art asli; kabut dan cahaya di dalam rumah.

## Belum diuji
- CI menjalankan uji impor dan uji game, lalu ekspor APK. Status hasil CI per commit belum saya lihat langsung.
- Uji di HP: dialog Masuk/Batal, layar gelap di dalam rumah, kabut terlihat bergerak, performa partikel.
- Kekuatan cahaya malam dan kecepatan siklus hari belum disetel.

## Berikutnya
1. Cek hasil CI untuk commit terbaru dan log error pertama.
2. Tambah lampu obor dan lampu jalan (grup `warm_light`).
3. Bayangan sederhana dan ambient occlusion.
4. Kamera 3/4 top-down, hanya setelah keputusan desain.

## Ketentuan kerja
1. Riset, pelajari, kerjakan; jangan ulang dari nol. Bahasa Indonesia, ramah ponsel.
2. Ikuti PROMPT-lanjutan.md (LPC dan kredit, 4 arah, uji, sebut yang belum diuji, jangan tulis token ke repo).
3. Akhir kerja: preview, handoff, push, link APK, zip proyek lengkap, prompt artifact.

## Prompt untuk akun lain
Lanjutkan game Android Star Zone (Godot 4.8) di repo Ainuzero/StarZone, branch main.
Baca HANDOFF-v1.8.2.md, PROJECT_CONTEXT.md, PROMPT-lanjutan.md. Mulai dari bagian "Belum diuji" dan "Berikutnya".
Jangan menulis token atau kunci ke repo.
