# Handoff Star Zone v1.8.4

Repo: Ainuzero/StarZone, branch main. Godot 4.8, gl_compatibility, landscape 640x360.
Basis: v1.8.3. APK otomatis dari CI: https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk

## Perbaikan di v1.8.4
- Framing kamera ala 3/4 di planet: `scripts/camera/zoom_camera.gd`, konstanta `TILT_Y = 26.0`
  (kamera bergeser ke bawah pemain, hanya saat `free`). Proyeksi tetap 2D ortografis.
- Ini BUKAN proyeksi 3/4 sungguhan. Sprite tidak diperas atau diputar, karena itu merusak pixel art
  dan posisi tabrakan. Gaya Octopath butuh sprite yang digambar dengan sudut pandang miring.

## Belum dikerjakan
- Bayangan (rencana: bayangan bulat di bawah rumah dan benda).
- Lampu obor dan lampu jalan (rencana: `PointLight2D` di grup `warm_light`).
- Parallax dengan aset pixel art asli.

## Belum diuji
- Nilai `TILT_Y` perlu disetel di HP. Bisa dinaikkan atau diturunkan.
- Hasil CI untuk commit terbaru belum diperiksa.
- Sinar cahaya (v1.8.3) dan kabut (v1.8.2) belum diuji di HP.

## Ketentuan kerja
1. Riset, pelajari, kerjakan; jangan ulang dari nol. Bahasa Indonesia, ramah ponsel.
2. Ikuti PROMPT-lanjutan.md (LPC dan kredit, 4 arah, uji, sebut yang belum diuji, jangan tulis token ke repo).
3. Akhir kerja: preview, handoff, push, link APK, zip proyek lengkap, prompt artifact.
