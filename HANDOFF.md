# Handoff Star Zone v0.3.1 — Apollo 01 Interior Redesign (gambar denah)

Repo: github.com/Ainuzero/StarZone — branch `main` (canonical `Ainuzero/StarZone`)
Engine: Godot 4.8, GDScript, gl_compatibility, landscape 640x360

## Selesai di v0.3.1
- **Denah `assets/ship/apollo01_cutout.png` digambar ulang** — sebelumnya hanya koordinat yang
  diubah, gambarnya masih layout lama. Sekarang isi ruangan sudah ditukar & digambar sesuai
  layout baru:
  - Atas (kanan -> kiri): Ruang Rapat, Pantry, Kamar Ryu, Kamar Kru
  - Bawah (kanan -> kiri): Ruang Deploy (drop-gate pad + hatch), Produksi (planter + bioreaktor),
    Gudang & Workshop, Medis (body-scan pod)
- Perabot khas digambar: pad bundar deploy, hatch di dinding bawah, 6 planter + tabung BIO,
  body-scan chamber + panel monitor, cross medis.
- Tidak ada label teks di dalam ruangan.
- WALK / BLOCK / SPOTS / DOORS / LIGHTS di `scripts/ship/ship.gd` sinkron dengan denah baru.
- Mapping interaksi `scripts/main.gd` (Ryu Bed, Crew Bed, Meeting Table, Deploy Pad,
  Body-Scan Pod, Pantry, Hydro Rack, Workshop, Wardrobe, EVA Locker, Reactor, Cockpit Console).
- HUD: `scenes/ui/MobileHUD.tscn` + `scripts/ui/mobile_hud.gd` (joystick teal/cyan, tombol
  AKSI/TAS/LARI chunky, panel HP/O2/Energy, safe-area, multitouch).
- CI `.github/workflows/build-android.yml`: APK `StarZone-test.apk`, Godot 4.8, release
  "Latest Test APK". (Catatan: file workflow pernah tertimpa saat ekstrak zip — sudah dikembalikan.)

## APK untuk tes manual
https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk

CI hijau terakhir: run 52798025337.

## Belum diuji
- Uji di HP (posisi perabot/partisi, tabrakan, ukuran karakter, kenyamanan tombol).
- Kualitas visual lantai 3 ruang baru (Medis/Produksi/Deploy) — warna grid dibuat mirip tetapi
  masih polos dibanding ruang lama; bisa dihaluskan nanti dengan tile dari tileset.
- Efek "wet-tile" & partisi kaca halus untuk kamar mandi belum digambar khusus.

## Langkah berikutnya
1. Uji HP → perbaiki posisi perabot & tabrakan.
2. Tambah partisi kaca + lantai wet-tile untuk kamar mandi (Kamar Ryu & Kru).
3. Sprite perabot terpisah (y-sort) agar Ryu bisa lewat di belakangnya.
4. Audio, misi, NPC pathfinding.

## Wajib di akhir setiap pekerjaan
1. Preview isi game (lihat denah v0.3.1 + preview artifact).
2. Prompt handoff (file ini) dan push ke GitHub.
3. Push seluruh pekerjaan ke main.
4. Link APK tes manual: https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk
5. Sertakan zip proyek lengkap.

Tanggal: 30 Des 2026
