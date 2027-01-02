# Handoff Star Zone v1.4.0
Repo `Ainuzero/StarZone`, branch `main`. Godot 4.8, gl_compatibility, landscape 640x360.
Preview: `docs/preview_v1.4.0.png` (dirender dari game di Linux).
APK: https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk

## Status push
Saat file ini ditulis, v1.3.0 dan v1.4.0 masih commit lokal berupa satu file `.patch` (di atas commit 20662c1).
Sebelum di-push, APK di atas belum berisi keduanya.

## Selesai di v1.4.0
- Tiap planet punya Desa, Kota, dan Kerajaan. Peluang di `CHANCE` (`planet_data.gd`), sekarang 100%.
- Lokasi acak tapi tetap per planet; jalan tanah dari pod, jalan batu di dalam; air dilewati jembatan.
- Tata letak: `scripts/planet/settlement_layout.gd`. Node: `settlement.gd` (muncul saat dekat, dibuang saat jauh).
- Warga dari `NpcGenerator` (dewasa): desa 6, kota 10, kerajaan 12; bisa diajak bicara dan memberi arah.
- Tombol ARAH (pilih tujuan), panah kuning, dan jarak di HUD.
- Aset: `tools/potong_asset1.py` (dari `source_archive/asset1.zip`) -> `assets/env/kota/`.
- Uji baru `tests/test_v14.gd`.

## Batasan
- Belum diuji di HP. Warga dibuat satu per frame; bisa terasa tersendat sesaat saat mendekati pemukiman.
- Bangunan belum bisa dimasuki. Gedung utuh diambil dari gambar mockup; potongan dinding/atap modular belum dipakai.
- Akademi dan istana memakai gambar gedung yang sama (istana lebih besar).
- Pemukiman belum ditandai di peta jauh/bola. Warga jalan acak, belum punya jadwal.
- Belum dipakai: interior sekolah (papan tulis, podium), fondasi 2.5D, sebagian besar variasi tembok.

## Berikutnya
1. Perbaiki temuan uji HP. 2. Interior bangunan. 3. Rakit rumah dari kit modular. 4. Misi/dagang warga. 5. Turunkan `CHANCE`.

## Ketentuan kerja
1. Riset, pelajari, kerjakan; cek repo terbaru, jangan ulang dari nol. Bahasa Indonesia, ramah ponsel.
2. Ikuti PROMPT-lanjutan.md (aset LPC dan kredit, 4 arah, uji, sebutkan yang belum diuji, jangan tulis token).
3. Akhir kerja: preview, handoff, push, link APK, zip proyek lengkap, prompt artifact, ketentuan ini.

## Prompt artifact
Buat preview interaktif Star Zone v1.4.0 (Indonesia, ramah ponsel, satu file HTML): peta planet pixel-art dari satu
benih dengan desa, kota, dan kerajaan di lokasi acak, jalan dari pod, tombol ARAH, warga yang bisa diajak bicara.
