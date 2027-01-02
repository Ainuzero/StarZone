# Handoff: Star Zone HD-2D

## Keputusan pemilik (3 Jan 2027)
HD-2D sudah di `main` dan menjadi satu-satunya kamera permainan. Tombol 2D/HD dihapus. Kerjakan langsung di `main`.
Satu pengecualian: editor kapal masih tampak atas 2D (pemilihan perabot memakai koordinat 2D).
Catatan bagian di bawah yang menyebut branch `hd2d` adalah riwayat.

## Status
- Planet: tampilan desa dan interior rumah disukai pemilik. v3 (filter sinematik, pod roket, perabot rapi) menunggu umpan balik.
- v4 (belum diuji): interior pesawat memakai kamera HD-2D (`hd2d_ship.gd`). Editor kapal dan zoom lambung luar otomatis kembali ke 2D.
- Gameplay tidak diubah. Tabrakan pod masih tapak mendatar.

## File
`scripts/camera/`: `hd2d.gd` (autoload), `hd2d_view.gd` (dasar), `hd2d_cine.gd` (planet), `hd2d_ship.gd` (kapal).
Workflow: `.github/workflows/build-hd2d.yml`. Patch: https://github.com/Ainuzero/StarZone/compare/main...hd2d.patch

## Berikutnya
Uji di HP: pesawat (dinding, pintu, urutan gambar, AKSI, editor kapal, zoom). Jalankan workflow utama (tes game) sebelum merge ke main.

## Prompt lanjutan
Lanjutkan repo Ainuzero/StarZone branch hd2d. Baca HANDOFF-HD2D.md, HANDOFF.md, PROMPT-lanjutan.md. Riset, pelajari, kerjakan; bahasa Indonesia. Hanya ubah tampilan. Beri tipe variabel eksplisit di GDScript. Push ke hd2d, sebutkan yang belum diuji, perbarui handoff.

## v5 (belum diuji)
HD kapal tidak muncul saat game dibuka karena autoload memantau di _ready; dipindah ke _enter_tree. Kamera kapal disamakan dengan planet.

## v6 (belum diuji)
Badan kapal, kanopi moncong, dan nozzle 3D di hd2d_body.gd. Cek bentuk, posisi, dan apakah kanopi menutupi kokpit.

## v7 (belum diuji)
hd2d_ship3d.gd: ranjang/meja direbahkan, dinding dan pintu 3D, tombol berlabel HD v7.

## Zoom planet (belum diuji)
Diperbaiki 2 Jan: HD tidak lagi pindah ke 2D saat zoom jauh. Bidang tanah, kabut, dan jarak kamera membesar mengikuti
zoom (PULL_MAX di hd2d_view.gd). Interior kapal juga tetap HD; lambung luar ditampilkan di 3D. Editor kapal tetap 2D.
Belum diuji di HP, terutama performa saat jauh.

## Ranjang baru
Ranjang memakai BedModular3D lewat `scripts/camera/hd2d_bed.gd` (pesawat: spaceship, rumah: medieval). Belum diuji di HP.
