# Prompt Handoff — Star Zone v0.3.0

Salin seluruh isi file ini ke coding agent.

---
Kamu melanjutkan game Android **Star Zone** (Godot 4.8, GDScript, gl_compatibility, landscape 640x360).
Repo: `Ainuzero/StarZone`, branch `main`. `Ainuzero/Star-Zone` tidak dipakai lagi.
Baca dulu: `GDD.md`, `PROJECT_CONTEXT.md`, file ini.

## Status v0.3.0 — PENTING
Kode v0.3.0 ditulis tanpa Godot dan tanpa jaringan: BELUM diimpor, BELUM diuji, BELUM di-push oleh agent.
Langkah pertama: pastikan sudah ada di `main` (skrip `tools/kirim_ke_github.sh`), lalu cek CI
(import tanpa ERROR, `tests/test_npc.gd`, `test_game.gd`, `test_v03.gd`, export APK) dan perbaiki bila gagal.

## Yang ditambahkan di v0.3.0
- Zoom: `scripts/camera/zoom_camera.gd` (cubit, +/−, LIHAT, roda mouse). Kapal: normal → seluruh ruangan → kulit luar.
  Planet: zoom out memunculkan awan dan atmosfer (`scripts/planet/sky.gd`); mendarat diawali turun dari jauh.
- Kebun dipindah dari kokpit ke ruang sendiri (menggantikan kamar kru kosong di deretan bawah).
- Lemari di kamar Ryu: `scripts/ui/wardrobe.gd`, `scripts/player/look.gd`, aksesori `assets/wardrobe/`.
- Rakit pod: `scripts/pod/pod.gd`, `scripts/ui/pod_builder.gd`, potongan `assets/pod/` (dari `assets/reference/modular_builder.jpg`).
  Dibuka lewat pod di planet atau Airlock.
- Aset turunan dibuat ulang dengan `python3 tools/make_v03_assets.py` (dari root; butuh Pillow, numpy, scipy).
- Simpan: `user://save.json` kini berisi `look` dan `pod`.

## Perlu dicek di HP
Cubit sambil memegang joystick; tombol saat multitouch; kelancaran saat mengganti pakaian kustom;
ukuran panel Lemari/Rakit Pod; area tabrak pod; transisi kulit kapal dan awan.

## Tugas berikutnya (urut)
1. Hasil uji HP v0.3.0, lalu sisa temuan lama: tabrakan, ukuran karakter.
2. Sprite perabot terpisah agar Ryu bisa lewat di belakangnya (y-sort).
3. Kamar tidur kru pengganti; NPC: pathfinding antar ruangan, jadwal harian, efek peran.
4. Audio, misi, aset lingkungan lebih bagus.

## Aturan
- Konten build utama netral (aman untuk umum). Hanya NPC dewasa.
- Uji impor headless tanpa ERROR sebelum commit; commit kecil; push ke main; CI hijau.
- Jangan pernah menulis token atau kunci ke repo atau log.

## Ketentuan kerja dari pemilik proyek
1. Riset, pelajari, kerjakan. Jangan buat ulang dari nol. Balas dan buat antarmuka dalam bahasa Indonesia, nyaman di ponsel.
2. Art karakter dari Universal LPC (asli atau turunan); kredit dan lisensi wajib tampil. Jangan pakai aset game komersial atau karakter bermerek.
3. Sel 64x64; baris belakang, kiri, depan, kanan; jalan 9 frame, frame 0 diam. Gerakan baru harus 4 arah.
4. Jika aset tidak ada, buat sendiri dengan aset yang ada sebagai referensi.
5. Sebelum selesai jalankan uji, lihat hasil tiap arah, sebutkan yang belum diuji.

## Wajib di akhir SETIAP pekerjaan (sekarang dan seterusnya)
1. Buat preview isi game tentang apa yang dikerjakan.
2. Buat prompt handoff (beserta ketentuan ini) dan push ke GitHub proyek.
3. Push seluruh pekerjaan ke GitHub proyek.
4. Selalu berikan link APK untuk tes manual:
   https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-debug.apk
5. Sertakan zip proyek lengkap.
Jika salah satu tidak bisa dilakukan, katakan terus terang beserta alasannya.
