#!/usr/bin/env python3
"""Potong 8 lembar di assets/planet/source menjadi benda dan atlas medan di assets/env/pack.
Perlu: Pillow, numpy, scipy. Jalankan dari akar proyek."""
import json, os, random
import numpy as np
from PIL import Image
from scipy import ndimage

SRC, OUT = "assets/planet/source/", "assets/env/pack/"
BOARDS = {  # nama: (berkas, panel benda)
 "sungai": ("1128504", [(2165,310,2940,850), (2170,1010,2945,1210)]), "tebing": ("1128505", [(2515,180,2940,800)]),
 "rimba": ("1128506", [(1685,285,2400,1195), (2480,285,2945,760), (2480,920,2945,1195)]),
 "gurun": ("1128507", [(1685,490,2975,940), (1685,1070,2900,1240)]),
 "padang": ("1128508", [(2150,135,3000,905), (2150,955,3000,1200)]),
 "danau": ("1128509", [(1630,185,2960,850), (2480,920,2955,1195)]),
 "pantai": ("1128518", [(1680,280,2460,760), (2470,280,2945,760), (2470,920,2945,1195)]),
 "rawa": ("1128519", [(1690,280,2400,1185), (2460,280,2945,740), (2460,920,2945,1195)])}
# nama: (lembar, nomor potongan, sisi terpanjang px, lebar tabrakan)
P = """batu_1 sungai 0 48 36|batu_2 sungai 2 60 50|batu_3 sungai 8 58 48|batu_4 sungai 6 56 42|kayu sungai 7 92 80
gelagah sungai 9 52 0|gelagah_2 sungai 10 52 0|teratai sungai 13 34 0|teratai_2 sungai 12 26 0
batu_tumpuk tebing 0 50 40|batu_kecil tebing 1 36 26|papan tebing 4 38 14|semak_1 tebing 5 40 0|semak_2 tebing 6 36 0
pohon_raksasa rimba 0 170 46|palem rimba 2 112 16|semak_rimba rimba 4 54 32|pakis rimba 6 44 0|tunggul rimba 7 50 32
pakis_2 rimba 10 52 0|tunggul_2 rimba 11 56 36|serasah rimba 12 28 0|jamur rimba 13 24 0|genangan rimba 17 34 0
kaktus gurun 0 86 18|pohon_mati gurun 1 96 20|batu_gurun gurun 2 60 50|oasis gurun 3 150 104|kaktus_bulat gurun 4 32 18
pilar gurun 5 90 26|kaktus_2 gurun 6 84 18|batu_gurun_2 gurun 7 76 62|kaktus_3 gurun 8 66 18|pilar_roboh gurun 9 70 56
retak gurun 10 52 0|tulang gurun 11 24 0|tengkorak gurun 14 26 0|kerikil gurun 16 22 0
pohon_bulat padang 0 104 20|pohon_bulat_2 padang 1 112 24|semak_bulat padang 2 42 28|semak_lebar padang 3 48 38
semak_3 padang 4 38 0|pagar padang 11 40 36|jerami padang 13 54 40|plang padang 14 42 14|bunga padang 15 34 0
bunga_2 padang 16 32 0|bunga_3 padang 17 32 0|rumput_1 padang 20 20 0|rumput_2 padang 21 18 0|bunga_biru padang 28 22 0
bunga_kecil padang 32 16 0
kapal_layar danau 1 96 60|ilalang danau 6 56 0|batu_lumut danau 13 44 34
palem_pantai pantai 0 112 16|kayu_apung pantai 1 64 52|bintang_laut pantai 2 20 0|batu_pantai pantai 3 44 32
batu_pantai_2 pantai 4 52 42|kerang pantai 12 20 0|kerang_2 pantai 14 14 0|jangkar pantai 16 46 24|camar pantai 17 28 0
kepiting pantai 19 22 0|kepiting_2 pantai 20 22 0|rumput_laut pantai 26 32 0
bakau rawa 0 130 40|bakau_mati rawa 1 100 22|gelagah_rawa rawa 2 54 0|tongkat rawa 3 64 10|kayu_rawa rawa 4 70 54
tunggul_rawa rawa 6 58 36|lumpur rawa 7 56 0|teratai_rawa rawa 11 28 0|tunggul_rawa_2 rawa 14 56 36|lumpur_2 rawa 17 72 0
katak rawa 19 20 0|jamur_coklat rawa 25 20 0
sulur rimba 8 70 0|dermaga danau 4 100 24|rel tebing 7 150 0"""
_cache = {}  # hasil segmentasi tiap lembar, dipakai ulang oleh props() dan medan

