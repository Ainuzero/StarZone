# Handoff Star Zone v1.6.0
Repo Ainuzero/StarZone, main. Basis dce8496 (v1.5.0). Godot 4.8, landscape 640x360.
## Status
Belum di-push, belum dijalankan di Godot/HP. Pasang: `tools/kirim_v16.sh` (Termux), lalu cek CI.
Konektor GitHub di chat Claude hanya bisa membaca.
## Isi
- `scripts/planet/house.gd`: rumah modular (SPECS = ukuran dan bahan, ROOMS = perabot). Pintu terdorong ke dalam, atap dan
  dinding depan memudar saat pemain di dalam, dinding dan perabot punya tabrakan.
- `settlement.gd`: rumah_*, akademi, istana memakai House; benda pemukiman diurutkan setara pemain.
- `assets/env/rumah/*.png`: potongan buatan (`tools/make_house_parts.py`). Ganti PNG bernama sama untuk memakai aset sendiri.
- `scripts/planet/crown.gd`: melengkapi tajuk pohon yang terpotong rata (bakau).
- Uji baru `tests/test_v16.gd`.
## Belum dikerjakan
- Potongan dari `assets/env/modular/belum_dipakai/` (atap, lantai_dinding, perabot, pintu_jendela, tembok_kayu) belum dipakai:
  chat tidak bisa membuka file sebesar itu. Agent dengan akses repo (Claude Code) sebaiknya memotongnya menggantikan `assets/env/rumah/`.
- NPC belum punya kegiatan di dalam rumah; belum ada interaksi perabot (tidur, duduk).
## Ketentuan kerja
1. Riset, pelajari, kerjakan; cek repo terbaru, jangan ulang dari nol. Bahasa Indonesia, ramah ponsel.
2. Ikuti PROMPT-lanjutan.md (LPC dan kredit, 4 arah, uji, sebutkan yang belum diuji, jangan tulis token).
3. Akhir kerja: preview, handoff, push, link APK
https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk, zip proyek lengkap, prompt artifact, ketentuan ini.
## Prompt artifact
Buat preview interaktif rumah Star Zone v1.6.0 (Indonesia, ramah ponsel): pilih bahan tembok dan atap, ketuk pintu untuk masuk, atap memudar, perabot terlihat.
