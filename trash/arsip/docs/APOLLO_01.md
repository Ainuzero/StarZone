# Apollo 01 — Blueprint Interior & Spesifikasi Ruangan

> **Kelas Kapal:** Apollo 01 (Starter / Standard Exploration Vessel)  
> **Orientasi:** **Ekor (Kiri)** ←────→ **Kepala / Kokpit (Kanan)**  
> **Perspektif:** Top-Down 3/4  
> **Ukuran Tile:** `32 × 32 px`  
> **Dimensi Grid Interior (Target):** `52 × 18 tile` (bisa diperluas saat detail furnitur ditambah)

---

## 1. Peta Layout Global

```text
                       BARISAN ATAS (Kiri ← Kanan)
  ┌───────────┬──────────┬──────────┬──────────┬──────────┬───────────┐
  │           │  Pantry  │  Kamar   │ Kamar MC │  Ruang   │           │
  │   RUANG   │  Dapur,  │   Lain   │   Ryu    │ Meeting  │           │
  │   MESIN   │Bar/Makan │  [+KM]   │  [+KM]   │          │  KOKPIT   │
  │  (Ekor)   ├──────────┴──────────┴──────────┴──────────┤ (Kepala)  │
  │           │              LORONG PANJANG               │           │
  │           ├──────────┬──────────┬──────────┬──────────┤           │
  │           │  Ruang   │ Produksi │ Gudang & │  Ruang   │           │
  │           │Kesehatan │ Makanan  │ Workshop │  Deploy  │           │
  │           │ (Medbay) │          │          │ (Airlock)│           │
  └───────────┴──────────┴──────────┴──────────┴──────────┴───────────┘
     KIRI (x=0)                                             KANAN (max)
```

---

## 2. Daftar Ruangan & Spesifikasi Detail

### A. Ujung Kanan — **Kokpit (Titik Spawn Awal Ryu)**
- **Ukuran disarankan:** `8 × 14 tile` (menyempit melengkung ke hidung kapal di kanan).
- **Isi:** Kursi kapten (Ryu bangun di sini/sebelah konsol), kemudi manual + throttle, layar radar & navigasi, panel **Auto-Pilot / Galaxy Map**, jendela kaca panorama menghadap luar angkasa (parallax bintang & nebula).
- **Pencahayaan:** Biru-cyan lembut dari layar HUD + cahaya bintang luar.
- **Interaksi Fase 1:** Duduk di kursi kapten, buka preview konsol navigasi/auto-pilot, lihat status kapal.

### B. Lorong Panjang (Penghubung Utama)
- **Ukuran disarankan:** `36 × 3 tile` (memanjang dari pintu Kokpit ke pintu Ruang Mesin).
- **Isi:** Strip lampu lantai penunjuk arah, kaca kecil / panel dinding logam, pintu geser otomatis ke semua ruangan atas & bawah.
- **Pencahayaan:** Putih-hangat netral dengan strip LED cyan halus di sepanjang sisi dinding.

### C. Barisan Atas (Urut Kanan → Kiri)

1. **Ruang Meeting** (`9 × 6 tile`)
   - **Isi:** Meja konferensi/hologram galaksi di tengah, kursi mengelilingi, papan/layar taktis, loker arsip.
   - **Interaksi:** Briefing kru, akses Peta Galaksi bersama (Fase 2+).

2. **Kamar MC — Ryu** (`9 × 6 tile`, termasuk **Kamar Mandi dalam** `3 × 3 tile`)
   - **Isi:** Tempat tidur utama (bisa tidur untuk save/restore stamina), meja kerja/terminal pribadi, lemari pakaian, karpet hangat.
   - **Kamar Mandi (en-suite di sudut atas-dalam):** Pintu kecil/sekat, shower/bak, wastafel + cermin, toilet.
   - **Pencahayaan:** Amber hangat dan nyaman (kontras dengan lorong sci-fi).

3. **Kamar Lain (Belum Ada Pemilik)** (`9 × 6 tile`, termasuk **Kamar Mandi dalam** `3 × 3 tile`)
   - **Isi:** Tempat tidur standar kosong, lemari kosong, meja kecil.
   - **Kamar Mandi (en-suite):** Shower, wastafel, toilet.
   - **Catatan Desain:** Siap ditempati kru pertama atau pasangan pertama di Fase 4.