def load(board):
    return np.array(Image.open(SRC + BOARDS[board][0] + ".jpg").convert("RGB")).astype(int)

def segment(board):
    """Benda pada panel, urut sama setiap kali dijalankan."""
    a, grid, items = load(board), board in ("rimba", "rawa", "danau", "pantai"), []
    for x0, y0, x1, y1 in BOARDS[board][1]:
        s = a[y0:y1, x0:x1]
        edge = np.concatenate([s[0], s[-1], s[:, 0], s[:, -1]])
        cream = np.median(edge[edge.min(1) > 180], axis=0)
        bg = np.abs(s - cream).max(2) < 26
        if board in ("rimba", "rawa"):
            bg |= (s.min(2) > 132) & (s.max(2) - s.min(2) < 52)
        lab, n = ndimage.label(bg)
        border = set(lab[0]) | set(lab[-1]) | set(lab[:, 0]) | set(lab[:, -1])
        sizes = ndimage.sum(np.ones_like(lab), lab, range(n + 1))
        back = np.isin(lab, [i for i in range(1, n + 1) if i in border or sizes[i] > (250 if grid else 1500)])
        fg = ndimage.binary_opening(~back, np.ones((5, 5)))
        groups, _ = ndimage.label(ndimage.binary_dilation(fg, iterations=3))
        for i, sl in enumerate(ndimage.find_objects(groups)):
            if (groups[sl] == i + 1).sum() > 500:
                rgba = np.dstack([s[sl], (fg[sl] & (groups[sl] == i + 1)) * 255]).astype("uint8")
                items.append(Image.fromarray(rgba, "RGBA"))
    return items

def fit(im, size, soft_shadow):
    if soft_shadow:  # bayangan abu-abu bawaan lembar dibuat tembus pandang
        a = np.array(im).astype(int); rgb = a[..., :3]
        grey = (rgb.max(2) - rgb.min(2) < 30) & (rgb.min(2) > 118) & (a[..., 3] > 0)
        grey[: int(a.shape[0] * 0.74)] = False
        a[grey] = (20, 24, 40, 70)
        im = Image.fromarray(a.astype("uint8"), "RGBA")
    im = im.crop(im.getbbox()); k = size / max(im.size)
    small = im.convert("RGBa").resize((max(1, round(im.width * k)), max(1, round(im.height * k))), Image.BOX).convert("RGBA")
    a = np.array(small)
    a[..., 3] = np.where(a[..., 3] > 150, 255, np.where(a[..., 3] > 40, 70, 0))
    return Image.fromarray(a, "RGBA")

