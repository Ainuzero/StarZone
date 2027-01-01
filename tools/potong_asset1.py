#!/usr/bin/env python3
"""Aset desa, kota, dan kerajaan dari assets/planet/source_archive/asset1.zip -> assets/env/kota/.
Memakai lembar transparan dan cara potong slice_asset1.py (peta: asset1_slice_map.json)."""
import importlib.util, io, json, zipfile
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets/planet/source"
OUT = ROOT / "assets/env/kota"
ZIP = zipfile.ZipFile(ROOT / "assets/planet/source_archive/asset1.zip")
spec = importlib.util.spec_from_file_location("slicer", SRC / "slice_asset1.py")
slicer = importlib.util.module_from_spec(spec)
spec.loader.exec_module(slicer)
MAP = json.loads((SRC / "asset1_slice_map.json").read_text())
sheets, islands = {}, {}

def sheet(b):
    if b not in sheets:
        sheets[b] = Image.open(io.BytesIO(ZIP.read(MAP[b]["transparent_file"]))).convert("RGBA")
    return sheets[b]

def island(b, section, index):
    """Potongan ke-index dari sebuah bagian, urutan sama dengan slice_asset1.py."""
    key = (b, section)
    cfg = MAP[b]["sections"][section]
    if key not in islands:
        img = sheet(b).crop(tuple(cfg["box"]))
        islands[key] = (img, slicer.find_islands_pillow(img, min_area=cfg.get("min_area", 120), gap_merge=2))
    img, boxes = islands[key]
    return img.crop(boxes[index])

def clean(im, keep=0.08):
    """Buang garis kisi tipis dan pecahan kecil."""
    a = np.array(im.convert("RGBA"))
    solid = ndimage.binary_opening(a[..., 3] > 60, np.ones((5, 5)))
    lab, n = ndimage.label(solid)
    if n:
        size = ndimage.sum(solid, lab, range(1, n + 1))
        solid = np.isin(lab, [i + 1 for i, s in enumerate(size) if s >= size.max() * keep])
    a[..., 3] = np.where(ndimage.binary_dilation(solid, iterations=2), a[..., 3], 0)
    return Image.fromarray(a, "RGBA")

def save(name, im, width):
    im = im.crop(im.getchannel("A").point(lambda v: 255 if v > 60 else 0).getbbox())
    size = (width, max(1, round(im.height * width / im.width)))
    small = im.convert("RGBa").resize(size, Image.BOX).convert("RGBA")
    a = np.array(small)
    a[..., 3] = np.where(a[..., 3] > 140, 255, np.where(a[..., 3] > 40, 80, 0))
    Image.fromarray(a, "RGBA").save(OUT / f"{name}.png")

def poly(b, box, points):
    im = sheet(b).crop(box)
    mask = Image.new("L", im.size, 0)
    ImageDraw.Draw(mask).polygon(points, fill=255)
    out = Image.new("RGBA", im.size)
    out.paste(im, (0, 0), mask)
    return out

