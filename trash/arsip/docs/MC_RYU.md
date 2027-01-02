# MC Specification — Ryu (Customizable Name)

> **Nama Default:** `Ryu` (dapat diubah pemain saat *New Game*)  
> **Gender:** Laki-laki (sesuai aturan dunia *Star Zone*: 2 gender)  
> **Peran:** Kapten kapal **Apollo 01** / Penjelajah Galaksi

---

## 1. Visual & 2 Outfit Awal (Fase 1)
Untuk Fase 1 di dalam **Apollo 01**, Ryu memiliki **2 set pakaian** yang dapat diganti di **Lemari Baju Astronot (Ruang Deploy)**:

| Outfit | Kapan Dipakai | Gaya Visual (Usulan) |
|---|---|---|
| **1. Kasual Kapal (Default)** | Di dalam Apollo 01 & kota aman | **Rambut wolfcut pendek warna hitam**, jaket kapten *Star Zone* biru navy berkerah + bahu emas, kaus dalam putih, celana gelap, sepatu boot cokelat. |
| **2. Baju Astronot / EVA Suit** | Saat keluar Airlock (Ruang Deploy) & permukaan planet ekstrem | Mengacu `references/01-astronaut-eva-suit-ref.jpg`: baju astronot NASA Apollo putih-krem tebal, panel kontrol dada, tas ransel PLSS putih bergaris merah, serta **helm hard-shell putih dengan kaca visor bening** sehingga wajah & rambut wolfcut hitam Ryu tetap terlihat jelas. |

*(Warna, gaya rambut, dan detail pakaian dapat diubah sesuai selera sebelum finalisasi spritesheet.)*

---

## 2. Format Spritesheet & Animasi
Menyesuaikan pipeline **Universal LPC Spritesheet Character Generator** yang sudah tersedia di proyek `Sprites`:
- **Ukuran Frame:** `64 × 64 px` per frame (dirender crisp nearest-neighbor agar pixel art tetap tajam).
- **4 Arah Wajib:** `down` (depan), `up` (belakang), `left` (kiri), `right` (kanan).
- **Animasi Prioritas Fase 1:**
  - `idle` — berdiri bernapas ringan (4 arah)
  - `walk` — jalan normal (4 arah, loop halus)
  - `run` — lari cepat (4 arah, saat tombol Sprint ditekan)
- **Animasi Lanjutan (Fase 2–3):**
  - `interact` / `mine` — menambang / mengoperasikan alat
  - `sit` / `sleep` — duduk di kursi kokpit/bangku & tidur di kamar MC

---

## 3. Sistem State & Statistik Dasar MC
- **Identitas:** `name` (string, default `"Ryu"`), `outfit` (`"casual" | "eva"`).
- **Vitals (disiapkan untuk Fase 2–3):** `hp`, `stamina`, `hunger`, `oxygen` (aktif saat EVA di luar kapal).
- **Kontrol Gerak Top-Down:**
  - Kecepatan jalan: `~110 px/s` (3–4 tile/detik).
  - Kecepatan lari: `~175 px/s`.
  - Hitbox kaki kecil (`18 × 12 px` di bagian bawah sprite) supaya mudah lewat pintu 2-tile dan terasa halus saat menempel furnitur.
- **Interaksi:** Deteksi objek di depan arah hadap Ryu dalam radius ~28–36 px → tampilkan indikator kecil tombol `E` / ikon tap `[INTERAKSI]`.

---

## 4. Hook Pembuka Game (New Game Intro)
1. Layar input nama MC (default: **`Ryu`**).
2. Fade-in gelap → suara dengung mesin pelan & bunyi *beep* konsol kokpit.
3. Ryu terbangun di **Kokpit Apollo 01** (ekor kiri, kokpit kanan), menatap luar angkasa dari jendela kaca.
4. Monolog singkat: *"Tunggu... ini kan kokpit Apollo 01 dari game Star Zone?!"*
5. Kontrol langsung diberikan ke pemain untuk menjelajahi **Apollo 01**.
