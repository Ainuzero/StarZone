#!/usr/bin/env python3
"""Dinding, kusen, dan pintu 4 tema (pixel art, 1 piksel seni = 2 piksel peta). Jalankan dari root."""
import os
from PIL import Image, ImageDraw
OUT = 'assets/ship/walls'
# garis luar, permukaan atas, panel, bayangan, trim, aksen1, aksen2, daun pintu
THEMES = {
 'lobi':  ('#222c46', '#8793a8', '#e4e7ec', '#c3cad6', '#66748c', '#e8892c', '#2c4a73', '#aab4c4'),
 'tidur': ('#3a2c2a', '#9a8776', '#efe3cf', '#d3c1a6', '#7a6253', '#b9793f', '#f4c56a', '#c8a983'),
 'mandi': ('#22404c', '#9fb4bd', '#bfe6ea', '#93c9d2', '#6f8b96', '#eafcff', '#5fa9b8', '#a9dce3'),
 'mesin': ('#11151f', '#4a5263', '#586174', '#424a5b', '#2d3443', '#c8743a', '#f2b52b', '#6b7385'),
}

def new(w, h):
    im = Image.new('RGBA', (w, h)); return im, ImageDraw.Draw(im)

def face(d, x0, x1, t, th):
    """Muka dinding horizontal, tinggi 41 piksel seni; pola berulang tiap 32."""
    ol, top, pan, shd, trim, a1, a2, _ = t
    d.rectangle((x0, 0, x1, 40), fill=pan)
    d.rectangle((x0, 0, x1, 6), fill=top); d.line((x0, 0, x1, 0), fill=ol); d.line((x0, 1, x1, 1), fill=shd); d.line((x0, 7, x1, 7), fill=ol)
    d.rectangle((x0, 35, x1, 39), fill=trim); d.line((x0, 34, x1, 34), fill=ol); d.line((x0, 40, x1, 40), fill=ol)
    if th == 'mandi':
        for x in range(x0, x1 + 1):
            for y in range(10, 33):
                if (x + y) % 32 in (3, 4, 9): d.point((x, y), fill=a1)
        d.line((x0, 22, x1, 22), fill=a2); d.line((x0, 33, x1, 33), fill=shd)
    elif th == 'mesin':
        d.rectangle((x0, 13, x1, 17), fill=a1); d.line((x0, 13, x1, 13), fill='#f0a566'); d.line((x0, 18, x1, 18), fill=ol)
        for x in range(x0, x1 + 1):
            for y in range(28, 33): d.point((x, y), fill=a2 if (x + y) % 8 < 4 else ol)
        d.line((x0, 27, x1, 27), fill=ol)
        for x in range(x0 + 3, x1, 16): d.point((x, 10), fill=top); d.point((x, 23), fill=top)
    else:
        d.rectangle((x0, 12, x1, 13), fill=a1); d.rectangle((x0, 15, x1, 16), fill=a2 if th == 'lobi' else shd)
        d.line((x0, 26, x1, 26), fill=shd); d.rectangle((x0, 30, x1, 33), fill=shd)
        if th == 'lobi':
            for x in range(x0 + 3, x1, 16): d.point((x, 10), fill=trim); d.point((x, 23), fill=trim)
    for x in range(x0 + 31, x1, 32): d.line((x, 8 if th == 'mandi' else 19, x, 33), fill=trim if th == 'mandi' else shd)

def vtop(d, y0, y1, t):
    """Sekat tegak: lebar 8 piksel seni, hanya permukaan atas."""
    ol, top, pan, shd, trim, a1, a2, _ = t
    d.rectangle((0, y0, 7, y1), fill=top)
    for x, c in ((0, ol), (1, pan), (2, pan), (5, trim), (6, shd), (7, ol)): d.line((x, y0, x, y1), fill=c)
    d.line((3, y0, 3, y1), fill=a2 if t is not None else top)

def post(t, th):
    im, d = new(8, 41); face(d, 0, 7, t, th); d.line((0, 0, 0, 40), fill=t[0]); d.line((7, 0, 7, 40), fill=t[0]); d.line((1, 8, 1, 33), fill=t[2]); d.line((6, 8, 6, 33), fill=t[4]); return im

