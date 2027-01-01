# Handoff Star Zone v0.4.0 — Pesawat bongkar pasang (31 Des 2026)
Repo Ainuzero/StarZone, main. Basis 95a97c0. Godot 4.8, landscape 640x360.
## Selesai
- Rangka `apollo01_shell.png` (lantai putih) + potongan `assets/ship/parts` (parts.json), dibuat oleh `tools/make_parts.py`.
- Aksi menempel pada objek. Menu EDIT PESAWAT (`scripts/ui/ship_editor.gd`): pilih, seret, pasang, hapus, bongkar semua, denah awal. Tersimpan di user://layout.json.
- test_game, test_npc, test_v03 lulus (Godot 4.8 headless).
## Belum
Uji di HP; putar 4 arah; tolak tumpang tindih; ukuran dinding bebas; HUD baru sesuai sheet_ui.jpg; rapikan sprite mesin.
## Ketentuan kerja
Riset, pelajari, kerjakan. Lihat PROMPT-lanjutan.md. Di akhir: preview, handoff, push (lewat Termux), link APK
https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk, zip proyek lengkap, prompt artifact, dan ketentuan ini.
## Prompt artifact
Buat preview interaktif Star Zone v0.4.0 (Indonesia, ramah ponsel): pesawat Apollo 01 dari assets/ship/parts/parts.json, bisa seret, hapus, bongkar semua, dan kembali ke denah awal.

## v0.4.1 — set dinding dan pintu
- `tools/make_walls.py` -> `assets/ship/walls/{lobi,tidur,mandi,mesin}`: dinding datar/tegak, tiang, kusen, pintu geser/besar/kecil (4 bingkai buka). Preview `docs/preview-dinding.png`.
- Belum dipasang ke game (menunggu persetujuan tampilan).

## v0.4.2 — dinding dan pintu baru terpasang
- Denah awal memakai tembok, kusen, dan pintu animasi dari assets/ship/walls. Denah simpanan pindah ke user://layout_v2.json.
- 3 tes lulus di Godot 4.8. Belum diuji di HP.
