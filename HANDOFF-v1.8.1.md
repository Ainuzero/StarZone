# Handoff Star Zone v1.8.1

Repo: Ainuzero/StarZone, branch main. Godot 4.8, gl_compatibility, landscape 640x360.
Basis: v1.8.0 (HD-2.5D + rumah ala Pokemon).

## Perbaikan di v1.8.1
- Konfirmasi "Masuk ke dalam rumah?" sebelumnya bisa terlewati, karena kotak dialog
  tidak ditemukan dan pemain langsung masuk. Sekarang dialog pemukiman diteruskan ke rumah:
  - `scripts/planet/settlement.gd`: `m.dialog = dialog` di `_place()`.
  - `scripts/medieval_housing/medieval_house.gd`: variabel `dialog`, dicek pertama di `_dialog()`.

## Belum diuji
- Belum dijalankan di Godot. Perlu uji impor headless tanpa ERROR.
- Uji di HP: dialog Masuk/Batal muncul, Batal tidak memindahkan pemain, layar gelap saat di dalam.
- `ShipInteractable` (properti `highlighted`, sinyal `used`) belum terverifikasi lokasi filenya.
- Dari v1.8.0: kamera lead, kecepatan siklus hari, performa kabut dan partikel, kekuatan cahaya malam,
  parallax bukit (polygon sederhana), occlusion shading belum digambar.

## Berikutnya
1. Uji impor headless dan uji di HP. 2. Setel cahaya malam. 3. Ganti parallax dengan aset asli.

## Ketentuan kerja
1. Riset, pelajari, kerjakan; jangan ulang dari nol. Bahasa Indonesia, ramah ponsel.
2. Ikuti PROMPT-lanjutan.md (LPC dan kredit, 4 arah, uji, sebut yang belum diuji, jangan tulis token ke repo).
3. Akhir kerja: preview, handoff, push, link APK
   https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk,
   zip proyek lengkap, prompt artifact.

## Prompt untuk akun lain
Lanjutkan game Android Star Zone (Godot 4.8) di repo Ainuzero/StarZone, branch main.
Baca HANDOFF-v1.8.1.md, PROJECT_CONTEXT.md, PROMPT-lanjutan.md. Kerjakan bagian "Belum diuji" lebih dulu:
jalankan uji impor headless, perbaiki error, lalu uji dialog masuk rumah dan layar gelap.
Jangan menulis token atau kunci ke repo.
