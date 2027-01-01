#!/usr/bin/env python3
"""Susun ulang ISI ruangan Apollo 01 sesuai layout baru (4 atas + 4 bawah).

Dinding, koridor, kokpit, dan mesin TIDAK diubah — hanya isi ruangan yang
ditukar (lantai + perabot) di dalam batas dinding.

Layout baru (kanan -> kiri, dari kokpit ke mesin):
  Atas : 1 Ruang Rapat | 2 Pantry | 3 Kamar Ryu | 4 Kamar Kru
  Bawah: 1 Ruang Deploy | 2 Produksi | 3 Gudang & Workshop | 4 Medis

Isi ruang LAMA (denah 2576x1104):
  top1 kamar mandi+kamar | top2 kamar Ryu | top3 lounge | top4 pantry
  bot1 gudang | bot2 kamar mandi | bot3 ruang tidur | bot4 ruang rapat
"""
from PIL import Image

SRC = "assets/ship/apollo01_cutout.png"

# Batas dalam tiap ruang pada denah lama (x0, y0, x1, y1)
ROOMS = {
    "top1": (600, 300, 805, 470),
    "top2": (812, 300, 1107, 470),
    "top3": (1114, 300, 1530, 470),
    "top4": (1537, 300, 1818, 470),
    "bot1": (600, 690, 953, 1000),
    "bot2": (959, 690, 1138, 1000),
    "bot3": (1144, 690, 1425, 1000),
    "bot4": (1432, 690, 1818, 1000),
}

# slot baru -> isi ruang lama yang dipindahkan ke sana (permutasi 1-1)
CONTENT = {
    # BARIS ATAS (kanan -> kiri): rapat, pantry, Ryu, kru
    "top4": "bot4",  # Ruang Rapat  <- ruang rapat lama (meja bundar)
    "top3": "top4",  # Pantry       <- pantry lama
    "top2": "top2",  # Kamar Ryu    <- kamar Ryu lama (tetap)
    "top1": "top1",  # Kamar Kru    <- kamar lama (tetap)
    # BARIS BAWAH (kanan -> kiri): deploy, produksi, gudang, medis
    "bot4": "top3",  # Ruang Deploy <- lounge lama (pad bulat)
    "bot3": "bot3",  # Produksi     <- ruang tidur lama->ganti; pakai kebun?
    "bot2": "bot2",  # Gudang       <- kamar mandi lama -> nanti
    "bot1": "bot1",  # Medis        <- gudang lama
}


def main():
    img = Image.open(SRC).convert("RGBA")
    out = img.copy()

    contents = {}
    for slot, src in CONTENT.items():
        x0, y0, x1, y1 = ROOMS[src]
        contents[slot] = img.crop((x0, y0, x1, y1))

    for slot, room in contents.items():
        x0, y0, x1, y1 = ROOMS[slot]
        w, h = x1 - x0, y1 - y0
        out.paste(room.resize((w, h), Image.LANCZOS), (x0, y0))

    out.save(SRC)
    print("saved", SRC, out.size)


if __name__ == "__main__":
    main()