def props():
    cache, manifest = _cache, {}
    soft = ("pohon", "semak", "palem", "jerami", "plang", "bunga", "kaktus", "cemara", "bakau", "pakis", "gelagah", "tunggul")
    for row in P.replace("\n", "|").split("|"):
        name, board, index, size, block = row.split()
        cache.setdefault(board, segment(board))
        fit(cache[board][int(index)], int(size), name.startswith(soft)).save(OUT + name + ".png")
        manifest[name] = int(block)
    trio = cache["tebing"][3]  # tiga cemara menempel: bagi tiga
    for i, name in enumerate(["cemara", "cemara_2", "cemara_salju"]):
        part = trio.crop((i * trio.width // 3, 0, (i + 1) * trio.width // 3, trio.height))
        fit(part, 112, True).save(OUT + name + ".png"); manifest[name] = 20
    json.dump(manifest, open(OUT + "props.json", "w"), indent=1)

def cut(board, box, grid=False):
    """Potong satu benda dari kotak tertentu (latar krem dibuang)."""
    x0, y0, x1, y1 = box
    s = load(board)[y0:y1, x0:x1]
    edge = np.concatenate([s[0], s[-1], s[:, 0], s[:, -1]])
    cream = np.median(edge[edge.min(1) > 180], axis=0)
    bg = np.abs(s - cream).max(2) < 26
    lab, n = ndimage.label(bg)
    border = set(lab[0]) | set(lab[-1]) | set(lab[:, 0]) | set(lab[:, -1])
    sizes = ndimage.sum(np.ones_like(lab), lab, range(n + 1))
    back = np.isin(lab, [i for i in range(1, n + 1) if i in border or sizes[i] > (250 if grid else 1500)])
    fg = ndimage.binary_opening(~back, np.ones((5, 5)))
    groups, _ = ndimage.label(ndimage.binary_dilation(fg, iterations=3))
    best, best_id, best_area = None, 0, 0
    for i, sl in enumerate(ndimage.find_objects(groups)):
        area = int((groups[sl] == i + 1).sum())
        if area > best_area and area > 500:
            best, best_id, best_area = sl, i + 1, area
    rgba = np.dstack([s[best], (fg[best] & (groups[best] == best_id)) * 255]).astype("uint8")
    return Image.fromarray(rgba, "RGBA")

def extras():
    """Benda yang diambil dari kotak gambar langsung, bukan daftar potongan papan."""
    manifest = json.load(open(OUT + "props.json"))
    fit(cut("danau", (2370, 350, 2530, 455), True), 76, False).save(OUT + "perahu.png"); manifest["perahu"] = 0
    fit(cut("tebing", (1880, 625, 1985, 890)), 96, False).save(OUT + "tangga.png"); manifest["tangga"] = 0
    # Mulut gua dari contoh peta tebing: bingkai kayu dan lubang gelap sudah satu kotak bersih.
    gua = Image.open(SRC + "1128505.jpg").convert("RGBA").crop((640, 988, 784, 1102))
    fit(gua, 112, False).save(OUT + "gua.png"); manifest["gua"] = 0
    json.dump(manifest, open(OUT + "props.json", "w"), indent=1)

# ---------- Medan ----------
def sample(board, box):
    """Warna dasar dan cap detail (rumput, riak, kerikil) dari petak gambar asli."""
    x0, y0, x1, y1 = box; s = load(board)[y0:y1, x0:x1]
    line = (s.min(2) > 200) & (s.max(2) - s.min(2) < 45) if board != "gurun" else (s.min(2) > 215)
    line = ndimage.binary_dilation(line, iterations=3)
    base = np.median(s[~line], axis=0)
    diff = (np.abs(s - base).max(2) > 20) & ~line
    lab, _ = ndimage.label(ndimage.binary_dilation(diff))
    stamps = []
    for i, sl in enumerate(ndimage.find_objects(lab)):
        h, w = sl[0].stop - sl[0].start, sl[1].stop - sl[1].start
        if 5 <= h <= 60 and 5 <= w <= 60 and not line[sl].any():
            rgba = np.dstack([s[sl], ((lab[sl] == i + 1) & diff[sl]) * 255]).astype("uint8")
            st = Image.fromarray(rgba, "RGBA")
            stamps.append(st.resize((max(2, round(w * 0.3)), max(2, round(h * 0.3))), Image.BOX))
    return base, stamps

def texture(src, color, count, seed):
    """Tekstur 96x96 (3x3 ubin) yang tersambung mulus."""
    base, stamps = src
    if color is not None:
        target = np.array([int(color[i:i+2], 16) for i in (1, 3, 5)])
    else:
        target = base
    im = np.tile(target, (96, 96, 1)).astype(float)
    r = random.Random(seed)
    for _ in range(count if stamps else 0):
        st = r.choice(stamps)
        if r.random() < 0.5: st = st.transpose(Image.FLIP_LEFT_RIGHT)
        a = np.array(st).astype(float); x, y = r.randrange(96), r.randrange(96)
        ys, xs = (np.arange(a.shape[0]) + y) % 96, (np.arange(a.shape[1]) + x) % 96
        al = a[..., 3:] / 255.0
        detail = target + (a[..., :3] - base) * 0.8
        im[np.ix_(ys, xs)] = im[np.ix_(ys, xs)] * (1 - al) + detail * al
    return np.clip(im, 0, 255)

GRASS = sample("padang", (1060,150,1670,740)); WATER = sample("danau", (1080,390,1360,660))
SAND = sample("gurun", (250,700,750,1050)); JUNGLE = sample("rimba", (1110,420,1340,640))
SWAMP = sample("rawa", (1110,420,1340,640)); STONE = sample("tebing", (1250,420,1630,690))
FACE = Image.open(SRC + "1128505.jpg").convert("RGB").crop((1240,270,1700,375)).resize((96, 22), Image.BOX)
# peringkat lapisan: 0 laut dalam, 1 air, 2 pantai, 3 tanah, 4 subur, 5 rimba, 6 rawa, 7 tinggi, 8 tebing
TYPE_RANK = [0, 1, 2, 3, 4, 7, 8, 5, 1, 6]
BIOME = {
 "hutan": [(WATER,"#1c5f86",26), (WATER,"#2f8aa6",30), (SAND,"#dcc184",26), (GRASS,"#6b9f45",46), (GRASS,"#56893c",70),
           (JUNGLE,"#3a6a35",60), (SWAMP,"#4c5e3a",50), (STONE,"#8d9168",40), (STONE,"#928270",60)],
 "gurun": [(WATER,"#22707c",20), (WATER,"#3da3a8",24), (SAND,"#efdcae",22), (SAND,None,30), (SAND,"#cfa466",40),
           (GRASS,"#a89c52",40), (SWAMP,"#8a7a4a",30), (SAND,"#bd7a4a",34), (STONE,"#94543a",50)],
 "es": [(WATER,"#27477a",18), (WATER,"#5b8fc0",22), (SAND,"#cfe4f1",18), (SAND,"#edf4fc",22), (GRASS,"#d3e6ea",30),
        (GRASS,"#a9cbd2",46), (SWAMP,"#9db8c0",30), (STONE,"#bac5de",30), (STONE,"#8797bd",50)],
}
yy, xx = np.mgrid[-4:36, -4:36] + 0.5
def wobble(seed, cycles, amp):
    r = random.Random(seed)
    n = sum(np.sin(2*np.pi*(r.randint(-cycles, cycles)*xx + r.randint(1, cycles)*yy)/32 + r.random()*6.3) for _ in range(4))
    return n / 4 * amp

def shape(mask, rank, variant):
    """Bidang melengkung dari 4 sudut (kiri-atas 1, kanan-atas 2, kiri-bawah 4, kanan-bawah 8)."""
    u, v = np.clip(xx / 32, 0, 1), np.clip(yy / 32, 0, 1)
    c = [(mask >> i) & 1 for i in range(4)]
    f = c[0]*(1-u)*(1-v) + c[1]*u*(1-v) + c[2]*(1-u)*v + c[3]*u*v
    grassy = rank in (3, 4, 5, 6)
    n = wobble(rank, 2, 0.13) + (wobble(rank + 40, 7, 0.07) if grassy else 0)
    n = n + wobble(rank * 9 + variant, 3, 0.16) * np.clip(np.sin(np.pi * u) * np.sin(np.pi * v), 0, 1)
    return f + n > 0.5

def terrain(biome, spec):
    atlas = np.zeros((13 * 9 * 32, 16 * 32, 4), "uint8")
    tex = [texture(src, color, count, 11 + i) for i, (src, color, count) in enumerate(spec)]
    face = np.array(FACE).astype(float)
    if biome == "gurun": face = face * np.array([1.08, 0.82, 0.66])
    if biome == "es": face = face * 0.35 + np.array([150, 178, 214]) * 0.65
    for code in range(13):  # 9..12 = peringkat 3..6 dengan bantaran tanah di tepi air
        rank = code if code < 9 else code - 6
        for pos in range(9):
            px, py = pos % 3 * 32, pos // 3 * 32
            block = tex[rank][py:py+32, px:px+32]
            for mask in range(1, 16):
                out = np.zeros((32, 32, 4))
                m = shape(mask, rank, pos) if mask < 15 else np.ones((40, 40), bool)
                inner = m[4:36, 4:36]
                if mask < 15 and rank > 0:
                    near = ndimage.binary_dilation(m, iterations=3)[4:36, 4:36] & ~inner
                    if rank == 2:    # buih di tepi air
                        out[near] = (214, 240, 250, 210)
                    elif rank == 8:  # dinding tebing di bawah bibir
                        below = np.zeros_like(m)
                        for d in range(1, 15): below[d:] |= m[:-d]
                        wall = below[4:36, 4:36] & ~inner
                        rows = np.clip(np.cumsum(wall, axis=0) - 1, 0, 13)
                        out[wall, :3] = face[rows[wall], np.nonzero(wall)[1] + px]; out[wall, 3] = 255
                        foot = ndimage.binary_dilation(below, iterations=2)[4:36, 4:36] & ~wall & ~inner
                        out[foot] = (15, 18, 30, 90)
                    elif code >= 9:  # bantaran: dinding tanah pendek di bawah bibir rumput
                        below = np.zeros_like(m)
                        for d in range(1, 9): below[d:] |= m[:-d]
                        wall = below[4:36, 4:36] & ~inner
                        rows = np.clip(np.cumsum(wall, axis=0) - 1, 0, 7)
                        out[near] = (60, 40, 30, 200)
                        out[wall, :3] = face[rows[wall] + 6, np.nonzero(wall)[1] + px]; out[wall, 3] = 255
                        foam = ndimage.binary_dilation(below, iterations=2)[4:36, 4:36] & ~wall & ~inner
                        out[foam] = (214, 240, 250, 190)
                    else:            # bayangan lembut
                        shadow = np.zeros_like(m); shadow[3:] = m[:-3]
                        out[(shadow[4:36, 4:36] | near) & ~inner] = (15, 30, 25, 60)
                out[inner, :3] = block[inner]; out[inner, 3] = 255
                if mask < 15 and rank > 1:
                    rim = inner & ~ndimage.binary_erosion(m, iterations=2)[4:36, 4:36]
                    out[rim, :3] = block[rim] * (0.9 if rank == 2 else 0.68)
                row = code * 9 + pos
                atlas[row*32:row*32+32, mask*32:mask*32+32] = out
        # papan jembatan pada kolom 0 baris pertama tiap peringkat (kolom 0 tidak dipakai mask)
    # Papan jembatan dari jembatan kayu asli (lembar sungai, potongan 11).
    if "sungai" not in _cache:
        _cache["sungai"] = segment("sungai")
    bridge = _cache["sungai"][11]
    plank = np.array(bridge.crop((40, 40, 170, 100)).convert("RGBa").resize((32, 32), Image.BOX).convert("RGBA"))
    plank[..., 3] = 255
    atlas[:32, :32] = plank
    Image.fromarray(atlas, "RGBA").save(OUT + f"terrain_{biome}.png", optimize=True)
    means = ["#%02x%02x%02x" % tuple(int(v) for v in tex[k].mean((0, 1))) for k in range(9)]
    return [means[TYPE_RANK[t]] if t != 8 else "#84583a" for t in range(10)]

if __name__ == "__main__":
    for f in os.listdir(OUT):
        os.remove(OUT + f)
    props()
    extras()
    json.dump({b: terrain(b, s) for b, s in BIOME.items()}, open(OUT + "colors.json", "w"), indent=1)
    print("selesai", len(os.listdir(OUT)))
