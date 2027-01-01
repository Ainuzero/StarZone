# Aset Lampiran (dikirim pemilik ide)

Folder ini berisi aset lingkungan yang dikirim sebagai gambar referensi, diturunkan
menjadi paket siap pakai. Semua tile **32×32**, semua objek **4 arah**
(depan → kanan → belakang → kiri).

## tilesets/apollo/tileset_atlas_32.png
- Atlas 1024×960 = 32 kolom × 30 baris sel, tiap sel 32×32 (total 960 tile).
- Asal: gambar tileset 9 ruangan (lorong, kokpit, mesin, kamar tidur, kamar mandi,
  ruang santai, pantry, penyimpanan, meeting).
- **Catatan:** sumber JPEG → tepi tile sedikit tidak presisi. Direkomendasikan sebagai
  pola, lalu ditarik ulang (re-draw) saat dipakai untuk tilemap nyata.

## assets/objects/*_4dir.png (9 objek)
sofa, chair_a, chair_b, table_coffee, table_dining, tv, suit_rack, dispenser, prop_small.

## assets/tilesets/apollo/*.jpg (ilustrasi ruang)
cockpit_room, engine_room, deck_view, bridge_view, ship_plan.
Ini ilustrasi skala besar untuk **latar/concept**, bukan tilemap.

## assets/preview/
README + (bila ada) gambar pratinjau karakter.

## Karakter
Semua karakter (termasuk Ryu) dihasilkan lewat **PixelForge** (Universal LPC, 64×64/
frame, baris: belakang/kiri/depan/kanan). Konversi ke 48×48 untuk engine perlu koreksi
batas bodi — lihat `assets/sprites/characters/RYU_ANIM_SPEC.md` yang sudah ada di repo.
