# Handoff Star Zone v1.3.0

Repo `Ainuzero/StarZone`, branch `main`. Godot 4.8, gl_compatibility, landscape 640x360.
Preview: `docs/preview_v1.3.0.png` (komposit dari atlas dan benda asli, bukan tangkapan layar di HP).
Detail sistem planet bola: `HANDOFF-v0.9.0.md`.
APK: https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk

## Selesai di v1.3.0 — aset planet dari 8 lembar sumber
- v1.1.0 dan v1.2.0 sudah memasang sebagian besar benda dan medan dari `assets/planet/source/`.
  v1.3.0 menambah sisa benda yang belum dipakai, semuanya dipotong ulang oleh `tools/import_biomes.py`
  (butuh Pillow, numpy, scipy; satu kali jalan sekitar 40 detik).
- Benda baru di `assets/env/pack/`:
  - `gua.png` — mulut gua berbingkai kayu (lembar tebing). Muncul sebagai penanda `GUA` di kaki tebing
    dekat pod (2 per planet, `caves()` di `planet_data.gd`). Bisa dijelajahi sekali: Kristal +3, makanan +1
    (`explore_cave()` di `surface.gd`, tersimpan di `GameState.data.caves`).
  - `tangga.png` — tangga batu (lembar tebing). Hiasan di ubin Tinggi (hutan, gurun, es).
  - `rel.png` — rel dan gerobak tambang (lembar tebing). Hiasan langka di Tanah dan Tinggi (gurun, hutan).
  - `sulur.png` — sulur gantung (lembar rimba). Decal di ubin Rimba hutan.
  - `dermaga.png` — dermaga kayu (lembar danau). Hiasan di Pantai hutan, tabrakan 24 px.
  - `perahu.png` — perahu dayung (lembar danau). Decal di air hutan.
- Papan jembatan di atlas medan kini diambil dari jembatan kayu asli (lembar sungai, potongan 11),
  bukan warna rata.
- Air beranimasi: `assets/shaders/water.gdshader` dipasang di lapisan laut dalam dan air
  (`chunk_streamer.gd`). Pita cahaya bergerak pelan; tidak mengubah tabrakan.

## Cara ubah
- Kotak dan ukuran benda ada di `P` (dan `extras()`) di `tools/import_biomes.py`; jalankan ulang skrip itu.
- Peluang sebaran benda ada di `SCATTER` di `scripts/planet/planet_data.gd`.
- Warna/kecepatan riak air ada di seragam `strength` dan `speed` shader air.

## Uji
- Godot 4.8 headless: impor bersih, `tests/test_v13.gd`, `test_v09.gd`, `test_v08.gd`, `test_game.gd`, `test_v03.gd`
  semua lulus (`HASIL gagal=0`). `test_v13.gd` memeriksa: aset baru ada, daftar benda memuatnya,
  gua deterministik dan di kaki tebing, aturan sebaran baru, papan jembatan bertekstur, gua terpasang,
  hadiah gua hanya sekali.
- Lingkungan uji tidak punya fontconfig dan tidak punya layar, jadi tangkapan layar dan uji main di HP belum dilakukan.

## Batasan
- Belum diuji di HP. Air beranimasi belum dilihat langsung di layar (hanya lolos impor dan uji).
- Gulungan air terjun dari lembar sungai belum dipasang (tepinya menyatu dengan peta contoh, sulit dipotong bersih).
- Tangga, rel, dermaga hanya hiasan; belum bisa dinaiki atau dijalankan.
- Mulut gua dipotong persegi mengikuti bingkai kayu, jadi sudutnya kotak.
- Gerobak tambang belum bergerak; belum ada cuaca dan makhluk.

## Berikutnya
1. Perbaiki temuan uji HP. 2. Air terjun dan mercusuar. 3. Tangga/dermaga yang bisa dilewati. 4. Cuaca, awan, dan makhluk.

## Ketentuan kerja
1. Riset, pelajari, kerjakan; cek repo terbaru, jangan ulang dari nol. Bahasa Indonesia, ramah ponsel.
2. Ikuti PROMPT-lanjutan.md (aset LPC dan kredit, 4 arah, uji, sebutkan yang belum diuji, jangan tulis token).
3. Akhir kerja: preview, handoff, push, link APK, zip proyek lengkap, prompt artifact, ketentuan ini.

## Prompt artifact
Buat preview interaktif Star Zone v1.3.0 (Indonesia, ramah ponsel, satu file HTML): peta ubin pixel-art dari satu benih
dengan bioma hutan/gurun/es, air beranimasi, jembatan papan kayu, gua di kaki tebing yang bisa diklik, tangga, rel gerobak,
sulur, dermaga dan perahu, tombol arah dan zoom.
