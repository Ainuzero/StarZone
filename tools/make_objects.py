#!/usr/bin/env python3
"""Potong lembar objek -> assets/ship/parts. Jalankan SETELAH make_parts.py, dari root."""
import json, glob
import numpy as np
from PIL import Image
from scipy import ndimage

D = 'assets/ship/parts/'
cache = {}
def sheet(n):
    if n not in cache:
        im = Image.open(glob.glob(f'assets/reference/sheets/{n}.[pj]*')[0]).convert('RGBA')
        a = np.array(Image.alpha_composite(Image.new('RGBA', im.size, 'white'), im))
        rgb = a[..., :3].astype(int)
        white = n in ('work', 'bath2', 'deploy')
        bg = rgb.min(2) > 242 if white else rgb.max(2) < 18
        lab, _ = ndimage.label(bg)  # hanya latar yang tersambung ke tepi
        edge = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
        fg = ~np.isin(lab, edge[edge > 0])
        a[..., 3] = fg * 255
        lab, k = ndimage.label(fg, np.ones((3, 3)))
        boxes = [(s[1].start, s[0].start, s[1].stop, s[0].stop, i + 1) for i, s in enumerate(ndimage.find_objects(lab))]
        cache[n] = (a, lab, boxes, im.width)
    return cache[n]

def cut(n, ref, x, y, hx, hy, xmin=0):
    a, lab, boxes, w = sheet(n)
    s = w / ref
    ids = [b for b in boxes if abs((b[0] + b[2]) / 2 - x * s) < hx * s and abs((b[1] + b[3]) / 2 - y * s) < hy * s
           and b[0] >= xmin * s and (b[2] - b[0]) * (b[3] - b[1]) > 30]
    assert ids, (n, x, y)
    x0, y0 = min(b[0] for b in ids), min(b[1] for b in ids)
    x1, y1 = max(b[2] for b in ids), max(b[3] for b in ids)
    c = a[y0:y1, x0:x1].copy()
    c[..., 3] *= np.isin(lab[y0:y1, x0:x1], [b[4] for b in ids])
    return Image.fromarray(c)

SRC = {}
def black(n, names, ys, x=743, ref=2212, hx=135, hy=88, xmin=580):
    for name, y in zip(names.split(), ys):
        SRC[name] = (n, ref, x, y, hx, hy, xmin)
ROWS = [355, 535, 712, 885, 1060, 1235, 1405]
black('storage', 'container cargorack toolbench bigcabinet cargostack rollchest gasrack', [185, 280, 372, 461, 555, 642, 736], 387, 1152, 58, 46, 328)
black('pantry', 'galley bar fridge coffee galleysink table barshelf', ROWS)
black('lounge', 'sofa evarack coffeetable armchair tv messtable dispenser', ROWS)
black('bedroom', 'singlebed pcdesk chair dbllocker bookshelf nightstand footlocker', ROWS)
black('bath', 'showerpod vactoilet washbasin recycler medcab towel washer', ROWS)
black('engine', 'core coolant powergen diagnostic maintbench redchest thruster', [365, 568, 755, 930, 1095, 1255, 1415], 595, 2212, 140, 95, 430)
SRC['evarack'] = ('lounge', 2212, 743, 545, 135, 88, 668)
black('cockpit', 'pilotseat flightdeck navpedestal radar cockpitlocker logicrate logshelf', ROWS)
for name, x, y in [('bench', 240, 240), ('crates', 240, 727), ('crates_g', 723, 727), ('shelf', 240, 1215), ('pod', 240, 1695), ('scanpod', 1208, 1695)]:
    SRC[name] = ('work', 1932, x, y, 235, 235, 0)
for name, y in [('toilet', 220), ('sink', 580), ('shower', 965), ('bunk', 1365), ('wardrobe', 1740)]:
    SRC[name] = ('bath2', 1932, 265, y, 230, 190, 0)
for name, x, y in [('deploy', 206, 175), ('ramp', 206, 500), ('bio', 206, 835), ('planter', 206, 1120), ('herb', 206, 1390),
                   ('hatch', 206, 1630), ('hatchopen', 206, 1870), ('ladder', 620, 2095)]:
    SRC[name] = ('deploy', 1660, x, y, 205, 135, 0)

# potongan lama yang ditimpa: nama_lama -> sumber baru
SAME = dict(bed='singlebed', locker='dbllocker', desk='pcdesk', kitchen='galley', eva='evarack', dining='table',
    briefing='messtable', screen='tv', cabinet='cockpitlocker', rack='logshelf', seat_a='pilotseat', seat_b='pilotseat',
    dash_a='navpedestal', dash_b='navpedestal', mapconsole='flightdeck', chest='logicrate', tank='coolant', reactor='core',
    engconsole='diagnostic', toolchest='redchest', generator='powergen', engbench='maintbench', machine='recycler')
