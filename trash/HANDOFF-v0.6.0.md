# Handoff Star Zone v0.6.0 — objek baru pesawat
Repo Ainuzero/StarZone, main. Basis cbf6d57 (v0.5.0). Godot 4.8, landscape 640x360.
## Selesai
- `tools/make_objects.py` (jalankan setelah make_parts.py): potong `assets/reference/sheets` ke `assets/ship/parts`.
- 38 perabot lama ditimpa; objek baru ada di palet Edit Pesawat.
- Aksi: peta bintang (pilih tujuan), konsol kemudi, pad deploy, pintu pesawat utama (baru pesan, pendaratan belum dibuat).
- Denah simpanan pindah ke layout_v3.json (denah editan lama tidak dipakai). Semua titik aksi terjangkau (cek Python).
## Belum
Belum diuji di Godot/HP. Putar 4 arah objek (sprite tampak samping/belakang tersimpan di lembar), animasi pintu rampa.
## Ketentuan kerja
1. Riset, pelajari, kerjakan; cek repo terbaru, jangan ulang dari nol. Bahasa Indonesia, ramah ponsel.
2. Ikuti PROMPT-lanjutan.md (LPC dan kredit, 4 arah, uji, sebutkan yang belum diuji, jangan tulis token).
3. Akhir kerja: preview, handoff, push (Termux), link APK
https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk, zip proyek lengkap, prompt artifact, ketentuan ini.
## Prompt artifact
Buat preview interaktif Star Zone v0.6.0 (Indonesia, ramah ponsel): denah dari assets/ship/parts/parts.json, ketuk objek untuk melihat nama dan aksinya.
