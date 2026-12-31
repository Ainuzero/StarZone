#!/usr/bin/env python3
"""v0.4: potongan bongkar pasang dan denah awal 4+4 ruang, ubin, perabot, dan UI dari lembar aset pemilik. Jalankan dari root."""
import os, random
from PIL import Image, ImageDraw, ImageFilter
import numpy as np
from scipy import ndimage

import json, cv2
os.makedirs('assets/ship/parts', exist_ok=True)
parts, layout = {}, []
def part(name, img, x, y, kind, label, action='', foot=None):
    if name not in parts:
        img.save('assets/ship/parts/%s.png' % name)
        if foot is None:
            foot = [0, 0, img.width, img.height] if kind == 'wall' else ([0, 0, 0, 0] if kind != 'furn' else [0, round(img.height*.3), img.width, round(img.height*.7)])
        parts[name] = dict(kind=kind, label=label, action=action, foot=foot, w=img.width, h=img.height)
    layout.append([name, x, y])
def scaled(spr, w=None, h=None):
    s = w / spr.width if w else h / spr.height
    return spr.resize((round(spr.width*s), round(spr.height*s)), Image.LANCZOS)
def F(name, label, spr, x, y, w=None, h=None, action='', solid=.7):
    im = scaled(spr, w, h) if (w or h) else spr
    part(name, im, x, y, 'furn', label, action, [0, round(im.height*(1-solid)), im.width, round(im.height*solid)])
def flat(p):
    im = Image.open(p).convert('RGBA'); w = Image.new('RGBA', im.size, 'white'); w.alpha_composite(im); return w.convert('RGB')

R = 'assets/reference/'
base = Image.open(R + 'apollo01_base_v03.png').convert('RGBA')
work = flat(R + 'sheet_workshop_medical.png')
bath = flat(R + 'sheet_bath_bed.png')
floor = Image.open(R + 'sheet_floor_wall.png').convert('RGBA')
m = base.copy()
block = []

def cut(img):
    """Latar putih yang tersambung ke tepi dijadikan transparan."""
    a = np.array(img.convert('RGB')).astype(int)
    lab, _ = ndimage.label(a.min(axis=2) > 243)
    edge = set(lab[0]) | set(lab[-1]) | set(lab[:, 0]) | set(lab[:, -1])
    sizes = np.bincount(lab.ravel())
    out = np.isin(lab, [i for i in range(1, len(sizes)) if i in edge or sizes[i] > 600 and img.tag_holes])
    rgba = img.convert('RGBA'); rgba.putalpha(Image.fromarray(np.where(out, 0, 255).astype('uint8')))
    return rgba.crop(rgba.getbbox())

def cell(sheet, box, holes=False):
    c = sheet.crop(box); c.tag_holes = holes
    return cut(c)

