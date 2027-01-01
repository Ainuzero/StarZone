#!/usr/bin/env python3
"""Potong lembar bioma di assets/reference/biome menjadi benda dan atlas ubin di assets/env/pack."""
import json, random
from collections import deque
from PIL import Image, ImageDraw, ImageFilter

SRC, OUT = "assets/reference/biome/", "assets/env/pack/"
sheets = {n: Image.open(SRC + n + ".jpg").convert("RGB") for n in ("sungai", "tebing", "rimba", "gurun")}

NOW = ""

def cut(sheet, box, size):
    """Buang latar krem/garis kisi dari tepi, pangkas, lalu kecilkan agar sisi terpanjang = size."""
    im = sheets[sheet].crop(box); w, h = im.size; px = im.load()
    if sheet == "rimba":    # krem, garis kisi abu-abu, dan bayangannya
        bg = lambda c: min(c) > 105 and max(c) - min(c) < 48
    elif "salju" in NOW:    # salju kebiruan harus utuh; hanya krem (merah > biru)
        bg = lambda c: min(c) > 150 and c[0] - c[2] > 22 and max(c) - min(c) < 90
    else:
        bg = lambda c: min(c) > 148 and max(c) - min(c) < 56
    seen = bytearray(w * h); q = deque()
    for x in range(w): q += [(x, 0), (x, h - 1)]
    for y in range(h): q += [(0, y), (w - 1, y)]
    while q:
        x, y = q.popleft()
        if 0 <= x < w and 0 <= y < h and not seen[y * w + x] and bg(px[x, y]):
            seen[y * w + x] = 1
            q += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    if sheet == "rimba":  # celah kisi di antara sulur juga dibuang
        for y in range(h):
            for x in range(w):
                if bg(px[x, y]): seen[y * w + x] = 1
    a = im.convert("RGBA"); a.putalpha(Image.frombytes("L", (w, h), bytes(0 if s else 255 for s in seen)))
    # Buang serpihan kecil (sisa garis kisi atau potongan benda tetangga).
    alpha = a.getchannel("A").load(); done = set(); parts = []
    for y in range(h):
        for x in range(w):
            if alpha[x, y] and (x, y) not in done:
                part = [(x, y)]; done.add((x, y)); k = 0
                while k < len(part):
                    cx, cy = part[k]; k += 1
                    for n in ((cx+1, cy), (cx-1, cy), (cx, cy+1), (cx, cy-1)):
                        if 0 <= n[0] < w and 0 <= n[1] < h and n not in done and alpha[n]:
                            done.add(n); part.append(n)
                parts.append(part)
    biggest = max(map(len, parts)); out = a.load()
    for p in parts:
        if len(p) < biggest * 0.04:
            for xy in p: out[xy] = (0, 0, 0, 0)
    a = a.crop(a.getbbox()); k = size / max(a.size)
    a = a.resize((max(1, round(a.width * k)), max(1, round(a.height * k))), Image.LANCZOS)
    a.putalpha(a.getchannel("A").point(lambda v: 255 if v > 110 else 0))
    if sheet == "rimba":    # sisa garis kisi tipis
        px = a.load()
        for y in range(a.height):
            for x in range(a.width):
                c = px[x, y]
                if c[3] and min(c[:3]) > 72 and max(c[:3]) - min(c[:3]) < 34: px[x, y] = (0, 0, 0, 0)
    return a