4. **Pantry (Dapur, Bar, Ruang Makan)** (`9 × 6 tile`)
   - **Isi:** Konter dapur & kompor sintesis, kulkas/dispenser makanan, meja bar + kursi tinggi (stool), 2 meja makan panjang untuk kru, mesin kopi.
   - **Pencahayaan:** Kuning hangat ala kafe/tavern luar angkasa (nuansa akrab seperti kota di JRPG HD-2D).

### D. Barisan Bawah (Urut Kanan → Kiri)

1. **Ruang Deploy (Airlock / Keluar-Masuk Pesawat)** (`9 × 6 tile`)
   - **Isi:**
     - **Lemari Baju Astronot (EVA Locker)** — titik ganti pakaian Kasual ↔ Baju Astronot!
     - **Bangku Panjang** untuk menunggu sebelum turun ke planet.
     - **Area Deploy / Pintu Airlock Besar** di sisi bawah (lantai garis kuning-hitam *hazard*, panel tekanan udara).
   - **Interaksi Fase 1:** Ganti outfit Ryu (Kasual ↔ Astronot EVA), duduk di bangku, inspeksi pintu airlock (peringatan: *"Belum mendarat di planet"*).

2. **Ruang Penyimpanan & Workshop** (`9 × 6 tile`)
   - **Isi:** Rak kargo & peti penyimpanan (Storage), meja kerja/crafting (*Workbench*), printer 3D/fabrikator, rak perkakas, kotak mineral.
   - **Interaksi Fase 1:** Buka peti/status inventori kosong, inspeksi meja workshop.

3. **Ruang Produksi Makanan (Hydroponics & Lab Pangan)** (`9 × 6 tile`)
   - **Isi:** Bed hidroponik tanaman pangan & herbal (lampu grow-light hijau/ungu lembut), unit **sintesis daging** (*bioreactor tank* transparan), rak bibit, panel kontrol kelembapan.
   - **Pencahayaan:** Hijau segar + sedikit cahaya ungu/cyan *grow-light*.

4. **Ruang Kesehatan (Medbay)** (`9 × 6 tile`)
   - **Isi:** 2 ranjang medis, kapsul/mesin pemindai kesehatan, lemari obat & P3K, meja dokter, layar monitor vital.
   - **Pencahayaan:** Putih bersih & aksen biru-mint lembut.

### E. Ujung Kiri (Ekor Kapal) — **Ruang Mesin**
- **Ukuran disarankan:** `8 × 14 tile` (membentang penuh atas-bawah di sisi kiri, ada nozzle pendorong utama di dinding luar kiri).
- **Isi:** **Reaktor / Inti Warp** di tengah, pipa pendingin/energi menjalar ke atas-bawah, panel kontrol daya & bahan bakar, tangki *fuel/coolant*, catwalk logam.
- **Pencahayaan:** Oranye-amber & biru plasma berdenyut pelan.
- **Interaksi Fase 1:** Inspeksi kondisi mesin, status bahan bakar & warp drive.

---

## 3. Palet & Material Kapal Apollo 01 (NASA Apollo Reference)
Mengacu koleksi referensi `star-zone/references/`:
- **Lambung & Dinding:** Pelat baja putih-krem bersih (`#dce2ea`, bevel `#9ba7b8`, garis luar `#2d3646`) dengan **garis strip horizontal oranye (`#e07a24`), kuning (`#eab308`), dan biru-navy (`#2d425e`)**.
- **Lantai Lorong & Kokpit:** Panel putih-krem terang (`#d8dde4`) dengan ventilasi lantai berjeruji dan garis pemandu kuning/biru.
- **Lantai Ruang Mesin:** Kisi baja abu gelap (`#475262`) dengan garis bahaya kuning-hitam & 3 nozzle pendorong utama di ekor kiri.
- **Pintu Otomatis:** Pintu kedap udara abu-abu metalik 2-tile yang membuka otomatis saat Ryu mendekat.

---

## 4. Strategi Ekspansi (Untuk Crew & Harem Tanpa Batas)
Karena Apollo 01 hanya memiliki **1 Kamar MC + 1 Kamar Kosong**:
1. **Fase Awal:** Kru & pasangan pertama tinggal di Kamar Lain / Kamar MC.
2. **Fase Menengah:** Sistem *Ship Expansion / Modul Dek 2* atau upgrade ke kapal kelas lebih besar (*Apollo 02*, *Cruiser*, *Mothership*).
3. **Fase Koloni:** Pasangan & keluarga yang menetap di rumah/kota planet tetap terhubung secara simulasi dan bisa dikunjungi atau diajak berlayar kapan saja.
