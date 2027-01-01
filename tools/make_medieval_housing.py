#!/usr/bin/env python3
"""Potong lembar asli di assets/env/modular/belum_dipakai menjadi modul, lalu rakit tiga prefab rumah.
Keluaran: assets/medieval_housing/ dan data/houses.json. Jalankan dari root."""
import json
import numpy as np
from scipy import ndimage
from PIL import Image, ImageDraw
SRC = 'assets/env/modular/belum_dipakai/'
OUT = 'assets/medieval_housing/'
K = 2688 / 1100  # koordinat kotak ditulis pada lembar selebar 1100
sheets = {n: Image.open(SRC + n + '.png').convert('RGBA') for n in ('atap', 'tembok_kayu', 'pintu_jendela', 'lantai_dinding', 'perabot')}

def clean(im):
    """Buang latar krem dan garis kisi yang tersambung ke tepi potongan."""
    a = np.array(im).astype(int)
    bg = (a[..., 3] < 200) | ((a[..., 0] > 195) & (a[..., 1] > 180) & (a[..., 2] > 150) & (a[..., 0] - a[..., 2] < 75))
    lab, _ = ndimage.label(bg)
    edge = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    a[np.isin(lab, edge[edge > 0]), 3] = 0
    solid, n = ndimage.label(a[..., 3] > 60)
    size = np.bincount(solid.ravel())
    a[size[solid] < 60, 3] = 0  # serpihan
    return Image.fromarray(a.astype('uint8'), 'RGBA')

def cut(sheet, box, w=None, h=None, s=None):
    im = sheets[sheet].crop(tuple(round(v * K) for v in box))
    im = clean(im)
    im = im.crop(im.getchannel('A').point(lambda v: 255 if v > 60 else 0).getbbox())
    if s: w, h = round(im.width * s), round(im.height * s)
    elif w and not h: h = round(im.height * w / im.width)
    return im.resize((w, h), Image.LANCZOS)

def save(name, im):
    im.save(OUT + 'parts/' + name + '.png'); return im

MW, MH = 80, 70   # satu modul tembok
P = {}
def part(n, *a, **k): P[n] = save(n, cut(*a, **k))
for n, box in [('door_closed', (34,124,109,190)), ('door_open', (166,124,241,190)), ('wall_stone_window', (167,389,243,455)),
               ('wall_stone_shutter', (565,389,641,455)), ('wall_stone_gothic', (299,389,375,455)), ('wall_stone_lantern', (299,508,375,574))]:
    part(n, 'pintu_jendela', box, w=MW, h=MH)
part('wall_timber_window', 'tembok_kayu', (703,230,792,303), w=MW, h=MH)
part('wall_timber_braced', 'tembok_kayu', (573,120,702,196), w=MW, h=MH)
part('partition_wood', 'tembok_kayu', (42,389,181,463), w=120, h=MH)
part('partition_stone', 'lantai_dinding', (33,388,174,458), w=120, h=MH)
part('post_wood', 'tembok_kayu', (262,230,294,306), w=12, h=MH)
for n, box in [('floor_wood_plank', (36,122,96,182)), ('floor_wood_dark', (208,122,268,182)), ('floor_stone_slab', (380,122,436,182)), ('floor_decor', (570,122,630,182))]:
    part(n, 'lantai_dinding', box, w=32, h=32)
for n, box in [('roof_terracotta', (284,103,368,192)), ('roof_slate', (376,103,450,192)), ('roof_wood', (460,103,530,192))]:
    part(n, 'atap', box, w=264)
part('chimney', 'atap', (286,498,316,534), s=0.38)
FUR = [('bed', (36,158,79,238)), ('bedside', (402,192,436,238)), ('wardrobe', (558,148,600,238)), ('chest', (735,196,774,238)),
       ('desk', (32,380,90,430)), ('chair', (232,378,264,430)), ('bench', (398,370,472,406)), ('bookshelf', (560,350,603,430)),
       ('cabinet', (735,350,775,430)), ('map_table', (910,378,988,430)), ('table', (34,528,90,569)), ('table_round', (229,530,270,572)),
       ('stool', (405,536,431,571)), ('barrel', (562,528,600,571)), ('crate', (737,528,776,569))]
