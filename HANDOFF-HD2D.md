# Handoff: Star Zone HD-2D (branch `hd2d`)

## Status
- Ditulis tanpa Godot: BELUM pernah dijalankan, dikompilasi, atau diuji.
- Hanya permukaan planet. Interior kapal tetap 2D.
- Gameplay tidak diubah. File baru: `scripts/camera/hd2d.gd` (autoload), `scripts/camera/hd2d_view.gd`. Diubah: `project.godot` (1 baris autoload).
- Patch: https://github.com/Ainuzero/StarZone/compare/main...hd2d.patch

## Isi
Kamera perspektif 35 derajat (FOV 32), tanah dari SubViewport 2D, sprite tegak, rumah modular 3D, bangunan gambar diberi tebal, cahaya hangat, glow, kabut, tilt-shift, vignette, bukit parallax, tombol 2D/HD.

## Berikutnya
1. Jalankan workflow "Star Zone Android Test APK" manual pada branch `hd2d` (tidak mengubah rilis latest).
2. Perbaiki error impor bila ada, lalu uji APK di HP: kelancaran, posisi sprite, urutan gambar, pintu dan interior rumah, zoom, tombol AKSI.
3. Cocokkan dengan gambar contoh (alun-alun, air mancur): PITCH, DIST, warna, blur.
4. Belum ada: menara berbentuk prisma, bayangan karakter, highlight benda interaktif, pengaturan kualitas terpisah, interior kapal.

## Ketentuan kerja
Riset, pelajari, kerjakan. Bahasa Indonesia, ramah HP. Ikuti PROMPT-lanjutan.md. Jangan push ke main sebelum diuji. Sebutkan yang belum diuji. Jangan tulis token.

## Prompt lanjutan (salin)
Lanjutkan repo Ainuzero/StarZone, branch hd2d. Baca HANDOFF-HD2D.md, HANDOFF.md, dan PROMPT-lanjutan.md. Pastikan read dan push bisa. Cek hasil workflow atau error yang saya kirim, perbaiki, push ke hd2d, lalu perbarui handoff ini. Hanya tampilan yang boleh diubah (kamera, filter, pencahayaan, parallax, bangunan); targetnya gaya HD-2D seperti gambar contoh yang saya lampirkan.
