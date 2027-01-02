# Handoff Star Zone

Repo `Ainuzero/StarZone`, hanya branch `main`. Godot 4.8, GDScript, gl_compatibility, landscape 640x360.
APK uji: https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk

## Kondisi
- Kamera permainan HD-2D (`scripts/camera/`, autoload `HD2D`). Gameplay tetap dihitung di bidang 2D.
- Kulit luar kapal: default kembali ke lambung 2D (`FACETED_SHELL = false` di `hd2d_ship.gd`).
  Kulit faceted (`hd2d_faceted.gd`) masih dalam uji: bagian atas memakai gambar kulit asli, tetapi hasilnya
  masih terlalu gelap di zoom jauh. Diaktifkan lagi hanya setelah tampilannya disetujui.
- (Catatan lama) Kulit luar kapal kini faceted (`scripts/camera/hd2d_faceted.gd`): kepingan sisi dengan vertex bersama,
  dibangun dari `apollo_faceted_modular_3d.gd`, diskala ke denah lambung. Tampil saat lambung utuh; saat masuk,
  kulit memudar seperti sebelumnya (sprite `_shell` dipakai hanya bila kulit faceted tidak tampil).
- Preview: `docs/preview_kulit_faceted.png`.
- Editor kapal juga HD-2D: ketuk/geser diproyeksikan lewat `screen_to_plan` di `hd2d_ship.gd`.

## Lambung 2D (v1.9)
- `HullBody.skirt()` (`hd2d_body.gd`): dinding tegak dari lantai ke atap di sekeliling denah. Menutup celah yang
  memperlihatkan interior dari samping. Tampil hanya saat kapal dijauhkan.
- Saat di luar (alpha lambung > 0.5), semua perabot 3D di `_root` disembunyikan agar tidak menembus atap.
  Node lambung dicatat di `_exterior` sebelum perabot dibuat.
- Preview: `docs/preview_lambung_skirt.png`.
- v1.9.1: benda 3D yang puncaknya di atas `ROOF_Y` (2.05) disembunyikan saat di luar (`_roof_clip` di
  `hd2d_ship.gd`, ditelusuri dari seluruh tampilan, bukan hanya anak `_root`). Tampil lagi saat masuk.
  Dinding penutup naik ke 2.12 agar menutup tepi atap. Preview: `docs/preview_atap_bersih.png`.
- Belum diuji di HP.
- v1.10: kulit faceted AKTIF (`FACETED_SHELL = true`). Bagian atas kepingan memakai gambar kulit asli
  (`apollo01_exterior.png`) dengan UV dari koordinat denah; material tanpa bayangan agar warnanya sama
  dengan sprite 2D. Lambung 2D dan dinding penutup disembunyikan saat kulit faceted tampil.
  Atap faceted `FACETED_ROOF = 1.92`; perabot di atas atap disembunyikan. Preview: `docs/preview_kulit_faceted_v2.png`.
- v1.11: kulit StarClan (`scripts/camera/hd2d_starclan.gd`) dari paket pemilik, tekstur di
  `assets/art/ships/apollo_starclan_exterior/parts/`, ortografis di `assets/reference/starclan/`.
  Koordinat lokal dari `apollo_starclan_shell_3d.gd`, dipetakan ke denah dengan SX/SZ/YK. Atap `FACETED_ROOF = 1.52`.
  Unshaded. Preview: `docs/preview_kulit_starclan.png`.
  `hd2d_faceted.gd` (versi lama) tidak lagi dipakai.
- v1.11.1: nozzle thruster dari potongan asli `thruster_side.png` (tiga, sejajar sumbu); cahaya bulat
  `engine_glow.png` menggantikan kotak biru. Analisis: `docs/analisis_kulit_vs_referensi.png`.
  Masih belum sesuai referensi: sayap bawah pipih dan melebar ke luar badan (rasio tekstur tidak sama dengan
  geometri), ujung sayap atas menjorok; kepala sedikit lebih pendek dari ortografis.
- Sisi bawah sayap masih gelap dan perlu tekstur bawah sendiri; transisi zoom menengah belum dirapikan.

## Batasan kulit faceted (v1)
- Warna polos per kelompok, belum memakai tekstur. Tinggi diskala `YK = 0.72`, perlu disetel di HP.
- Kulit langsung hilang saat masuk (tidak memudar), karena ia memakai visibilitas, bukan alpha.
- Sayap dan buntut masih gelap di malam hari. Cahaya sendiri diberi kecil (0.22).
- Bagian lambung 2D di `hd2d_body.gd` belum dimatikan; bisa tumpang tindih di sisi luar.

## Aturan kerja
- Bahasa Indonesia. Riset, pelajari, kerjakan. Kerjakan langsung di `main`.
- Satu handoff saja (file ini). File usang dipindah ke `trash/`.
- Uji impor tanpa ERROR, pastikan CI hijau, lalu berikan link APK. Jangan tulis token ke repo.

## Berikutnya
1. Uji kulit faceted di HP: kelancaran, tinggi, dan tumpang tindih dengan lambung 2D.
2. Tekstur pixel per kepingan, lalu fade saat masuk.
3. Pilih: ganti total `hd2d_body.gd` atau tetap sebagai lapisan.

## Kulit StarClan — Poly Apply (v1.12)
- `scripts/camera/hd2d_starclan.gd` dibangun ulang sebagai mesh poligon berindeks (SurfaceTool + index()).
  Prisma segi-8 untuk Body/Head/Tail, sisi per material dengan UV per sisi, normal dihitung dan dibalik ke arah luar.
- Kerah transisi `Collars` (bulkhead_armor_plate), hidung kokpit (cockpit_oct_front), pelat `Backing` (thruster_back)
  di belakang `Nozzles`. Sayap `Wings` = slab atas/bawah/keliling (wing_edge).
