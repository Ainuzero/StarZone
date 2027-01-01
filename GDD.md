# STAR ZONE — Concept & Planning Brief

> Dokumen hidup. Status: **v0.1 — sesi wawancara awal**.
> Pemilik ide: user · Penulis teknis: agent · Bahasa: Indonesia.

---

## 1. Ide dalam satu paragraf

Seorang pemain (MC, default **Ryu**, bisa diganti saat New Game) terbangun di kokpit
sebuah kapal luar angkasa — kapal yang ternyata adalah kapal miliknya sendiri dari
game bernama *Star Zone*: **Apollo 01**, kapal standar kelas pemula berbentuk seperti
modul Apollo (buntut di kiri, kokpit di kanan). Ia tinggal di dalamnya, menjelajahi
galaksi, mendarat di planet, mencari sumber daya dan kehidupan, merekrut crew, membangun
hubungan (termasuk pernikahan dan harem), lalu membangun koloni di planet-planet yang
ia tandai. Dunia dibangkitkan secara prosedural dari *seed*, tetapi planet yang
ditandai (beacon, koloni, planet cerita) menjadi permanen. Pertarungan memakai
**auto-battler penuh** — MC dan crew bertarung sendiri, pemain mengatur taktik,
formasi, dan ultimate. Nada game: **cozy** (hidup sehari-hari, farming, eksplorasi)
dengan lapisan RPG dan pertarungan.

---

## 2. Keputusan yang sudah diambil

| # | Keputusan | Jawaban | Catatan |
|---|-----------|---------|---------|
| 1 | Engine / platform | **Godot 4**, target PC + Android | Cocok untuk pixel art + 2D lighting (gaya HD-2D) |
| 2 | Konten dewasa | Base game **netral/aman**; konten intimated dipisah sebagai **patch 18+** | Menentukan rating & distribusi |
| 3 | Kemampuan teknis pemilik ide | **Non-teknis** — fokus ide & desain; agent yang mengerjakan teknis | Rencana ditulis dalam bahasa desain |
| 4 | Vertikal slice pertama | **10 menit pertama**: bangun di kokpit → jalan keluar kamar → eksplor kapal → scan planet dari jendela → tidur, hari berganti | Lihat §4 |
| 5 | Model dunia | **Hybrid / seed-based** — planet acak dari seed; permanen hanya yang ditandai / punya cerita / dibangun koloni | Lihat §5 |
| 6 | Planet tak ditandai | Seed tetap → planet **sama persis** muncul lagi; hanya *perubahan pemain* yang tidak tersimpan | Seperti "alam semesta deterministik, dunia = data pemain" |
| 7 | Pertarungan | **Auto-battler penuh** — MC ikut bertarung; atur taktik, formasi, ultimate | Bukan turn-based klasik |
| 8 | Yang tidak boleh hilang | **Eksplorasi & kapal** — rasa "hidup di dalam Apollo 01" + terbang ke planet | Prioritas #1 jika harus memangkas |

### Kode warna untuk prioritas (dipakai di seluruh dokumen)
- **P0** — wajib untuk slice pertama.
- **P1** — inti game, masuk setelah slice pertama stabil.
- **P2** — pengembangan dunia, menyusul.
- **P3** — nice to have / nanti.

---

## 3. Inspirasi & nada

- **Stardew Valley** — keseharian cozy, farming, hubungan.
- **No Man's Sky** — eksplorasi ruang angkasa tak terbatas, scan planet, pendaratan.
- **Out There: Omega Edition** — navigasi antarbintang, kapal sebagai rumah.
- **Starship Pixel** — kapal kecil sebagai tempat hidup, kru.
- **SimCity** — membangun koloni/desa/kota.
- Genre campuran lainnya: RPG, auto-battler, simulasi, cozy life, farming, mining.

Nada: hangat, penuh rasa penasaran, "ini rumahku yang bergerak di antara bintang".

---

## 4. Vertical slice — 10 menit pertama (P0)

