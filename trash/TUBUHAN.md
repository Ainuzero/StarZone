# TUBUHAN — Star Zone (Ainuzero/Starzone)

> Dokumen **inti** proyek. Tujuan: supaya orang lain (atau aku di sesi lain) bisa
> lanjut mengembangkan tanpa harus bertanya ke pemilik ide lagi.
>
> **Status baseline saat ini:** `v0.1.0` — proyek Godot ada (kandang kokpit + player
> placeholder). Karakter belum diimpor (pipeline PixelForge/LPC belum terhubung),
> build APK belum diuji.

---

## 1. Tujuan pembuatan

**Apa ini:** game 2D pixel art (gaya HD-2D ala *Dragon Quest III HD-2D Remastered*)
tentang seorang pemain yang terbangun di kokpit kapal luar angkasa bernama **Apollo 01**,
lalu menjelajahi galaksi, mendarat di planet, merekrut crew, membangun keluarga &
koloni, dan bertarung dengan **auto-battler penuh**.

**Mengapa dibuat (motivation):**
1. Minat membangun game yang *hangat & personal* — kapal sebagai "rumah" yang bergerak,
   bukan sekadar level.
2. Kombinasi yang tidak sering ada: cozy sim (Stardew) + eksplorasi antarbintang (NMS)
   + RPG/auto-battler + pembuatan koloni.
3. Ada elemen personal yang terasa "khas": MC bertunah di kapal miliknya sendiri yang
   ternyata adalah kapal dari game bernama *Star Zone* — konflik "aku kini di dunia
   game yang aku ingat".

**Siapa:** pemilik ide sendiri (non-teknis) + agen yang mengerjakan teknisnya.
Belum ada tim manusia/validator lain.

**Kepemilikan ide & hak:** ide, desain, dan aset gambar referensi milik pemilik ide.
Sprite karakter memakai LPC/LPC-generator (lisensi see §7).

**Cakupan di luar lingkup versi awal (explicit):**
- Tidak ada server/perkalian langsung antar pemain (bisa nanti).
- Tidak ada multi-galaksi.
- Tidak ada konten 18+ di build utama (patch terpisah — lihat §8).

---

## 2. Arah / visi

1. **Kapal sebagai karakter utama** — Apollo 01 punya lantai, lorong, dan "hidup"
   di dalamnya; pembangunan kapal (penambahan ruangan/fasilitas) adalah tujuan jangka panjang.
2. **Eksplorasi sebagai hiper-loop** — kapal → terbang → pendarat → buka sumber daya
   → pindah kembali → bangun sesuatu. Rasa "mundur ke rumah" selalu hadir.
3. **Hubungan sebagai cerita, bukan menu** — crew & pasangan punya alur, bukan hanya
   stat yang naik.
4. **Determinisme alam semesta** — satu seed membuat galaksi tetap; dunia yang
   ditandai menjadi permanen (lihat §4). Ini mencegah "dunia yang hilang".
5. **Auto-battler sebagai tarikan napas** — pertarungan terasa strategis tanpa
   menghilangkan rasa tenang yang mendasari game ini.

---

## 3. Keputusan yang sudah diambil (final untuk sekarang)

| # | Keputusan | Catatan |
|---|-----------|--------|
| 1 | Engine: **Godot 4** | PC + Android; cocok 2D lighting/HD-2D |
| 2 | Konten dewasa 18+ | **patch terpisah**, build utama netral |
| 3 | Peran | pemilik ide non-teknis; teknis dikerjakan agen |
| 4 | Slice pertama | 10 menit: bangun di kokpit → eksplor kapal → scan planet → tidur/hari berganti |
| 5 | Dunia | **seed deterministik**; permanen = ditandai/dibangun/planet cerita |
| 6 | Planet tak ditandai | bentuknya sama saat kembali (seed tetap); data perubahan pemain hilang |
| 7 | Pertarungan | **auto-battler penuh**; MC ikut; atur taktik, formasi, ultimate |
| 8 | Prioritas #1 | eksplorasi & kapal (tidak boleh dipotong) |
| 9 | Platform | PC + Android; rilis "ke platform lain" (bukan langsung Play/Steam) |
| 10 | Android debug build | ada aplikasi **"Star Zone Test"** dibangun ulang setiap kali game berubah, untuk uji manual di HP |
| 11 | V0.1 (app pertama) | UI/ruangan statis + karakter di kapal; **tanpa** tempur & tanpa sistem |
| 12 | Repo | `Ainuzero/Starzone`, **public** |

---

## 4. Sistem & dunia

