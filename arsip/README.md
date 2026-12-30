# Star Zone

Game 2D Top-Down Pixel Art bertema eksplorasi luar angkasa, manajemen kapal, life-sim, pembangunan koloni, dan petualangan galaksi (target **Android Landscape**, dibuat dengan **Godot 4**).

## Konsep Utama
- **MC:** **Ryu** (nama dapat diubah saat *New Game*), berambut *wolfcut* pendek hitam dengan dua setelan awal: seragam kapten kasual & baju astronot NASA Apollo dengan helm kaca bening.
- **Kapal Awal:** **Apollo 01** (ekor/Ruang Mesin di kiri → lorong utama → Kokpit di kanan; dilengkapi Ruang Meeting, Kamar MC + KM dalam, Kamar Lain + KM dalam, Pantry, Ruang Deploy/Airlock, Gudang & Workshop, Produksi Makanan, dan Medbay).
- **Eksplorasi & Fitur Jangka Panjang:** Penerbangan luar angkasa manual ala *No Man's Sky* + **Auto-Pilot Waypoint** di Peta Galaksi, pendaratan planet, menambang, merekrut kru berbagai spesies cerdas, pernikahan & keluarga (*harem*), serta pembangunan desa/kota/koloni.

## Struktur Proyek
- `docs/` — Master GDD ([GDD.md](docs/GDD.md)), blueprint kapal ([APOLLO_01.md](docs/APOLLO_01.md)), spesifikasi MC ([MC_RYU.md](docs/MC_RYU.md)).
- `godot-project/` — Proyek **Godot 4.3+** (Android Landscape `1280×720`, filter pixel `Nearest`, kontrol sentuh virtual joystick, pencahayaan `PointLight2D`).
- `prototype/` — Prototipe HTML5 interaktif untuk uji coba cepat tata letak kapal dan karakter langsung di browser/HP.
- `references/` — 17 lembar referensi visual gaya *Apollo-Era NASA*.
- `assets/sliced/` — Aset PNG transparan & tileset `32×32` hasil pemotongan otomatis (`slice-assets.py`).
- `generate-ryu.mjs` & `slice-assets.py` — Pipeline generator sprite karakter MC dan pemotong lembar aset.