1. **Bangun di kokpit** — layar hitam, lalu MC membuka mata. Narasi singkat: ia ingat
   game *Star Zone* dan kapalnya, Apollo 01.
2. **Keluar dari kamar/kokpit** — berjalan lewat lorong utama kapal.
3. **Eksplorasi kapal** — melihat semua ruangan (lihat §6 untuk denah). Tidak semua
   harus bisa diakses; yang penting pemain bisa berjalan dan merasakan "ini rumah".
4. **Scan planet dari jendela** — berinteraksi dengan teropong/konsol di kokpit,
   melihat planet di luar, mendapat info: nama, bioma, sumber daya, ada/tidak kehidupan.
5. **Tidur / hari berganti** — kembali ke kamar, tidur, layar fade, hari baru.

**Yang belum perlu ada di slice pertama:** pendaratan, pertarungan, crew, koloni, pernikahan.

### Kesesuaian slice dengan keputusan sebelumnya
- Slice ini menempatkan **eksplorasi & kapal** sebagai inti (keputusan #8).
- Tidak butuh pertarungan, sehingga auto-battler bisa dirancang tanpa tekanan rilis.

---

## 5. Sistem dunia

### 5.1 Seed & determinisme
- Galaksi dibangun dari sebuah **seed** (default dari nama MC + angka acak).
- Setiap bintang/sistem dan planet memiliki hasil yang **unimplemented-deterministik**:
  seed yang sama → planet yang sama (bioma, ukuran, sumber daya, jenis kehidupan).
- **Permanen** (tersimpan dalam save):
  - Planet dengan *jalan cerita utama* / planet penting.
  - Planet yang **ditandai** pemain (beacon).
  - Planet yang dibangun **koloni** atau diubah secara signifikan (rumah, lahan).
- **Tidak permanen**: planet yang sekadar dikunjungi/di-scan — saat kembali, bentuknya
  sama, tetapi perubahan kecil pemain hilang.

### 5.2 Galaksi
- Satu galaksi besar, terdiri dari cluster sistem bintang.
- Navigasi: kapal berpindah antarsistem; jarak & bahan bakar membatasi.
- Peta galaksi menampilkan sistem yang sudah diketahui; sisanya *fog of war*.

### 5.3 Planet
- Punya tipe (misal: gurun, hutan, es, lautan, mineral, vulkanik, kosong).
- Punya sumber daya (mineral, tanaman, hewan/herbal).
- Ada/tidaknya kehidupan & kecerdasan (kandidat crew).
- Bisa mendarat hanya jika permukaannya padat/tanah (bukan gas).
- Permukaan dibangun **tile-based 2D** (lihat §9), dengan kedalaman HD-2D.

---

## 6. Kapal — Apollo 01 (denah)

> Orientasi: **buntut (kiri) → kepala/kokpit (kanan)**. Dua baris ruangan di atas &
> bawah lorong panjang. Setiap ruangan punya **kamar mandi sendiri**.

### Baris atas (kanan → kiri)
1. **Ruang meeting**
2. **Kamar MC**
3. **Kamar lain** (belum ada pemilik — crew)
4. **Pentri** — dapur, bar, ruang makan
5. **Ruang mesin** (ujung kiri)

### Baris bawah (kanan → kiri)
1. **Ruang deploy** — lemari baju astronot, bangku tunggu, area keluar-masuk pesawat
2. **Ruang penyimpanan & workshop**
3. **Ruang produksi makanan** — daging sintetis, tanaman, herbal
4. **Ruang kesehatan**
5. **Ruang mesin** (ujung kiri — sama dengan baris atas)

### Catatan desain
- **Ruang mesin di kedua ujung kiri** → ini membuat kapal terasa punya "jantung".
- **Kokpit di ujung kanan** → tampak atas kapal, menjadi fokus visual.
- Setiap ruangan punya **pintu + kamar mandi kecil**; kamar mandi bisa berupa kloset
  dalam satu sel.
- **Lorong utama** menghubungkan semuanya (horizontal), dengan lorong vertikal kecil
  ke tiap baris.

---

## 7. Sistem inti (ringkas, detail nanti)

| Sistem | Deskripsi | Prioritas |
|--------|-----------|-----------|
| **Eksplorasi & kapal** | Berjalan di dalam kapal, pindah ruangan, terbang antarbintang, mendarat | P0–P1 |
| **Scan planet** | Dari kokpit/jendela atau saat orbit → info planet | P0 |
| **Pendaratan & permukaan** | Turun ke planet, berjalan di tilemap, mining, farming | P1 |
| **Crew** | Rekrut makhluk berkecedasan apa pun; tinggal di kamar kapal; ikut bertarung | P1 |
| **Romansa & pernikahan** | Relasi dengan NPC/crew; MC cowok menikahi perempuan; bisa harem tanpa batas | P1 |
| **Keluarga** | Membangun keluarga (anak?) — lihat pertanyaan terbuka | P2 |
| **Koloni** | Bangun desa → kota → negara → koloni di planet yang ditandai | P2 |
| **Produksi & farming** | Tanaman, daging sintetis, herbal, workshop | P1–P2 |
| **Auto-battler** | MC + crew bertarung otomatis; taktik, formasi, ultimate | P1 |
| **Ekonomi & resource** | Mining, crafting, penyimpanan | P1–P2 |

---

## 8. Pertanyaan yang masih terbuka

1. **Konten 18+**: mekanik apa dan sejauh mana? (perlu dipisah ke dokumen terpisah)
2. **Keluarga**: apakah "membangun keluarga" berarti punya anak, dan apa dampaknya
   ke sistem waktu (anak tumbuh?) dan generasi?
3. **Harem**: adakah mekanik cemburu/dinamika antar pasangan, atau cuma daftar?
4. **Crew**: bagaimana cara rekrut — lewat dialog, misi, atau "ketemu di planet"?
5. **Pertarungan**: kapan terjadi — saat mendarat, saat jump, saat bertemu kapal lain?
6. **Cerita utama**: apa konfliknya? (disebut "dipikirkan nanti" — tetap perlu
   benang merah: kenapa MC ada di kapal ini?)
7. **Kamera & tilemap**: side-scroller 2D (ala Stardew) atau top-down? (**Wajib
   diputuskan sebelum art direction**)
8. **Batas dunia**: satu galaksi cukup, atau beberapa galaksi?

---

## 9. Bahasa visual — "HD-2D pixel art" ala Dragon Quest III HD-2D

- Sprite pixel art resolusi rendah di-paling di atas dunia yang di-render dengan
  pencahayaan, bayangan, dan depth-of-field — *pixel sprite + lighting modern*.
- Di Godot 4: `Sprite2D` dengan filter nearest, ditambah `PointLight2D`,
  `CanvasModulate`, dan shader untuk depth/bloom.
- Palet: warna hangat untuk interior kapal, dingin untuk luar angkasa.
- **Belum diputuskan**: kamera side-view atau top-down (pertanyaan #7 di atas).

---

## 10. Langkah berikutnya (skeleton rencana)

1. **Selesaikan pertanyaan terbuka** (terutama #7 kamera & #6 cerita).
2. **Buat prototipe slice 10 menit** di Godot 4:
   - Tilemap kapal (denah §6) — 2D, karakter berjalan.
   - Kamera mengikuti pemain.
   - Interaksi scan planet.
   - Sistem tidur/hari.
3. **Art pass** — sprite pixel HD-2D, mulai dari ruang kokpit.
4. **Komponen data** — definisi planet dari seed (simulasi prosedural pertama).
5. **Crew & dialog** — satu NPC pertama.
6. **Auto-battler** — prototipe terpisah sebelum dihubungkan.
7. **Koloni** — setelah semua di atas stabil.

---

*Dokumen ini akan diperbarui seiring keputusan baru. Lihat `assets/spritebank/`
untuk aset gambar yang sudah ada.*