# nama: (lembar, kotak, ukuran, lebar tabrakan; 0 = tidak menghalangi)
PROPS = {
 "batu_1": ("sungai", (2180,292,2292,412), 44, 34), "batu_2": ("sungai", (2326,298,2504,412), 62, 52),
 "batu_3": ("sungai", (2178,428,2342,546), 56, 46), "kayu": ("sungai", (1866,434,2154,542), 96, 84),
 "gelagah": ("sungai", (1866,555,1982,720), 52, 0), "teratai": ("sungai", (2336,586,2506,708), 44, 0),
 "cemara": ("tebing", (2153,276,2264,452), 112, 22), "cemara_salju": ("tebing", (2384,276,2486,452), 112, 22),
 "semak_1": ("tebing", (2163,474,2262,564), 40, 0), "batu_tumpuk": ("tebing", (2162,172,2288,268), 52, 40),
 "papan": ("tebing", (2390,474,2468,564), 34, 14), "peti": ("tebing", (1176,806,1226,845), 28, 20),
 "pohon_raksasa": ("rimba", (1452,246,1734,588), 176, 46), "palem": ("rimba", (1452,612,1590,822), 112, 16),
 "semak_rimba": ("rimba", (1626,642,1802,797), 56, 34), "tunggul": ("rimba", (2118,482,2322,642), 56, 36),
 "pakis": ("rimba", (2356,478,2498,642), 48, 0), "pakis_2": ("rimba", (1812,846,2014,1002), 52, 0),
 "jamur": ("rimba", (2316,848,2394,908), 24, 0), "genangan": ("rimba", (2212,936,2304,996), 30, 0),
 "serasah": ("rimba", (2116,844,2212,908), 30, 0),
 "kaktus_bulat": ("gurun", (1448,493,1527,582), 30, 18), "kaktus": ("gurun", (1556,426,1652,582), 84, 18),
 "kaktus_2": ("gurun", (1556,610,1654,782), 92, 18), "pohon_mati": ("gurun", (1772,450,1940,668), 100, 20),
 "batu_gurun": ("gurun", (2022,460,2240,590), 64, 52), "batu_gurun_2": ("gurun", (2024,614,2258,784), 80, 64),
 "oasis": ("gurun", (2215,478,2542,792), 160, 110), "pilar": ("gurun", (1700,590,1782,792), 88, 26),
 "pilar_roboh": ("gurun", (1788,680,1912,784), 56, 44), "tulang": ("gurun", (1455,922,1598,1050), 36, 0),
 "kerikil": ("gurun", (1625,942,1750,1032), 30, 0), "retak": ("gurun", (2205,928,2424,1054), 56, 0),
}
manifest = {}
for name, (sheet, box, size, block) in PROPS.items():
    NOW = name
    cut(sheet, box, size).save(OUT + name + ".png")
    manifest[name] = block
json.dump(manifest, open(OUT + "props.json", "w"), indent=1)

# ---------- Ubin 32 px ----------
def patch(sheet, box, v):
    """Variasi v dari tekstur, tepinya dilunakkan ke warna rata-rata agar sambungan halus."""
    im = sheets[sheet].crop(box); w, h = im.size; s = min(w, h, 84)
    r = random.Random(v * 31 + box[0])
    x, y = r.randint(0, w - s), r.randint(0, h - s)
    t = im.crop((x, y, x + s, y + s)).resize((32, 32), Image.BOX)
    mean = t.resize((1, 1), Image.BOX).getpixel((0, 0))
    m = Image.new("L", (32, 32), 0); ImageDraw.Draw(m).rectangle((3, 3, 28, 28), fill=255)
    return Image.composite(t, Image.new("RGB", (32, 32), mean), m.filter(ImageFilter.GaussianBlur(2))).convert("RGBA")

def tint(t, color):
    """Pakai detail terang-gelap tekstur dengan warna lain (planet es dan warna tambahan)."""
    c = tuple(int(color[i:i+2], 16) for i in (1, 3, 5)); g = t.convert("L")
    mean = sum(g.tobytes()) / 1024
    out = Image.new("RGBA", (32, 32))
    out.putdata([tuple(max(0, min(255, int(k + (v - mean) * 0.55))) for k in c) + (255,) for v in g.tobytes()])
    return out

