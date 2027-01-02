# Handoff Star Zone v1.8.0 — HD-2.5D + rumah ala Pokemon

Repo: Ainuzero/StarZone — main. Engine Godot 4.8.
Basis: v1.7.0 (perumahan abad pertengahan).

## Selesai di v1.8.0

### 1. Konfirmasi masuk rumah + interior gelap (ala Pokemon)
`scripts/medieval_housing/medieval_house.gd`
- `use("masuk")` → `ask_enter()`: kotak dialog **"Pintu Rumah — Masuk ke dalam rumah?"**
  dengan pilihan **Masuk / Batal**.
- `use("keluar")` → `ask_leave()`: konfirmasi **Keluar / Batal**.
- Setelah memilih Masuk: pemain berpindah ke interior, dan **layar di luar ruangan
  menjadi gelap** (`_set_dark(true)`, ColorRect hitam dengan alpha 0.72 di CanvasLayer
  bersama `HouseDarkVignette`). Saat keluar, gelap memudar.
- Dialog dicari otomatis lewat `_dialog()` (find_child "Dialog" atau anak scene yang
  punya `open`/`is_open`).

### 2. HD-2.5D (semua tetap 2D)
- `scripts/planet/hd25d.gd` (baru): CanvasModulate siang/malam (siklus waktu),
  kabut atmosfer (`assets/shaders/hd25d_fog.gdshader`), partikel debu melayang,
  dan pengaturan kekuatan lampu hangat.
- `scripts/planet/settlement.gd`: tiap rumah mendapat **PointLight2D hangat**
  (kuning, grup `warm_light`) yang menguat saat malam.
- `scripts/camera/zoom_camera.gd`: framing sinematik — kamera **memimpin arah gerak**
  (lead 26 px) selain smoothing yang sudah ada.
- `scripts/planet/surface.gd`: lapisan **parallax** bukit jauh (`Parallax2D`,
  scroll_scale 0.35/0.22) + penyambungan modul HD-2.5D.

## Belum diuji
- Uji di HP (kamera lead, kecepatan siklus hari, kinerja partikel + kabut).
- Kekuatan cahaya malam/lampu hangat mungkin perlu disetel lebih terang/gelap.
- Parallax bukit memakai polygon sederhana (bukan aset pixel art asli) — bisa
  diganti dengan lembar parallax buatan sendiri.
- Ambience occlusion-style shading belum digambar khusus (baru kabut + vignette
  dari shader post yang sudah ada).

## Ketentuan kerja
1. Riset, pelajari, kerjakan; jangan ulang dari nol. Bahasa Indonesia, ramah ponsel.
2. Ikuti PROMPT-lanjutan.md (LPC dan kredit, 4 arah, uji, sebut yang belum diuji,
   jangan tulis token ke repo).
3. Akhir kerja: preview, handoff, push, link APK
   https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk,
   zip proyek lengkap, prompt artifact.

Tanggal: 1 Jan 2027
