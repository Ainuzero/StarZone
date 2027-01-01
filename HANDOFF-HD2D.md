# Handoff: Star Zone HD-2D (branch `hd2d`)

## Status
- v2 sudah diuji pemilik di HP: tampilan desa dan interior disukai.
- v3 (belum diuji): latar pohon/langit dihapus, filter sinematik, pod berdiri seperti roket, perabot dirapikan (data/houses.json, sekat dihapus), benda luar disembunyikan saat di dalam rumah.
- Gameplay tidak diubah. Tabrakan pod masih memakai tapak mendatar lama.

## File
`scripts/camera/hd2d.gd` (autoload), `hd2d_view.gd` (dasar), `hd2d_cine.gd` (revisi v3, menimpa fungsi dasar; yang dipakai).
Workflow: `.github/workflows/build-hd2d.yml`. Patch: https://github.com/Ainuzero/StarZone/compare/main...hd2d.patch

## Berikutnya
Uji v3 di HP (tepi jauh tanah, pod, tata letak tiap lantai, tangga, kelancaran). Jalankan juga workflow utama untuk tes game sebelum merge ke main.

## Prompt lanjutan
Lanjutkan repo Ainuzero/StarZone branch hd2d. Baca HANDOFF-HD2D.md, HANDOFF.md, PROMPT-lanjutan.md. Riset, pelajari, kerjakan; bahasa Indonesia. Hanya ubah tampilan. Beri tipe variabel eksplisit di GDScript. Push ke hd2d, sebutkan yang belum diuji, perbarui handoff.