bench = cell(work, (0, 0, 490, 440), True)
crates = cell(work, (0, 520, 490, 920))
crates2 = cell(work, (990, 520, 1480, 920))
shelf = cell(work, (0, 1040, 490, 1500), True)
pod_v = cell(work, (80, 1560, 440, 2030))
pod_h = cell(work, (1040, 1660, 1520, 1960))
toilet = cell(bath, (170, 80, 320, 360))        # tanpa tisu
sink = cell(bath, (160, 450, 340, 775))
shower = cell(bath, (130, 830, 380, 1220))
beds = cell(bath, (80, 1280, 420, 1610))
bed = beds.crop((0, 0, beds.width // 2, beds.height))
locker = cell(bath, (120, 1660, 390, 2020))

def room_crop(box):  # perabot dari peta lama, tepi dibulatkan
    c = base.crop(box)
    k = Image.new('L', c.size); ImageDraw.Draw(k).rounded_rectangle((0, 0, c.width - 1, c.height - 1), 10, fill=255)
    c.putalpha(k); return c


def draw(w, h, fn):
    im = Image.new('RGBA', (w, h)); fn(ImageDraw.Draw(im)); return im
def tiles(w, h, col, line, step=28):
    def f(d):
        d.rectangle((0, 0, w, h), fill=col)
        for x in range(0, w, step): d.line((x, 0, x, h), fill=line)
        for y in range(0, h, step): d.line((0, y, w, y), fill=line)
    return draw(w, h, f)
def repeat(src, w, h):
    im = Image.new('RGBA', (w, h))
    for x in range(0, w, src.width):
        for y in range(0, h, src.height): im.paste(src, (x, y))
    return im
def grab(name, label, box, action=''):
    """Potong perabot dari gambar asli dengan latar dibuang."""
    pad = 5; x0, y0, x1, y1 = box
    c = np.array(base.crop((x0-pad, y0-pad, x1+pad, y1+pad)).convert('RGB'))
    mask = np.zeros(c.shape[:2], np.uint8)
    bg, fg = np.zeros((1, 65)), np.zeros((1, 65))
    cv2.grabCut(c, mask, (pad-1, pad-1, x1-x0+2, y1-y0+2), bg, fg, 5, cv2.GC_INIT_WITH_RECT)
    a = np.where((mask == 1) | (mask == 3), 255, 0).astype('uint8')
    a = ndimage.binary_fill_holes(a > 0).astype('uint8')*255
    if a[pad:-pad, pad:-pad].mean() < 0.55*255:  # GrabCut gagal: pakai potongan bersudut bulat
        k = Image.new('L', (a.shape[1], a.shape[0])); ImageDraw.Draw(k).rounded_rectangle((pad, pad, a.shape[1]-pad, a.shape[0]-pad), 14, fill=255); a = np.array(k)
    im = Image.fromarray(c).convert('RGBA'); im.putalpha(Image.fromarray(a))
    part(name, im, x0-pad, y0-pad, 'furn', label, action)

# ---- lantai ----
wet = floor.crop((60, 40, 420, 400)).resize((144, 144), Image.LANCZOS)
part('floor_corridor', repeat(base.crop((1140, 530, 1196, 586)), 1200, 118), 624, 500, 'floor', 'Lantai lorong')
part('floor_engine', repeat(base.crop((300, 560, 356, 616)), 400, 367), 218, 378, 'floor', 'Lantai mesin')
part('floor_cockpit', tiles(440, 375, '#dfe3e8', '#b9c1cc', 40), 1815, 370, 'floor', 'Lantai kokpit')
X = [636, 930, 1224, 1518]
for i, (name, col, line) in enumerate([('kru', '#cfd6de', '#aab3bf'), ('mc', '#d9d6cc', '#aab3bf'), ('pantry', '#d5d9e0', '#aab3bf'), ('rapat', '#3d4a5e', '#2f3a4c')]):
    part('floor_' + name, tiles(294, 165, col, line), X[i], 255, 'floor', 'Lantai ' + name)
for i, (name, col, line) in enumerate([('medis', '#dbe7e8', '#a8b8b4'), ('gudang', '#8b949e', '#47505e'), ('produksi', '#cfdccd', '#a8b8b4'), ('deploy', '#565f6e', '#47505e')]):
    part('floor_' + name, tiles(294, 237, col, line), X[i], 695, 'floor', 'Lantai ' + name)
for x in (826, 1120):
    part('floor_wet', repeat(wet, 104, 165), x, 255, 'floor', 'Ubin basah')
part('floor_wet_s', repeat(wet, 78, 165), 1440, 255, 'floor', 'Ubin basah kecil')

# ---- dinding & sekat ----
back = base.crop((1210, 172, 1260, 255)); wt = base.crop((980, 420, 1030, 502)); wb = base.crop((1335, 616, 1375, 695))
for x in X:
    part('wall_back', repeat(back, 294, 83), x, 172, 'wall', 'Dinding belakang')
    part('wall_top', repeat(wt, 119, 82), x, 420, 'wall', 'Dinding lorong atas')
    part('wall_top', repeat(wt, 119, 82), x+175, 420, 'wall', 'Dinding lorong atas')
    part('wall_bot', repeat(wb, 119, 79), x, 616, 'wall', 'Dinding lorong bawah')
    part('wall_bot', repeat(wb, 119, 79), x+175, 616, 'wall', 'Dinding lorong bawah')
    part('door', draw(56, 18, lambda d: d.rectangle((0, 0, 55, 17), fill='#8d9ab0', outline='#2d3646', width=2)), x+119, 456, 'door', 'Pintu')
    part('door', None, x+119, 653, 'door', 'Pintu')
def bar(w, h, fill, edge):
    return draw(w, h, lambda d: d.rectangle((0, 0, w-1, h-1), fill=fill, outline=edge, width=2))
for x in (632, 926, 1220, 1514, 1808):
    part('div_top', bar(8, 248, '#3a4556', '#1c2433'), x, 172, 'wall', 'Sekat tegak atas')
    part('div_bot', bar(8, 237, '#3a4556', '#1c2433'), x, 695, 'wall', 'Sekat tegak bawah')
for x in (821, 1117, 1436):
    part('glass', bar(9, 95, (150, 225, 235, 160), '#46556a'), x, 250, 'wall', 'Sekat kaca')
for x, y in ((612, 422), (612, 618), (1812, 422), (1812, 618)):
    part('bulkhead', bar(22, 83, '#66758a', '#222b3a'), x, y, 'wall', 'Sekat besar')

# ---- perabot atas ----
F('shower', 'Pancuran', shower, 868, 205, h=105, solid=.45); F('sink', 'Wastafel', sink, 834, 228, h=68, solid=.3)
F('toilet', 'Toilet', toilet, 884, 340, h=62, solid=.6)
F('bunk', 'Ranjang kru', beds, 644, 215, w=128, action='Crew Bed', solid=.75); F('locker', 'Lemari', locker, 650, 342, h=72, action='Wardrobe')
F('shower', 'Pancuran', shower, 1162, 205, h=105, solid=.45); F('sink', 'Wastafel', sink, 1128, 228, h=68, solid=.3); F('toilet', 'Toilet', toilet, 1178, 340, h=62, solid=.6)
F('bed', 'Ranjang Ryu', bed, 940, 225, h=130, action='Ryu Bed'); F('wardrobe', 'Lemari Ryu', locker, 1010, 200, h=100, action='Wardrobe', solid=.4)
F('desk', 'Meja komputer', room_crop((955, 220, 1050, 292)), 1055, 232, w=62, solid=.6)
F('kitchen', 'Meja dapur', room_crop((1545, 195, 1710, 295)), 1234, 200, w=146, solid=.55)
F('eva', 'Lemari baju EVA', locker, 1384, 200, h=92, action='EVA Locker', solid=.4)
F('dining', 'Meja makan', room_crop((1685, 322, 1796, 408)), 1236, 335, w=92, action='Pantry', solid=.6)
F('sink', 'Wastafel', sink, 1456, 228, h=68, solid=.3); F('toilet', 'Toilet', toilet, 1462, 345, h=60, solid=.6)
F('screen', 'Layar misi', room_crop((1505, 640, 1578, 682)), 1630, 188, w=80, solid=0)
F('briefing', 'Meja rapat', room_crop((1545, 725, 1710, 865)), 1600, 258, w=132, action='Meeting Table')
# ---- perabot bawah ----
def pad_draw(d):
    for r, c in ((74, '#1f2937'), (68, '#f5b321'), (56, '#1f2937'), (50, '#7c8797'), (30, '#566172'), (12, '#67e8f9')):
        d.ellipse((75-r, 75-r, 75+r, 75+r), fill=c)
part('deploy', draw(150, 150, pad_draw), 1591, 740, 'furn', 'Pintu lingkaran deploy', 'Deploy Pad', [0, 0, 0, 0])
part('hatch', bar(112, 30, '#1f2937', '#f5b321'), 1610, 908, 'furn', 'Palka darurat', '', [0, 0, 112, 30])
def plant(herb):
    def f(d):
        random.seed(4 + herb)
        d.rounded_rectangle((0, 0, 96, 44), 6, fill='#7c8797', outline='#222b3a', width=2); d.rectangle((5, 5, 91, 34), fill='#4a3426')
        for px in range(13, 90, 15):
            for _ in range(8):
                ox, oy = random.randint(-6, 6), random.randint(-7, 7)
                d.ellipse((px+ox-4, 19+oy-4, px+ox+4, 19+oy+4), fill=random.choice(['#4ade80', '#22c55e', '#15803d']))
            if not herb: d.ellipse((px-2, 17, px+3, 22), fill='#ef4444')
    return draw(97, 45, f)
for k in range(3): F('planter', 'Kebun tanaman', plant(False), 1232, 725+k*68, action='Hydro Rack')
F('herb', 'Kebun herbal', plant(True), 1414, 725, action='Hydro Rack'); F('herb', 'Kebun herbal', plant(True), 1414, 793, action='Hydro Rack')
def bio(d):
    d.rounded_rectangle((0, 0, 81, 77), 10, fill='#94a3b8', outline='#222b3a', width=3)
    d.rounded_rectangle((10, 6, 72, 52), 20, fill='#7dd3fc', outline='#222b3a', width=3)
    d.ellipse((24, 18, 58, 42), fill='#e0787c', outline='#9f3f4b', width=2); d.rectangle((14, 58, 46, 70), fill='#0f2233')
F('bio', 'Bioreaktor daging', draw(82, 78, bio), 1424, 848)
F('bench', 'Meja kerja', bench, 936, 672, w=112, action='Workshop', solid=.6); F('shelf', 'Rak barang', shelf, 1122, 680, w=92, solid=.65)
F('crates', 'Peti tumpuk', crates, 938, 852, w=86); F('crates_g', 'Peti hijau', crates2, 1128, 852, w=86)
F('scanpod', 'Pod pindai tubuh', pod_h, 642, 712, w=138, action='Body-Scan Pod', solid=.8); F('pod', 'Kapsul pemulihan', pod_v, 858, 790, h=122, action='Body-Scan Pod', solid=.75)
# ---- mesin & kokpit (dari gambar asli) ----
grab('tank', 'Tabung pendingin', (220, 410, 280, 498), 'Reactor'); grab('reactor', 'Reaktor', (312, 380, 428, 495), 'Reactor')
grab('engconsole', 'Konsol mesin', (450, 425, 570, 495)); grab('toolchest', 'Laci alat', (568, 450, 612, 495))
grab('generator', 'Generator', (225, 655, 335, 735)); grab('engbench', 'Meja mesin', (415, 678, 505, 738)); grab('machine', 'Mesin bubut', (520, 672, 600, 738))
grab('mapconsole', 'Peta navigasi', (2082, 505, 2140, 602), 'Cockpit Console')
grab('cabinet', 'Loker kokpit', (1915, 372, 1957, 465)); grab('rack', 'Rak kokpit', (1962, 390, 2020, 460))
grab('seat_a', 'Kursi pilot', (2200, 450, 2275, 548)); grab('seat_b', 'Kursi kopilot', (2200, 572, 2275, 670))
grab('dash_a', 'Panel kemudi atas', (2270, 452, 2332, 552)); grab('dash_b', 'Panel kemudi bawah', (2270, 572, 2332, 672))
grab('plant', 'Pot tanaman', (1992, 668, 2027, 725)); grab('chest', 'Peti kokpit', (2040, 672, 2102, 725))

# ---- rangka kosong: semua bagian dalam jadi lantai putih ----
shell = base.copy()
for x0, y0, x1, y1 in ((218, 375, 636, 746), (636, 170, 1815, 934), ):
    shell.paste(tiles(x1-x0, y1-y0, '#e8ebef', '#c3cad3', 32), (x0, y0))
ImageDraw.Draw(shell).polygon([(1810,368),(2268,368),(2334,450),(2334,670),(2268,746),(1810,746)], fill='#e8ebef')
shell.save('assets/ship/apollo01_shell.png')
json.dump(dict(parts=parts, layout=layout, inside=[[218, 375, 418, 371], [636, 170, 1179, 764], [1810, 368, 452, 378]]), open('assets/ship/parts/parts.json', 'w'), indent=1)
prev = shell.copy()
order = {'floor': 0, 'wall': 1, 'door': 2, 'furn': 3}
for n, x, y in sorted(layout, key=lambda p: (order[parts[p[0]]['kind']], p[2] + parts[p[0]]['h'])):
    prev.alpha_composite(Image.open('assets/ship/parts/%s.png' % n).convert('RGBA'), (x, y))
prev.save('/tmp/prev.png'); print(len(parts), 'jenis,', len(layout), 'potongan')
