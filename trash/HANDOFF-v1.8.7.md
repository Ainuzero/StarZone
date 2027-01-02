# Handoff Star Zone v1.8.7 — ranjang baru

## Selesai
- Paket `assets/furniture/bed_3d_pack/` (10 model, 6 sisi) dan `scripts/furniture/bed_modular_3d.gd`.
- `tools/make_beds.py` merakit sprite 2D: pesawat = spaceship (Ranjang Ryu dan kru, 4 arah), rumah desa = medieval,
  `house.gd` (akademi/istana) = luxury. Ukuran gambar dan tabrakan tidak berubah (kasur.png 58 -> 66 px).
- Jalankan ulang `make_beds.py` setelah `make_parts.py`, `make_medieval_housing.py`, atau `make_house_parts.py`.
- Branch `hd2d`: ranjang 3D (`scripts/camera/hd2d_bed.gd`).

## Belum
- 7 model lain belum dipakai. Tidur/selimut dan pengali pemulihan dari skrip paket belum disambungkan ke gameplay.
- Temuan di main (bukan dari perubahan ini): di dalam rumah, kamera memotong bagian atas ruangan dan lapisan gelap
  menutupi HUD juga (`medieval_house.gd` CanvasLayer 3).
- Belum diuji di HP.
