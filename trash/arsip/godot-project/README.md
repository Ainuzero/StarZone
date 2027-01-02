# Star Zone — Godot 4.3 Project (Android Landscape)

Proyek Godot 4 untuk **Star Zone** (Fase 1: **MC Ryu** + **Apollo 01 Interior**).

## Cara Membuka
1. Buka **Godot 4.3+** (bisa di PC atau aplikasi **Godot Editor Android**).
2. Pilih **Import** → arahkan ke file `project.godot` di folder ini.
3. Tekan **Play (`F5`)** untuk menjalankan scene utama `scenes/Apollo01.tscn`.

## Yang Sudah Terpasang
- Konfigurasi layar **Android Landscape** (`1280×720`, `canvas_items`, filter tekstur `Nearest` agar pixel art tetap tajam).
- **MC Ryu** (`scenes/Player.tscn` + `scripts/player.gd`) memakai spritesheet `ryu-casual.png` & `ryu-eva.png` (rambut wolfcut hitam pendek + helm astronot kaca bening).
- **Touch HUD Android** (`scenes/TouchHUD.tscn` + `scripts/touch_hud.gd`): virtual joystick kiri, tombol **LARI** & **AKSI** kanan, bar status & kotak dialog.
- **Layout Apollo 01** (`scenes/Apollo01.tscn` + `scripts/apollo_01.gd`): struktur ruangan lengkap sesuai denah + pencahayaan radial `PointLight2D`.

## Langkah Berikutnya (Asset Pipeline)
Koleksi referensi lengkap berada di `../references/01`–`17`. Langkah berikutnya adalah membuat skrip pemotong otomatis (*slicer*) untuk mengubah lembar tileset & properti berlatar hitam tersebut menjadi PNG transparan `TileSet` + `Sprite2D` di Godot.