GRASS = ("sungai", (962,418,1058,508)); WATER = ("sungai", (958,916,1052,952)); SAND = ("gurun", (356,740,495,865))
JUNGLE = ("rimba", (1060,450,1150,540)); DIRT = ("rimba", (1042,928,1122,972)); ROCK = ("tebing", (1070,350,1390,590))
FACE = sheets["tebing"].crop((1052,228,1464,322)); DUNE_FACE = sheets["gurun"].crop((355,462,485,502))
# urutan jenis: laut dalam, air, pantai, tanah, subur, tinggi, tebing, rimba, jembatan
BIOME = {
 "hutan": [(WATER,"#1d5c96"), (WATER,None), (SAND,"#dcc184"), (GRASS,None), (GRASS,"#4f8a34"), (ROCK,"#8b8a68"), (ROCK,None), (GRASS,"#386c37"), (DIRT,"#8a5a32")],
 "gurun": [(WATER,"#256a78"), (WATER,"#3f9aa0"), (SAND,"#eeddb0"), (SAND,None), (SAND,"#c9a262"), (SAND,"#b9744a"), (ROCK,"#8a4a34"), (GRASS,"#9c9448"), (DIRT,"#8a5a32")],
 "es": [(WATER,"#24406e"), (WATER,"#4d7fb0"), (SAND,"#d3e8f4"), (SAND,"#eaf2fb"), (GRASS,"#b7d8dc"), (ROCK,"#b4bfd8"), (ROCK,"#8393ba"), (JUNGLE,"#8fbcc4"), (DIRT,"#8a6a52")],
}
means = {}
for biome, types in BIOME.items():
    base = Image.new("RGBA", (128, 32 * 9))
    for t, (src, color) in enumerate(types):
        for v in range(4):
            tile = patch(*src, v)
            if color: tile = tint(tile, color)
            if t == 8:  # papan jembatan
                d = ImageDraw.Draw(tile)
                for y in range(0, 32, 8): d.line((0, y, 31, y), fill=(70, 42, 24, 255), width=2)
            base.paste(tile, (v * 32, t * 32))
        means.setdefault(biome, []).append("#%02x%02x%02x" % base.crop((0, t*32, 128, t*32+32)).convert("RGB").resize((1,1), Image.BOX).getpixel((0,0)))
    base.save(OUT + f"tiles_{biome}.png")

    # Lapisan tepi, 16 kombinasi tetangga: atas=1, kanan=2, bawah=4, kiri=8.
    edge = Image.new("RGBA", (16 * 32, 3 * 32))
    grass = patch(*types[3][0], 1); grass = tint(grass, types[3][1]) if types[3][1] else grass
    face_src = DUNE_FACE if biome == "gurun" else FACE
    face = face_src.crop((0, 0, face_src.height * 2, face_src.height)).resize((32, 16), Image.BOX).convert("RGBA")
    if biome == "es": face = Image.blend(face, Image.new("RGBA", face.size, (150, 180, 220, 255)), 0.55)
    foam = (205, 236, 250, 255); lip = tuple(int(means[biome][3][i:i+2], 16) for i in (1,3,5))
    dark = tuple(v * 6 // 10 for v in lip) + (255,)
    r = random.Random(5)
    for m in range(16):
        # baris 0: tepi air (tetangga darat)
        w = Image.new("RGBA", (32, 32)); d = ImageDraw.Draw(w)
        if m & 1:
            w.paste(face.resize((32, 11)), (0, 0)); d.rectangle((0, 0, 31, 2), fill=lip + (255,))
            d.line((0, 11, 31, 11), fill=foam, width=2)
        for bit, rect, line in ((4, (0,28,31,31), (0,27,31,27)), (8, (0,0,3,31), (4,0,4,31)), (2, (28,0,31,31), (27,0,27,31))):
            if m & bit: d.rectangle(rect, fill=lip + (255,)); d.line(line, fill=foam, width=1)
        edge.paste(w, (m * 32, 0), w)
        # baris 1: tebing (tetangga bukan tebing)
        c = Image.new("RGBA", (32, 32)); d = ImageDraw.Draw(c)
        if m & 4:  # dinding tebing setinggi hampir satu ubin
            c.paste(face.resize((32, 13)), (0, 5)); c.paste(face.resize((32, 13)), (0, 18))
            d.rectangle((0, 2, 31, 5), fill=lip + (255,)); d.line((0, 31, 31, 31), fill=(40,28,20,255), width=2)
        for bit, rect in ((1, (0,0,31,3)), (8, (0,0,3,31)), (2, (28,0,31,31))):
            if m & bit: d.rectangle(rect, fill=dark)
        edge.paste(c, (m * 32, 32), c)
        # baris 2: rumbai rumput menjorok ke pasir
        f = Image.new("RGBA", (32, 32))
        for bit, side in ((1, 0), (2, 1), (4, 2), (8, 3)):
            if not m & bit: continue
            depth = 4
            for i in range(32):
                depth = max(2, min(8, depth + r.choice((-2, -1, 0, 1, 2))))
                for k in range(depth):
                    xy = [(i, k), (31 - k, i), (i, 31 - k), (k, i)][side]
                    f.putpixel(xy, dark if k == depth - 1 else grass.getpixel(xy))
        edge.paste(f, (m * 32, 64), f)
    edge.save(OUT + f"edges_{biome}.png")
json.dump(means, open(OUT + "colors.json", "w"), indent=1)
print(means)
