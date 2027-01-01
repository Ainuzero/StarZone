# Handoff Star Zone v1.1.0
Repo `Ainuzero/StarZone`, branch `main`. Godot 4.8, gl_compatibility, landscape 640x360.
Preview: `docs/preview_v1.1.0.png`. Detail sistem planet bola: `HANDOFF-v0.9.0.md`.
APK: https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk

## Selesai di v1.1.0
- 4 lembar bioma pemilik ada di `assets/reference/biome/`; dipotong oleh `tools/import_biomes.py`
  (ubah kotak/ukuran di sana, lalu jalankan ulang) ke `assets/env/pack/`.
- Benda baru per bioma (`SCATTER` di `planet_data.gd`), atlas ubin dan lapisan tepi (air, tebing, rumbai rumput).
- Sub-bioma baru: Rimba Lebat; sungai dengan jembatan papan (hutan dan es); pilar sebagai reruntuhan gurun.

## Dari v1.0.0 (agen lain)
- Arah kamera: `docs/planet-camera-art-direction.md`. Katalog 8 lembar: `assets/planet/`.
- Lembar padang rumput, danau, pantai, rawa (`assets/planet/source/1128508, 1128509, 1128518, 1128519`) BELUM dipasang.

## Batasan
- Belum diuji di HP. Tepi air/tebing masih bertangga (belum ada sudut dalam/luar), sisi tebing samar.
- Belum dipakai: air terjun, mulut gua, rel dan gerobak, tangga, kursi/gerobak dorong, sulur, ikan/percikan.

## Berikutnya
1. Perbaiki temuan uji HP. 2. Sudut autotile. 3. Gua (mulut gua dari lembar tebing). 4. Pasang 4 bioma sisanya. 5. Cuaca dan makhluk.

## Ketentuan kerja
1. Riset, pelajari, kerjakan; cek repo terbaru, jangan ulang dari nol. Bahasa Indonesia, ramah ponsel.
2. Ikuti PROMPT-lanjutan.md (aset LPC dan kredit, 4 arah, uji, sebutkan yang belum diuji, jangan tulis token).
3. Akhir kerja: preview, handoff, push, link APK, zip proyek lengkap, prompt artifact, ketentuan ini.

## Prompt artifact
Buat preview interaktif Star Zone v1.1.0 (Indonesia, ramah ponsel, satu file HTML): jelajah peta ubin pixel-art
dari satu benih dengan bioma hutan, gurun, es; sungai berjembatan, tebing, rimba; tombol arah dan zoom.
