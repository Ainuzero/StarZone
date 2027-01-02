# Star Zone — Master Game Design Document (GDD)

> **Status:** Draft v0.1 (Fase 1: MC Ryu & Interior Apollo 01)  
> **Target Platform:** Android (Landscape, 16:9 / 20:9 safe area)  
> **Gaya Visual:** 2D Top-Down 3/4 Pixel Art dengan pencahayaan atmosferik ala *HD-2D* (point light hangat/dingin, bayangan lembut, bloom tipis, parallax bintang)

---

## 1. High Concept & Premis
Pemain berperan sebagai **Ryu** (nama dapat diganti saat *New Game*), seorang pemain yang tiba-tiba terbangun di dalam kokpit kapal luar angkasa **Apollo 01** — kapal yang sama persis dengan yang ia mainkan di game **Star Zone**.

Pemain memulai perjalanan dari satu kapal standar menuju penjelajahan galaksi luas: terbang manual maupun *auto-pilot* ke planet-planet baru, mendarat di permukaan padat, menambang sumber daya, membangun rumah hingga kota/koloni/negara, merekrut kru dari berbagai ras cerdas, serta membangun hubungan, pernikahan (unlimited harem, 2 gender sesuai aturan dunia *Star Zone*), dan keluarga.

---

## 2. Core Gameplay Loop

### Loop Pendek (Menit)
1. Berjalan & berinteraksi di dalam **Apollo 01** (ganti baju astronot, cek gudang/workshop, makan di pantry, istirahat di kamar, cek mesin & medbay).
2. Melihat **Peta Galaksi** di Kokpit / Ruang Meeting → pilih **Manual Pilot** atau **Auto-Pilot Waypoint**.
3. Mendarat di planet → tambang mineral, kumpulkan tanaman/herbal, eksplorasi, interaksi dengan NPC.

### Loop Menengah (Jam)
1. Kembali ke kapal → olah sumber daya di **Workshop**, tanam/produksi makanan di **Ruang Produksi Makanan**, rawat kru di **Medbay**.
2. Rekrut **kru cerdas** (berbagai spesies) dan tugaskan ke ruangan kapal atau koloni.
3. Bangun afeksi dengan NPC → pacaran → menikah → atur tempat tinggal (di kamar kapal / ekspansi / rumah koloni).

### Loop Panjang (Endgame / Sandbox)
1. Upgrade/ekspansi kapal atau pindah ke kapal kelas lebih besar (*Apollo 02*, *Cruiser*, *Mothership*).
2. Bangun desa → kota → negara/koloni mandiri dengan rantai produksi & keluarga yang berkembang.
3. Jelajahi sektor galaksi baru dengan tingkat bahaya, biome, dan peradaban berbeda.

---

## 3. Sistem Utama (High-Level)

| Sistem | Deskripsi Singkat | Prioritas |
|---|---|---|
| **Character & Ship Interior** | Kontrol Ryu top-down, kolisi tile, pintu otomatis, interaksi objek, ganti baju EVA | **Fase 1 (Sekarang)** |
| **Space Flight & Auto-Pilot** | Terbang real-time ala *No Man's Sky* + pasang waypoint di Peta Galaksi untuk Auto-Pilot | Fase 2 |
| **Planetary Landing & Mining** | Peta planet prosedural (permukaan padat/tanah), menambang resource, inventory, crafting | Fase 3 |
| **Crew & Relationship** | Rekrut kru cerdas berbagai ras, afeksi, pernikahan (tanpa batas pasangan / harem), keluarga | Fase 4 |
| **Colony / City / Nation** | Bangun rumah, fasilitas, jalan, penugasan warga/pasangan, ekonomi lokal | Fase 5 |

---

## 4. Kontrol Android Landscape
- **Sisi Kiri:** Virtual Joystick / D-pad analog (muncul tetap atau dinamis saat disentuh).
- **Sisi Kanan:**
  - Tombol **Aksi / Interact** (kontekstual: Buka/Duduk/Tidur/Ganti Baju/Pakai Konsol).
  - Tombol **Lari (Sprint)** (hold atau toggle).
  - Tombol cepat **Inventori / Map / Menu**.
- **UI Safe Area:** Menghindari notch/rounded corners; ukuran tombol minimal 48dp+ untuk kenyamanan jempol.

---

## 5. Arahan Visual "Top-Down HD-2D Ringan" (Android-Friendly)
Karena targetnya Android landscape, pendekatan paling ringan namun tetap terasa seperti *Dragon Quest III HD-2D* adalah **2D Top-Down 3/4 + Pseudo-HD-2D Lighting**:
1. **Pixel Art Grid Konsisten:** 32×32 px per tile lantai/dinding; karakter 64×64 frame (sesuai pipeline Universal LPC) atau 32×48 proporsional.
2. **Depth Sorting (Y-Sort):** Objek & karakter diurutkan berdasarkan koordinat Y kaki.
3. **Layer Pencahayaan Atmosferik:**
   - Ambient tint lembut per ruangan (biru-cyan di Kokpit, hangat amber di Pantry/Kamar, hijau segar di Produksi Makanan, oranye/merah hangat di Ruang Mesin).
   - Point light radial lembut pada lampu lorong, layar konsol, jendela kaca, dan mesin inti.
   - Vignette halus + partikel debu/percikan mesin/bintang bergerak di luar kaca kokpit.

---

## 6. Roadmap Pengembangan Bertahap (Vertical Slice)
1. **Fase 1 (Sekarang):** Karakter **MC Ryu** (kasual + EVA suit) & interior lengkap kapal **Apollo 01** yang bisa dijelajahi secara interaktif di layar landscape.
2. **Fase 2:** Transisi keluar ke luar angkasa dari Kokpit — **Manual Flight** + **Galaxy Map** + **Auto-Pilot Waypoint**.
3. **Fase 3:** 1 Planet uji coba (permukaan tanah padat), transisi turun dari **Ruang Deploy**, sistem tambang & crafting dasar di **Workshop**.
4. **Fase 4:** Sistem NPC dasar, 1–2 ras kru cerdas pertama, dialog, afeksi, dan pernikahan.
5. **Fase 5:** Sistem bangun rumah/desa/koloni + ekspansi kapal/kamar.

---

## 7. Keputusan Engine & Arsitektur (Terkonfirmasi)
- **Engine Produksi:** **Godot 4** (Compatibility/Mobile renderer, `1280×720` Android Landscape, `nearest` texture filter untuk pixel art tajam, `CanvasModulate` + `PointLight2D` + `WorldEnvironment` Glow untuk efek atmosfer *HD-2D*).
- **Prototipe Cepat:** Tersedia di `star-zone/prototype/` untuk uji tata letak cepat di browser/HP sambil aset & scene Godot 4 dibangun di `star-zone/godot-project/`.
- **Referensi Visual:** Gaya **Apollo-Era NASA Retro-Futuristic** (`star-zone/references/01`–`17`): lambung putih-krem bersih dengan garis strip oranye/merah/biru-navy, jendela kokpit miring berpanel, lantai pelat putih & kisi logam ruang mesin.
- **Alur Story & AI Kapal:** Akan dirancang setelah Fase 1 & Fase 2 siap.