def leaf(w, h, t, th, handle):
    ol, top, pan, shd, trim, a1, a2, door = t
    im, d = new(w, h); d.rectangle((0, 0, w - 1, h - 1), fill=door, outline=ol)
    if w < 4 or h < 8: return im
    d.rectangle((2, 2, w - 3, h - 3), outline=shd)
    if th == 'mandi':
        for x in range(w):
            for y in range(3, h - 3):
                if (x + y) % 14 == 0: d.point((x, y), fill=a1)
    elif th == 'mesin':
        for x in range(1, w - 1):
            for y in range(h - 8, h - 4): d.point((x, y), fill=a2 if (x + y) % 6 < 3 else ol)
    else:
        d.rectangle((1, 12, w - 2, 13), fill=a1)
    hx = w - 5 if handle > 0 else 3
    d.rectangle((hx, h // 2 - 4, hx + 1, h // 2 + 3), fill=ol)
    return im

# jenis pintu: lebar bukaan (piksel seni), jumlah daun
DOORS = {'geser': (28, 1), 'besar': (60, 2), 'kecil': (20, 1)}

def frame_h(t, th, open_w):
    W = open_w + 16
    im, d = new(W, 41)
    im.alpha_composite(post(t, th), (0, 0)); im.alpha_composite(post(t, th), (W - 8, 0))
    d.rectangle((8, 0, W - 9, 9), fill=t[1]); d.line((8, 0, W - 9, 0), fill=t[0]); d.rectangle((8, 7, W - 9, 9), fill=t[4]); d.line((8, 10, W - 9, 10), fill=t[0])
    d.rectangle((W // 2 - 3, 3, W // 2 + 2, 5), fill=t[5] if th != 'mandi' else t[6])
    d.rectangle((8, 39, W - 9, 40), fill=t[4])
    return im

def door_h(t, th, open_w, n, k):
    """k = 0 tertutup .. 3 terbuka. Daun masuk ke dalam kusen."""
    im, _ = new(open_w, 28)
    lw = open_w // n
    vis = max(3, round(lw * (1 - k / 3))) if k else lw
    l = leaf(lw, 28, t, th, 1 if n == 2 or n == 1 else 0)
    im.alpha_composite(l.crop((lw - vis, 0, lw, 28)), (0, 0))
    if n == 2:
        r = leaf(lw, 28, t, th, -1)
        im.alpha_composite(r.crop((0, 0, vis, 28)), (open_w - vis, 0))
    return im

def door_v(t, th, open_w, n, k):
    ol, door = t[0], t[7]
    im, d = new(6, open_w)
    ln = open_w // n
    vis = max(3, round(ln * (1 - k / 3))) if k else ln
    for y0 in ([0] if n == 1 else [0, open_w - vis]):
        d.rectangle((0, y0, 5, y0 + vis - 1), fill=door, outline=ol)
        if vis > 5: d.line((2, y0 + 2, 2, y0 + vis - 3), fill=t[5])
    return im

def save(im, th, name):
    im.resize((im.width * 2, im.height * 2), Image.NEAREST).save('%s/%s/%s.png' % (OUT, th, name))

parts = {}
for th, t in THEMES.items():
    os.makedirs('%s/%s' % (OUT, th), exist_ok=True)
    p = {}
    p['dinding_datar'], d = new(32, 41); face(d, 0, 31, t, th)
    p['dinding_tegak'], d = new(8, 32); vtop(d, 0, 31, t)
    p['dinding_tegak_ujung_atas'], d = new(8, 32); vtop(d, 0, 31, t); d.line((0, 0, 7, 0), fill=t[0]); d.line((1, 1, 6, 1), fill=t[2])
    p['tiang'] = post(t, th)          # ujung bawah, sambungan sudut, ujung dinding datar
    for n, (w, c) in DOORS.items():
        p['kusen_datar_' + n] = frame_h(t, th, w)
        for k in range(4):
            p['pintu_%s_datar_%d' % (n, k)] = door_h(t, th, w, c, k)
            p['pintu_%s_tegak_%d' % (n, k)] = door_v(t, th, w, c, k)
    for name, im in p.items(): save(im, th, name)
    parts[th] = p

# ---------- preview: semua disusun dari potongan yang sama ----------
def room(p):
    im, d = new(330, 190)
    d.rectangle((0, 0, 329, 189), fill='#d6dae1')
    for x in range(0, 330, 16): d.line((x, 0, x, 189), fill='#bcc3ce')
    for y in range(0, 190, 16): d.line((0, y, 329, y), fill='#bcc3ce')
    def h(x, y, w):
        for i in range(0, w, 32): im.alpha_composite(p['dinding_datar'].crop((0, 0, min(32, w - i), 41)), (x + i, y))
    def v(x, y, n):
        for i in range(0, n, 32): im.alpha_composite(p['dinding_tegak'].crop((0, 0, 8, min(32, n - i))), (x, y + i))
    def door(x, y, kind, k):
        f = p['kusen_datar_' + kind]
        im.alpha_composite(p['pintu_%s_datar_%d' % (kind, k)], (x + 8, y + 11)); im.alpha_composite(f, (x, y))
        return f.width
    def post_(x, y): im.alpha_composite(p['tiang'], (x, y))
    h(4, 2, 322)                                            # tembok belakang
    for x in (4, 160, 318): v(x, 43, 90); post_(x, 100)     # sekat kiri-kanan
    x = 12
    h(x, 100, 30); x += 30; x += door(x, 100, 'geser', 0); h(x, 100, 160 - x)   # dinding + pintu geser
    x = 168
    h(x, 100, 20); x += 20; x += door(x, 100, 'besar', 2); h(x, 100, 318 - x)   # pintu besar
    v(96, 43, 16); im.alpha_composite(p['pintu_kecil_tegak_1'], (97, 59)); v(96, 79, 22); post_(96, 100)  # kamar mandi
    for i, kind in enumerate(('geser', 'besar', 'kecil')):
        x = [6, 112, 244][i]
        for k in (0, 3):
            door(x + (k // 3) * (DOORS[kind][0] + 20), 146, kind, k)
    return im

titles = {'lobi': 'LOBI PUTIH', 'tidur': 'KAMAR TIDUR', 'mandi': 'KAMAR MANDI', 'mesin': 'RUANG MESIN'}
sheet = Image.new('RGB', (1340, 4 * 410), '#111827'); d = ImageDraw.Draw(sheet)
for i, th in enumerate(THEMES):
    d.text((10, i * 410 + 6), titles[th] + '  (bawah: pintu geser / besar / kecil, tertutup dan terbuka)', fill='white')
    sheet.paste(room(parts[th]).resize((1320, 760), Image.NEAREST).resize((660 * 1, 380), Image.NEAREST), (10, i * 410 + 22))
    sheet.paste(room(parts[th]).crop((0, 135, 330, 190)).resize((660, 110), Image.NEAREST), (675, i * 410 + 22))
sheet = sheet.crop((0, 0, 1340, 1640))
sheet.save('docs/preview-dinding.png')