for n, box in FUR: part(n, 'perabot', box, s=0.40)
# perapian dan tangga tidak ada di lembar: perapian memakai potongan v1.6, tangga dirakit dari tekstur lantai
P['fireplace'] = save('fireplace', Image.open('assets/env/rumah/tungku.png').convert('RGBA'))
def stairs(up):
    im = Image.new('RGBA', (44, 56)); d = ImageDraw.Draw(im)
    for i in range(6):
        y = i * 9
        tread = P['floor_wood_dark'].resize((44, 9)) if up else P['floor_wood_dark'].resize((44, 9)).point(lambda v: v * (3 + i) // 9 if v < 255 else v)
        im.paste(tread.convert('RGB'), (0, y)); d.line((0, y, 43, y), fill=(225, 190, 130, 255)); d.line((0, y + 8, 43, y + 8), fill=(50, 28, 18, 255))
    d.rectangle((0, 0, 43, 55), outline=(45, 26, 18, 255), width=3)
    return im
P['stairs_up'] = save('stairs_up', stairs(True)); P['stairs_down'] = save('stairs_down', stairs(False))

def shorten(im, target):
    """Perpendek atap dengan membuang pita tengah (tanpa menggepengkan piksel)."""
    top = round(target * 0.35)
    out = Image.new('RGBA', (im.width, target))
    out.paste(im.crop((0, 0, im.width, top)), (0, 0))
    out.paste(im.crop((0, im.height - (target - top), im.width, im.height)), (0, top))
    return out

def exterior(name, roof, rows):
    """rows = baris modul dari lantai dasar ke atas; kolom tengah lantai dasar adalah pintu."""
    r = shorten(P[roof], 176)
    wall_h = MH * len(rows)
    H = wall_h + r.height - 10
    im = Image.new('RGBA', (r.width, H))
    x0 = (r.width - MW * 3) // 2
    for f, row in enumerate(rows):
        y = H - MH * (f + 1)
        for c, mod in enumerate(row):
            if mod: im.alpha_composite(P[mod], (x0 + c * MW, y))
    im.alpha_composite(r, (0, 0))
    im.alpha_composite(P['chimney'], (r.width - 78, 34))
    im.save(OUT + 'house/%s.png' % name)
    return [im.width, im.height]

RW, RD, BACK = 240, 144, 70
def interior(name, floor, wall, zone=None):
    im = Image.new('RGBA', (RW + 24, RD + BACK + 10))
    def fill(tex, x0, y0, x1, y1):
        area = Image.new('RGBA', (x1 - x0, y1 - y0))
        for x in range(0, x1 - x0, 32):
            for y in range(0, y1 - y0, 32): area.paste(P[tex], (x, y))
        im.paste(area, (x0, y0))
    fill(floor, 12, BACK, 12 + RW, BACK + RD)
    if zone: fill(zone[0], 12 + zone[1], BACK + zone[2], 12 + zone[3], BACK + zone[4])
    for x in (12, 132): im.alpha_composite(P[wall], (x, 0))
    shade = Image.new('RGBA', im.size); d = ImageDraw.Draw(shade)
    for i in range(14): d.line((12, BACK + i, 12 + RW, BACK + i), fill=(30, 15, 8, 90 - i * 6))
    im.alpha_composite(shade)
    side = P['post_wood']
    for x in (0, RW + 12):
        for y in range(0, RD + BACK - MH + 10, 24): im.alpha_composite(side, (x, y))
    d = ImageDraw.Draw(im)  # bibir dinding depan dengan celah pintu di tengah
    for x0, x1 in ((0, 112), (152, RW + 23)):
        d.rectangle((x0, RD + BACK - 2, x1, RD + BACK + 9), fill=(120, 82, 52, 255), outline=(45, 26, 18, 255), width=2)
    im.save(OUT + 'house/%s.png' % name)

# perabot: [nama, x dari tengah, y dari dinding depan (negatif = ke utara)]; lorong pintu x -22..22 dikosongkan
def floor(bg, items, up=None, down=None, partitions=()):
    return dict(bg=bg, items=items, up=up, down=down, partitions=list(partitions))
UP, DOWN = [94, -70], [-94, -70]
HOUSES = {}
def house(key, label, roof, rows, floors):
    HOUSES[key] = dict(label=label, roof=roof, size=exterior(key, roof, rows), floors=floors)

interior('cottage_0', 'floor_wood_plank', 'partition_wood', ('floor_stone_slab', 136, 0, 240, 64))
for key, roof in (('cottage', 'roof_terracotta'), ('cottage_wood', 'roof_wood')):
    house(key, 'Pondok', roof, [['wall_timber_window', 'door_closed', 'wall_timber_window']], [
        floor('cottage_0', [['bed', -92, -92], ['bedside', -62, -118], ['wardrobe', -30, -128], ['fireplace', 30, -128], ['cabinet', 100, -126],
               ['barrel', 104, -84], ['chest', -100, -16], ['table', 72, -34], ['chair', 106, -30], ['stool', 40, -30]],
              partitions=[[-46, -144, 10, 66]])])
interior('town_0', 'floor_stone_slab', 'partition_stone')
interior('town_1', 'floor_wood_plank', 'partition_wood')
for key, roof in (('town', 'roof_slate'), ('town_red', 'roof_terracotta')):
    house(key, 'Rumah Kota', roof, [['wall_stone_shutter', 'door_closed', 'wall_stone_window'], ['wall_timber_window', 'wall_timber_braced', 'wall_timber_window']], [
        floor('town_0', [['fireplace', -96, -128], ['cabinet', -56, -128], ['barrel', -20, -126], ['crate', 12, -124], ['table', -74, -50], ['stool', -104, -46],
               ['stool', -42, -46], ['map_table', 72, -30], ['barrel', 104, -122]], up=UP),
        floor('town_1', [['bed', -92, -86], ['bedside', -62, -118], ['wardrobe', -30, -128], ['bed', 40, -26], ['chest', 92, -16], ['bookshelf', 26, -128]],
              down=DOWN, partitions=[[-6, -144, 10, 60]])])
interior('merchant_0', 'floor_stone_slab', 'partition_stone', ('floor_decor', 24, 48, 120, 144))
interior('merchant_1', 'floor_wood_plank', 'partition_wood')
interior('merchant_2', 'floor_wood_dark', 'partition_wood')
house('merchant', 'Rumah Saudagar', 'roof_terracotta',
      [['wall_stone_gothic', 'door_closed', 'wall_stone_lantern'], ['wall_timber_window', 'wall_timber_braced', 'wall_timber_window'], ['wall_timber_window', 'wall_timber_window', 'wall_timber_window']], [
    floor('merchant_0', [['desk', -70, -46], ['chair', -70, -70], ['cabinet', -100, -128], ['bookshelf', -60, -128], ['crate', 56, -126], ['crate', 24, -126],
          ['barrel', -8, -124], ['barrel', 104, -122], ['chest', 96, -16]], up=UP),
    floor('merchant_1', [['fireplace', -30, -128], ['cabinet', 20, -128], ['table', -64, -42], ['table', 58, -34], ['bench', -64, -14], ['chair', 96, -30],
          ['stool', 24, -30], ['barrel', 104, -122]], up=UP, down=DOWN),
    floor('merchant_2', [['bed', -96, -8], ['bed', 92, -30], ['wardrobe', -30, -128], ['wardrobe', 24, -128], ['bookshelf', 100, -128], ['chest', 40, -16],
          ['bedside', -58, -22], ['table_round', 30, -66]], down=DOWN, partitions=[[-6, -144, 10, 50]])])
for n in ('door_closed', 'door_open'): pass
json.dump(dict(module=[MW, MH], room=[RW, RD, BACK], houses=HOUSES), open('data/houses.json', 'w'), indent=1)
print('ok', len(P), 'modul')
# lembar preview potongan dan eksterior
sheet = Image.new('RGBA', (1300, 780), (104, 150, 72, 255))
x = 10
for k in ('cottage', 'cottage_wood', 'town', 'merchant'):
    im = Image.open(OUT + 'house/%s.png' % k); sheet.alpha_composite(im, (x, 420 - im.height)); x += 300
x, y = 10, 440
for k in ('cottage_0', 'town_0', 'town_1', 'merchant_0'):
    sheet.alpha_composite(Image.open(OUT + 'house/%s.png' % k), (x, y)); x += 290
x = 10
for n, *_ in FUR:
    sheet.alpha_composite(P[n], (x, 775 - P[n].height)); x += P[n].width + 8
sheet.save('/tmp/v16/sheet.png')
