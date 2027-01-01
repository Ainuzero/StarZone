# Handoff Star Zone v1.2.0
Repo `Ainuzero/StarZone`, branch `main`. Godot 4.8, gl_compatibility, landscape 640x360.
Preview: `docs/preview_v1.2.0.png`. Detail sistem planet bola: `HANDOFF-v0.9.0.md`.
APK: https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk

## Selesai di v1.2.0
- Semua benda planet dipotong ulang dari 8 lembar di `assets/planet/source/` oleh `tools/import_biomes.py`
  (butuh Pillow, numpy, scipy). Daftar benda, ukuran, dan tabrakan ada di variabel `P`.
- Medan memakai kisi ganda (geser setengah ubin, mask 4 sudut): tepi melengkung, tekstur dari detail gambar asli,
  buih pantai, bantaran sungai, dinding tebing. Atlas `assets/env/pack/terrain_*.png`.
- Pohon dan semak bergoyang (`assets/shaders/sway.gdshader`), posisi acak, sebagian dicerminkan.
- Sub-bioma Rawa (planet hutan). Benda padang rumput, danau, pantai, rawa sudah dipakai.
- Jembatan melintang mengikuti arah sungai.

## Batasan
- Belum diuji di HP (terutama kelancaran: kini 9 lapisan medan).
- Air belum beranimasi; jembatan masih papan polos; dinding tebing hanya di sisi bawah.
- Belum dipakai: air terjun, mulut gua, rel, tangga, dermaga, sulur.

## Berikutnya
1. Perbaiki temuan uji HP. 2. Animasi air. 3. Gua. 4. Jembatan dan dermaga dari aset asli. 5. Cuaca dan makhluk.

## Ketentuan kerja
1. Riset, pelajari, kerjakan; cek repo terbaru, jangan ulang dari nol. Bahasa Indonesia, ramah ponsel.
2. Ikuti PROMPT-lanjutan.md (aset LPC dan kredit, 4 arah, uji, sebutkan yang belum diuji, jangan tulis token).
3. Akhir kerja: preview, handoff, push, link APK, zip proyek lengkap, prompt artifact, ketentuan ini.

## Prompt artifact
Buat preview interaktif Star Zone v1.2.0 (Indonesia, ramah ponsel, satu file HTML): peta pixel-art dari satu benih,
tepi medan melengkung (kisi ganda), bioma hutan/gurun/es, sungai berjembatan, pohon bergoyang, tombol arah dan zoom.