### 4.1 Seed & determinisme
- Galaksi dari **seed** (default: nama MC + angka).
- Planet sama saat seed sama (bioma, ukuran, sumber daya, kehidupan).
- Simpan/selamat: hanya **perubahan pemain** yang tersimpan; planet sebagai objek
  turunan deterministik di-generate ulang saat dibutuhkan.

### 4.2 Tiga kelas dunia
- **Permanen** — planet cerita utama, planet penting, berbeacon, punya koloni.
- **Semi-permanen** — yang sudah dikunjungi/di-scan (statistik, daftar).
- **Temporari** — yang tak ditandai (berubah/berubah konteksnya, tapi bentuknya sama).

### 4.3 Denah Apollo 01
Orientasi buntut (kiri) → kokpit (kanan). Tiap ruangan ada kamar mandi sendiri.
- **Baris atas (kanan→kiri):** meeting, kamar MC, kamar kosong (belum pemilik),
  pentri (dapur/bar/ruang makan), ruang mesin.
- **Baris bawah (kanan→kiri):** deploy (lemari baju astronot, bangku tunggu, area
  keluar-masuk), penyimpanan & workshop, produksi makanan (daging sintetis, tanaman,
  herbal), kesehatan, ruang mesin (ujung kiri).
- **Lorong utama** menghubungkan semuanya; kokpit di ujung kanan, mesin di kedua ujung kiri.
Lihat diagram di chat (Denah Kapal Apollo 01) dan `GDD.md`.

---

## 5. Apa yang sudah dikerjakan

| Kategori | Status | Lokasi |
|---|---|---|
| Interview/BBM desain (selesai) | ✅ | — |
| `GDD.md` (tentang konsep, denah, prioritas P0–P3) | ✅ | `GDD.md` |
| **Paket aset lingkungan** | ✅ sebagian | `assets/` |
| — Atlas tile 32×32 (960 tile) | ✅ | `assets/tiles/apollo_tiles_32.png` |
| — 9 objek 4-arah (sofa, kursi, meja, TV, rak suit, dispenser, properti) | ✅ | `assets/objects/*_4dir.png` |
| — 5 ilustrasi ruang (kokpit, mesin, denah, dek, jembatan) | ✅ (skala besar) | `assets/rooms/*.jpg` |
| — Manifest aset + catatan sumber/lisensi | ✅ | `assets/ASSETS.md` |
| — Preview NPC (PNG placeholder) | ⚠️ masih placeholder | `assets/preview/npc_pixelforge.png` |
| **Sprite bank karakter (badan saja)** | ✅ sudah ada (prosedural, 48×48, 3 arah + flip) | `assets/spritebank/` |
| **PixelForge** (generator karakter LPC, web) | ✅ berjalan & aset 15/15 termuat | `PixelForge/app/` (repo referensi lokalisasi) |
| — Test otomatis (`tests/test.py`) | ⚠️ Playwright gagal pasang di sini | — |
| **App debug "Star Zone Test" (Godot)** | ⚠️ konfigurasi siap, build **belum diuji** (Godot belum ada di mesin) | `game/`→`starzone_tmp/` |
| **Repo GitHub** | ✅ ada, commit lokal siap push | `Ainuzero/Star-Zone` (public) — push **tertunda**: butuh token/autentikasi |
| `docs/spritebank_guide.md` | ✅ dokumentasi sprite bank | `docs/spritebank_guide.md` |
| `nemotron-test/` (uji model AI, bukan game) | ⚠️ bukan bagian proyek game | `nemotron-test/` |

### Catatan aset yang perlu diketahui
- Tile & objek berasal dari **gambar referensi JPEG**, bukan sprite sheet resmi.
  Konsekuensinya: tepi tile sedikit tidak presisi → **direkomendasikan sebagai pola**,
  lalu ditarik ulang (re-draw) saat masuk Godot.
- Objek 4-arah sudah tepat: depan → kanan → belakang → kiri.
- Karakter dari PixelForge pakai LPC (64×64 per frame; baris: belakang, kiri, depan,
  kanan; jalan 9 frame, frame 0 diam). Ini **kompatibel** dengan sprite bank yang
  butuh 3 arah — perlu konversi/merge saat dimasukkan ke Godot.

---

## 6. Apa yang BELUM dikerjakan (urut prioritas)