TOWN, WOOD, STONE = "01_medieval_town", "02_wooden_house", "03_stone_house"
GARDEN, SCHOOL, SCHOOL2, WALL = "04_public_garden", "05_medieval_school_part1", "06_medieval_school_part2", "08_tall_stone_walls_25d"
BASE = "07_foundations_25d"
MOCK = (59, 322, 769, 1391)
# nama: (gambar, lebar di game)
def items():
    # bangunan utuh
    yield "rumah_kayu", clean(sheet(WOOD).crop((72, 333, 670, 1044)), 0.3), 168
    yield "rumah_batu", clean(sheet(STONE).crop((146, 268, 772, 835)), 0.3), 184
    yield "rumah_merah", poly(TOWN, MOCK, [(0,190),(5,170),(130,22),(170,60),(170,35),(205,35),(205,105),(243,150),(243,200),(232,205),(232,380),(40,380),(40,345),(0,345)]), 140
    yield "rumah_jerami", poly(TOWN, MOCK, [(458,195),(565,18),(590,18),(710,170),(672,200),(672,378),(490,378),(490,292),(470,290),(470,205)]), 140
    yield "rumah_merah_2", poly(TOWN, MOCK, [(0,630),(115,575),(130,575),(225,750),(215,765),(213,920),(10,920),(10,835),(0,835)]), 132
    yield "rumah_jerami_2", poly(TOWN, MOCK, [(497,755),(598,580),(620,580),(710,720),(710,835),(695,835),(695,920),(528,920),(528,835),(512,830),(512,765)]), 128
    yield "akademi", poly(SCHOOL, (69,340,834,1441), [(73,182),(100,182),(100,150),(175,80),(250,150),(250,185),(335,185),(335,145),(380,18),(384,18),(430,145),(430,185),(515,185),(515,150),(592,80),(665,150),(665,182),(693,182),(693,580),(445,580),(445,625),(318,625),(318,580),(73,580)]), 352
    yield "istana", poly(SCHOOL, (69,340,834,1441), [(73,182),(100,182),(100,150),(175,80),(250,150),(250,185),(335,185),(335,145),(380,18),(384,18),(430,145),(430,185),(515,185),(515,150),(592,80),(665,150),(665,182),(693,182),(693,580),(445,580),(445,625),(318,625),(318,580),(73,580)]), 456
    # perabot kota
    for name, i, w in [("sumur",0,72),("lampu",1,40),("tong",2,30),("peti_kayu",3,32),("penunjuk",4,44),("gerobak_dorong",7,64),
                       ("kios",8,84),("gerobak_jerami",9,100),("kotak_jerami",10,40),("pagar_kayu",11,104)]:
        yield name, island(TOWN, "props", i), w
    for name, i, w in [("air_mancur",0,128),("langkan",1,96),("tiang",3,20),("lampu_taman",10,18),("bangku",18,56)]:
        yield name, island(GARDEN, "props", i), w
    yield "panggung", island(GARDEN, "event_stage", 0), 112
    yield "pohon_taman", island(GARDEN, "trees", 2), 92
    yield "pohon_tinggi", island(GARDEN, "trees", 4), 68
    yield "meja", island(SCHOOL2, "canteen_furniture", 0), 60
    yield "kursi", island(SCHOOL2, "canteen_furniture", 4), 26
    yield "kios_makan", island(SCHOOL2, "canteen_furniture", 8), 76
    yield "rak_buku", island(SCHOOL2, "small_props", 0), 44
    yield "globe", island(SCHOOL2, "small_props", 11), 30
    yield "panji", island(SCHOOL2, "small_props", 34), 36
    # tembok tinggi kerajaan
    yield "tembok", clean(sheet(WALL).crop((83, 293, 478, 457))), 160
    yield "pilar_tembok", clean(sheet(WALL).crop((660, 244, 738, 460))), 32
    yield "bastion", clean(sheet(WALL).crop((828, 949, 1107, 1108))), 112

def flowers():
    cfg = MAP[GARDEN]["sections"]["plants"]
    sec = sheet(GARDEN).crop(tuple(cfg["box"]))
    for n, (c, r) in enumerate([(0, 0), (1, 1), (0, 6)]):
        cw, ch = sec.width / cfg["cols"], sec.height / cfg["rows"]
        tile = sec.crop((round(c*cw)+8, round(r*ch)+8, round((c+1)*cw)-8, round((r+1)*ch)-8))
        a = np.array(tile)
        grass = np.median(a[:4].reshape(-1, 4), 0)
        a[..., 3] = np.where(np.abs(a[..., :3].astype(int) - grass[:3]).max(2) < 30, 0, 255)
        yield f"petak_bunga_{n}", Image.fromarray(a, "RGBA"), 40

if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    sizes = {}
    for name, im, width in list(items()) + list(flowers()):
        save(name, im, width)
    # tekstur jalan batu 96x96 (3x3 ubin) untuk atlas medan
    road = sheet(SCHOOL).crop((2022, 1000, 2070, 1048)).convert("RGB").resize((32, 32), Image.BOX)
    big = Image.new("RGB", (96, 96))
    for y in range(3):
        for x in range(3):
            big.paste(road.rotate(90 * ((x + 2 * y) % 4)), (x * 32, y * 32))
    big.save(OUT / "batu_jalan.png")
    print(len(list(OUT.glob("*.png"))), "aset")
