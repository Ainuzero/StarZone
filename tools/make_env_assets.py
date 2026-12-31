#!/usr/bin/env python3
"""Aset lingkungan sementara (deterministik). Ganti PNG di assets/env/ dengan aset lebih bagus, ukuran sama."""
import random, math
from PIL import Image, ImageDraw
OUT = "assets/env/"
INK = (20, 24, 36, 255)

def stars():
    r = random.Random(7); im = Image.new("RGB", (512, 512), (7, 10, 22))
    neb = Image.new("RGB", (16, 16))
    neb.putdata([r.choice([(7,10,22),(7,10,22),(16,14,38),(10,22,40),(22,12,34)]) for _ in range(256)])
    t = Image.new("RGB", (48, 48))
    for x in range(3):
        for y in range(3): t.paste(neb, (x*16, y*16))
    im = t.resize((1536, 1536), Image.BICUBIC).crop((512, 512, 1024, 1024))
    d = ImageDraw.Draw(im)
    for i in range(520):
        x, y = r.randrange(510), r.randrange(510); c = r.randrange(90, 256); s = 1 if i % 17 == 0 else 0
        d.rectangle([x, y, x+s, y+s], fill=(c, c, min(255, c+25)))
    im.save(OUT + "stars.png")

def ground(name, base, seed):
    r = random.Random(seed); im = Image.new("RGB", (64, 64), base); px = im.load()
    for _ in range(46):
        cx, cy, k, rad = r.randrange(64), r.randrange(64), r.choice([-14, -8, 8, 12]), r.randrange(1, 5)
        for x in range(-rad, rad+1):
            for y in range(-rad, rad+1):
                if x*x + y*y*2 <= rad*rad:
                    px[(cx+x) % 64, (cy+y) % 64] = tuple(max(0, min(255, v+k)) for v in base)
    im.resize((128, 128), Image.NEAREST).save(OUT + name)

def shape(name, w, h, polys):
    im = Image.new("RGBA", (w, h)); d = ImageDraw.Draw(im)
    for pts, col in polys: d.polygon(pts, fill=col, outline=INK)
    im.resize((w*2, h*2), Image.NEAREST).save(OUT + name)

def rock(name, c):
    k = lambda n: tuple(max(0, min(255, v+n)) for v in c) + (255,)
    shape(name, 32, 26, [([(2,20),(6,9),(14,3),(24,6),(30,18),(24,24),(8,24)], k(0)),
                         ([(6,9),(14,3),(24,6),(17,12),(10,13)], k(30)), ([(17,12),(24,6),(30,18),(24,24),(18,22)], k(-28))])

def crystal(name, c):
    k = lambda n: tuple(max(0, min(255, v+n)) for v in c) + (255,)
    shape(name, 28, 32, [([(3,28),(6,14),(10,10),(12,28)], k(-30)), ([(9,28),(10,9),(15,1),(20,9),(19,28)], k(0)),
                         ([(15,1),(20,9),(19,28),(15,28)], k(40)), ([(18,28),(20,17),(25,14),(26,28)], k(-10))])

def plant(name, c):
    k = lambda n: tuple(max(0, min(255, v+n)) for v in c) + (255,)
    shape(name, 28, 28, [([(12,26),(2,12),(8,10),(14,22)], k(-25)), ([(16,26),(26,10),(19,9),(14,22)], k(-5)),
                         ([(11,26),(10,6),(14,1),(18,6),(17,26)], k(25))])

stars()
shape("ruin.png", 48, 40, [([(3,38),(6,10),(13,8),(14,38)], (148,140,128,255)), ([(34,38),(35,14),(40,6),(45,38)], (132,124,116,255)),
    ([(12,38),(14,30),(34,30),(36,38)], (112,106,100,255)), ([(18,30),(20,16),(24,12),(28,16),(30,30)], (160,152,138,255)),
    ([(22,19),(24,16),(26,19),(24,25)], (90,230,220,255))])
for i, (biome, base, rk, cr, pl) in enumerate([
        ("hutan", (62,104,74), (112,118,104), (90,230,200), (110,190,80)),
        ("gurun", (168,112,70), (146,88,62), (250,190,60), (170,150,70)),
        ("es", (150,178,204), (116,134,170), (180,140,250), (120,210,220))]):
    ground(f"ground_{biome}.png", base, i+1); rock(f"rock_{biome}.png", rk)
    crystal(f"crystal_{biome}.png", cr); plant(f"plant_{biome}.png", pl)
W=(222,228,238,255); G=(150,162,180,255); O=(224,122,36,255); B=(90,200,240,255)
shape("lander.png", 80, 72, [([(8,66),(18,44),(24,48),(16,68)], G), ([(72,66),(62,44),(56,48),(64,68)], G),
    ([(18,52),(20,22),(32,6),(48,6),(60,22),(62,52),(52,58),(28,58)], W), ([(28,22),(34,13),(46,13),(52,22),(50,30),(30,30)], B),
    ([(19,38),(61,38),(61,44),(19,44)], O), ([(34,44),(46,44),(46,58),(34,58)], G)])
# Peta kapal: latar hitam di luar lambung dibuat transparan agar bintang terlihat.
m = Image.open("assets/ship/apollo01_interior.jpg").convert("RGB")
key = (255, 0, 255)
for p in [(0,0), (m.width-1,0), (0,m.height-1), (m.width-1,m.height-1), (m.width//2,0), (m.width//2,m.height-1)]:
    ImageDraw.floodfill(m, p, key, thresh=38)
a = m.convert("RGBA")
a.putdata([(0,0,0,0) if q[:3] == key else q for q in a.getdata()])
a.save("assets/ship/apollo01_cutout.png", optimize=True)
# Rak hidroponik
shape("rack.png", 40, 36, [([(2,2),(38,2),(38,34),(2,34)], (96,108,128,255)), ([(5,5),(35,5),(35,9),(5,9)], (200,130,240,255)),
    ([(5,20),(35,20),(35,24),(5,24)], (200,130,240,255))] + [([(x,18),(x+3,11),(x+6,18)], (100,210,100,255)) for x in (6,15,24)]
    + [([(x,32),(x+3,26),(x+6,32)], (140,220,90,255)) for x in (6,15,24)])