1. **Proyek Godot 4** (`project.godot`) + scene/ruangan statis kapal (kartu masuk & keluar).
2. **App "Star Zone Test"** yang dapat di-ekspor & di-install di HP (Android debug).
3. Pipeline build/export otomatis (skrip: build → install → pesan selesai).
4. Pemindahan tile/objek dari `assets/` ke tilemap Godot + re-draw tepi.
5. Integrasi karakter: spritebank/LPC → kipas 4 arah di kapal (NPC & MC).
6. Sistem kapal (pindah ruangan, pintu, kamar mandi, lampu/lantai).
7. Scan planet dari kokpit + simulasi seed planet (pertama: nama/bioma/sumber daya).
8. Simpan/muat & sistem "hari/tidur" (slice 10 menit selesai).
9. Crew, dialog, romansa/pernikahan (base game netral).
10. Auto-battler (prototipe terpisah).
11. Koloni/farming/production.
12. Konten 18+ patch terpisah (bila diputuskan).

---

## 7. Aset, kredit & lisensi

- **PixelForge** — generator karakter Universal LPC. Sumber:
  `LiberatedPixelCup/Universal-LPC-Spritesheet-Character-Generator` (dan LPC base assets
  di OpenGameArt). Kredit wajib ditampilkan di game & disimpan (ada `CREDITS.txt`
  + `LICENSE-LPC-generator.txt` di `PixelForge/`).
- **Turunan aset LPC oleh Ainu** (pakaian anak, wajah tengkorak, golem, lengan mekanik).
- **Gambar referensi lingkungan** — dikirim langsung pemilik ide untuk proyek ini.
- **Sprite bank (badan saja)** — dibuat prosedural (`tools/build_spritebank.py`),
  48×48, anchor (24,40), palet kulit 4 tone, tanpa kepala (siap mix-n-match).
  Catatan: `tiarap` saat ini diimplementasikan sebagai siklus lompat/lonjak.
- Tidak ada aset game komersial atau karakter bermerek.

---

## 8. Pertanyaan terbuka (perlu jawaban sebelum tahap berikut)

1. Kamera: **side-scroller** (ala Stardew) atau **top-down**? (menentukan seluruh art direction)
2. Cerita utama: apa konfliknya? Kenapa MC ada di kapal ini?
3. "Membangun keluarga": ada anak yang tumbuh? berapa lama?
4. Harem: ada dinamika cemburu/dinamika antar pasangan, atau sekadar daftar?
5. Crew: cara rekrut — dialog, misi, atau ketemu di planet?
6. Kapan pertarungan terjadi — saat mendarat, saat jump, saat bertemu kapal lain?
7. Batas dunia: satu galaksi atau beberapa?
8. Konten 18+: mekanik apa & sejauh mana (dokumen terpisah)?
9. Perangkat target & resolusi minimum (16:9 apa pun? layar cukup besar?)

---

## 9. Arsitektur & cara lanjut (untuk platform lain)

```
Starzone/
├─ GDD.md                  # dokumen desain rinci (denah, sistem, prioritas)
├─ TUBUHAN.md              # ini: tujuan, status, rencana, kredit
├─ assets/
│  ├─ tiles/               # atlas tile 32×32
│  ├─ objects/             # objek 4-arah
│  ├─ rooms/               # ilustrasi ruang (latar/concept)
│  ├─ preview/             # gambaran pratinjau
│  ├─ spritebank/          # sprite prosedural 48×48 (badan saja)
│  └─ ASSETS.md            # manifest & catatan aset
├─ docs/
│  └─ spritebank_guide.md  # spesifikasi sprite bank
├─ PixelForge/             # generator karakter (web, LPC)
│  ├─ app/                 # antarmuka + aset sprite
│  └─ tests/test.py        # uji otomatis (perlu Playwright)
└─ game/                   # (belum ada) proyek Godot 4
```

**Langkah teknis berikutnya (realistis):**
1. `git init` + `.gitignore` (buang `.harness/`, `assets/preview/*.tmp`, dll).
2. Buat proyek Godot 4 minimal (`game/project.godot`) + scene "Ruang kokpit".
3. Skrip export Android (debug) + `build_test.sh`/`build_test.ps1` → hasil APK bernama
   `Star Zone Test.apk`; opsional `adb install`.
4. Jalankan & ulas di HP; perbaiki; ulangi tiap perubahan.

---

## 10. Cara menjalankan / membangun (ringkas)

- **PixelForge (web):** `cd PixelForge/app && python3 -m http.server` → buka `http://localhost:8000`.
  Test otomatis: `python3 tests/test.py` (butuh `pip install playwright` + `playwright install chromium`).
- **Sprite bank:** `python3 tools/build_spritebank.py` (regenerasi prosedural).
- **Game (Godot):** `git clone <repo> && cd game && <buka di Godot>` lalu export Android.
- **Aplikasi debug "Star Zone Test":** build/export APK debug → pasang di HP → uji manual.