- Nama node `StarClanShell`, `Body`, `Head`, `Tail`, `Wings`, `Nozzles` dipertahankan.
- Jumlah: 51 MeshInstance3D, sekitar 2.000 segitiga untuk kulit.
- Belum diuji di HP. Sisi sayap bawah sedikit bertumpuk dengan keliling di sudut ujung.

## Moncong dan tambalan (v1.13)
- Aset baru dari lampiran: `hull_side_strip.png` (dari lembar pelat 4096x1024), `hull_patch_panel.png` (potongan panel
  2048x2048 tanpa lingkaran pintu). Aset v4 (`cockpit_oct_front`, `bulkhead_armor_plate`, `hull_bevel_strip`) menggantikan versi lama.
- Moncong `cockpit_nose` = prisma segi-8 dari cincin kepala ke bidang depan (0.92 x ukuran kepala), penutup memakai `cockpit_oct_front`.
- Sambungan buntut memakai `hull_patch_panel`.
- Paket v4 `.patch` dibuat untuk commit 603c4b9 dan tidak bisa diterapkan ke main; aset-asetnya saja yang dipakai.
- Sayap belum diubah di putaran ini. Preview: `docs/preview_moncong_v4.png`.

## Sinkron interior-eksterior dan sayap (v1.14)
- Pemetaan kulit StarClan kini mengikuti footprint interior dari `assets/ship/parts/parts.json` (x 218..2262, y 170..934):
  CX=1240, CY=552, SX=155, SZ=139. Sebelumnya pusat bergeser sekitar 105 px dan panjang lebih pendek.
- Sayap kiri (port): UV dicerminkan agar arah garis sama dengan sayap kanan (`_quad_face(..., mirror)`).
- Aset tidak terpakai dihapus dari `parts/`: body_right, head_front, head_right, tail_right, thruster_side, weapon_side.
  `wing_*` dan `engine_glow` tetap (dipakai lewat nama dinamis).
- Preview: `docs/preview_sinkron_v1.png`. Belum diuji di HP; glitch saat transisi zoom dan masuk-keluar belum dicek ulang.

## Paper-craft skin kit (v1.15)
Sumber: `Starship_PaperCraft_SkinKit_Claude.zip`. Ikuti `spaceship_skin/docs/CLAUDE_HANDOFF.md`.
- Outline dek diekstrak dari tiga rect `inside` di `assets/ship/parts/parts.json` (union, 12 titik, ordering tidak bersilang).
  Disimpan di `spaceship_skin/config/ship_footprint.json` dalam satuan dunia (px / 32), sama dengan transform root ship.
  Validasi: `python3 spaceship_skin/tools/validate_footprint.py` -> OK 12 titik.
- `spaceship_skin/godot/PaperCraftHull.gd` dipakai oleh `hd2d_starclan.gd` (`ExteriorSkinBuilder` di dalam `StarClanShell`).
  Menghasilkan roof, sisi (panel), dan keel dari outline yang sama. Tekstur: body_top / body_left / body_bottom dari paket proyek.
  Material tanpa bayangan. Perbaikan kecil: inferensi Variant di `rebuild_hull` diberi tipe eksplisit.
- Fuselage lama (Body/Head/Tail/Collars/Backing) dimatikan oleh `LEGACY_FUSELAGE = false`. Sayap (`Wings`) dan nosel tetap.
- Kit TIDAK memakai `art/crops` (hasil crop kasar) dan `art/source`; tekstur diambil dari aset proyek.
- Preview: `docs/preview_skin_kit.png` (zoom jauh, menengah, dan dekat).

### Batasan
- Bentuk nosel/moncong lama hilang karena fuselage kini mengikuti denah interior (persegi bertangga). Sesuai aturan kit.
- Belum diuji di HP dan belum dicek pada sudut miring di semua level zoom.
- Sisi panel belum memakai bevel/lipatan kertas (kit: "Recommended production construction" poin 3).

### Langkah berikutnya
1. Tambah lipatan dan chamfer (strip bevel) di sudut dan tepi atap sesuai poin 3 kit.
2. Pisahkan tekstur per panel dari aset bersih (bukan crop).
3. Uji di HP pada zoom-out yang sama dengan video sumber.

## Apollo Paper-Craft V2 (v1.16)
Sumber: `StarZone_Apollo_PaperCraft_V2.zip`. Disalin ke `spaceship_skin_v2/` (script, tekstur, config, docs).
- `scripts/camera/hd2d_starclan.gd`: `USE_V2 := true`. V2 membangun fuselage dan sayap di dalam `StarClanShell`;
  nosel dari kode ini tetap dipakai. `USE_V2 := false` kembali ke V1 kit (`spaceship_skin/`), rollback aman.
- Transform dunia tidak diubah: `CX 1240, CY 552, OX 0.35, SX 155, SZ 139, YK 3.05, Y_LIFT 0.05`.
- Preview: `docs/preview_papercraft_v2.png` (zoom jauh, menengah, dekat). Semua tes lolos.
- Diverifikasi: V2 berjalan di Godot 4.8 tanpa error; sayap menyambung ke badan di zoom jauh; denah interior tetap sejajar.

### Belum diverifikasi
- Garis tepi (`fold_edge_strip`) dan bevel bahu belum dicek dari sudut dekat.
- Ujung buntut dan moncong masih perlu dicocokkan dengan ortografis (kit: "Nose/engine taper").
- Belum diuji di HP. Transisi masuk-keluar belum dicek ulang.

### Langkah berikutnya
1. Top orthographic: bandingkan silhouette dengan tiga rect interior.
2. Cek pangkal sayap dari sudut miring.
3. Sesuaikan profil `station_half_widths_local` di config bila perlu, tanpa mengubah layout interior.