# objek baru untuk palet Edit Pesawat: nama -> (label, lebar, tinggi)
NEW = dict(starmap=('Peta bintang', 90, 76), ramp=('Pintu rampa', 90, 130), hatchopen=('Pintu pesawat terbuka', 100, 108),
    ladder=('Tangga turun', 60, 58), container=('Peti kargo', 110, 80), cargorack=('Rak modular', 100, 90),
    bigcabinet=('Lemari industri', 62, 86), cargostack=('Tumpukan kargo', 80, 70), gasrack=('Rak gas', 62, 82),
    bar=('Konter bar', 150, 100), fridge=('Kulkas', 54, 90), coffee=('Mesin kopi', 56, 76), galleysink=('Wastafel dapur', 68, 82),
    barshelf=('Rak minuman', 76, 88), sofa=('Sofa', 130, 70), coffeetable=('Meja kopi', 80, 58), armchair=('Kursi santai', 60, 76),
    dispenser=('Dispenser makanan', 58, 90), chair=('Kursi putar', 50, 76), bookshelf=('Rak buku', 64, 86),
    nightstand=('Meja samping', 54, 70), footlocker=('Peti barang', 76, 66), showerpod=('Bilik mandi', 70, 100),
    vactoilet=('Toilet vakum', 80, 76), washbasin=('Wastafel cermin', 56, 86), medcab=('Lemari obat', 58, 82),
    towel=('Rak handuk', 62, 80), washer=('Mesin cuci', 58, 82), thruster=('Nosel pendorong', 90, 76))

def fit(img, w, h):
    s = min(w / img.width, h / img.height)
    img = img.resize((max(1, round(img.width * s)), max(1, round(img.height * s))), Image.LANCZOS)
    out = Image.new('RGBA', (w, h))
    out.paste(img, ((w - img.width) // 2, h - img.height))
    return out

data = json.load(open(D + 'parts.json'))
P, L = data['parts'], data['layout']
done = []
for name, p in P.items():
    src = SAME.get(name, name)
    if p['kind'] == 'furn' and src in SRC and name != 'hatch':
        fit(cut(*SRC[src]), p['w'], p['h']).save(D + name + '.png'); done.append(name)
def add(name, label, w, h, action='', foot=None):
    fit(cut(*SRC[name if name in SRC else 'radar']), w, h).save(D + name + '.png')
    P[name] = dict(kind='furn', label=label, action=action, foot=foot or [0, h // 2, w, h - h // 2], w=w, h=h)
for name, (label, w, h) in NEW.items():
    add(name, label, w, h, 'Star Map' if name == 'starmap' else '')
# pintu pesawat: area tabrak di dunia tetap sama seperti palka lama
add('hatch', 'Pintu pesawat utama', 80, 66, 'Main Hatch', [-16, 36, 112, 30])
for e in L:
    if e[0] == 'hatch': e[1:] = [1626, 872]
L[:] = [e for e in L if e[0] != 'starmap'] + [['starmap', 1960, 590]]
fit(cut(*SRC['flightdeck']), 130, 90).save(D + 'mapconsole.png')
P['mapconsole'].update(w=130, h=90, foot=[0, 30, 130, 60])
for e in L:
    if e[0] == 'mapconsole': e[1:] = [2050, 500]
# 4 arah (depan, kanan, belakang, kiri) dan kategori untuk editor
DIRS = {'work': [240, 1208, 723, 1723], 'bath2': [265, 1205, 725, 1690], 'deploy': [206, 1035, 620, 1450],
        'storage': [387, 589, 792, 994], 'engine': [595, 955, 1318, 1680]}
CATS = {'Kamar': 'bed bunk locker wardrobe desk chair nightstand footlocker bookshelf dbllocker',
        'Mandi': 'shower sink toilet showerpod vactoilet washbasin medcab towel washer',
        'Dapur': 'kitchen dining bar fridge coffee galleysink barshelf dispenser bio planter herb',
        'Santai': 'sofa coffeetable armchair screen briefing plant',
        'Gudang': 'bench shelf crates crates_g container cargorack bigcabinet cargostack gasrack chest',
        'Mesin': 'tank reactor engconsole toolchest generator engbench machine thruster',
        'Kokpit': 'mapconsole starmap cabinet rack seat_a seat_b dash_a dash_b',
        'Akses': 'eva deploy hatch hatchopen ramp ladder scanpod pod'}
for name in [n for n, p in P.items() if p['kind'] == 'furn' and '@' not in n]:
    p = P[name]
    p['cat'] = next((c for c, v in CATS.items() if name in v.split()), 'Lain')
    src = 'radar' if name == 'starmap' else SAME.get(name, name)
    if name in ('hatch', 'deploy', 'ladder', 'crates_g') or src not in SRC:
        continue
    n, ref, x, y, hx, hy, xmin = SRC[src]
    xs = DIRS.get(n, [743, 1130, 1520, 1907])
    if name == 'scanpod':
        xs = [1208, 723, 1723, 240]
    front = cut(*SRC[src])
    s = min(p['w'] / front.width, p['h'] / front.height)
    views = [name]
    for k, vx in enumerate(xs[1:], 1):
        try:
            img = cut(n, ref, vx, y, hx, hy, 0)
        except AssertionError:
            print('lewati', name, k)
            continue
        w, h = max(1, round(img.width * s)), max(1, round(img.height * s))
        v = f'{name}@{k}'
        fit(img, w, h).save(D + v + '.png')
        top = round(h * p['foot'][1] / p['h']) if p['foot'][3] else h
        P[v] = dict(p, w=w, h=h, foot=[0, top, w if p['foot'][3] else 0, h - top], base=name)
        P[v].pop('views', None)
        views.append(v)
    p['views'] = views
json.dump(data, open(D + 'parts.json', 'w'), indent=1)
print('ditimpa', len(done), 'baru', len(NEW))
