# Handoff Star Zone v1.3.0
Repo `Ainuzero/StarZone`, branch `main`. Godot 4.8, gl_compatibility, landscape 640x360.
Preview: `docs/preview_v1.3.0.png` (tangkapan layar dari game, dirender di Linux).
APK: https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk

## Status push
Saat file ini ditulis, v1.3.0 masih commit lokal berupa file `.patch` (GitHub Claude belum tersambung).
Sebelum di-push, APK di atas belum berisi v1.3.0.

## Selesai di v1.3.0 (di atas v1.2.0)
- Jalan kuno dari pod ke 8 reruntuhan (`road` di `planet_data.gd`, baris atlas 13 dari `tools/import_biomes.py`).
- Mulut tambang + rel gerobak di kaki tebing; dermaga + perahu di tepi air (hiasan); ikan, capung, riak.
- Peti di samping reruntuhan: sekali ambil, Makanan +2.
- Benda tambahan: `tools/potong_tambahan.py` -> `assets/env/extra/` (sumber `assets/planet/source/`).
- Uji baru `tests/test_v13.gd`.

## Batasan
- Belum diuji di HP (kelancaran: 10 lapisan medan).
- Jalan putus di air dan tebing (tidak membuat jembatan sendiri).
- Tambang belum bisa dimasuki; dermaga tidak bisa diinjak.
- Belum dipakai: air terjun, tangga, sulur, bangku, kursi dorong. Air belum beranimasi.

## Berikutnya
1. Perbaiki temuan uji HP. 2. Gua di balik mulut tambang. 3. Animasi air. 4. Jembatan dari aset asli. 5. Cuaca dan makhluk.

## Ketentuan kerja
1. Riset, pelajari, kerjakan; cek repo terbaru, jangan ulang dari nol. Bahasa Indonesia, ramah ponsel.
2. Ikuti PROMPT-lanjutan.md (aset LPC dan kredit, 4 arah, uji, sebutkan yang belum diuji, jangan tulis token).
3. Akhir kerja: preview, handoff, push, link APK, zip proyek lengkap, prompt artifact, ketentuan ini.

## Prompt artifact
Buat preview interaktif Star Zone v1.3.0 (Indonesia, ramah ponsel, satu file HTML): peta pixel-art dari satu benih,
jalan kuno menuju reruntuhan, peti, tambang di kaki tebing, dermaga di tepi air, tombol arah dan zoom.
