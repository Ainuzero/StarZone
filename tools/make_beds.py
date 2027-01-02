#!/usr/bin/env python3
"""Rakit sprite ranjang 2D (sudut 3/4) dari 6 sisi di assets/furniture/bed_3d_pack.
Ukuran gambar sama dengan ranjang lama, jadi tata letak dan tabrakan tidak berubah.
Jalankan ulang setelah make_parts.py, make_medieval_housing.py, atau make_house_parts.py."""
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
PACK = ROOT / 'assets/furniture/bed_3d_pack'

def face(bed, name):
    return Image.open(PACK / bed / (name + '.png')).convert('RGBA')

def fit(im, w, h):
    return im.resize((max(1, round(w)), max(1, round(h))), Image.LANCZOS)

def tall(im, w):
    return fit(im, w, im.height * w / im.width)

def sharp(im):
    a = im.getchannel('A').point(lambda v: 255 if v >= 110 else 0)
    im.putalpha(a)
    return im

def canvas(w, h):
    return Image.new('RGBA', (w, h))

def put(c, im, x, y):
    layer = canvas(*c.size)
    layer.paste(im, (round(x), round(y)))
    c.alpha_composite(layer)

def front_view(bed, w, h):
    """Kepala di utara."""
    head, foot = tall(face(bed, 'head_front'), w), tall(face(bed, 'front'), w)
    length = max(h - head.height, 8)
    c = canvas(w, h)
    put(c, head, 0, h - length - head.height)
    put(c, fit(face(bed, 'top'), w * 0.94, length), w * 0.03, h - foot.height * 0.55 - length)
    put(c, foot, 0, h - foot.height)
    return sharp(c)

def back_view(bed, w, h):
    """Kepala di selatan: sandaran belakang menghadap kamera."""
    head, foot = tall(face(bed, 'head_back'), w), tall(face(bed, 'front'), w)
    if head.height > h * 0.46:  # sisakan kasur terlihat di petak yang pendek
        head = fit(head, w, h * 0.46)
    length = max(h - head.height, 8)
    c = canvas(w, h)
    put(c, foot, 0, h - length - foot.height)
    put(c, fit(face(bed, 'top').rotate(180), w * 0.94, length), w * 0.03, h - length - foot.height * 0.45)
    put(c, head, 0, h - head.height)
    return sharp(c)

def side_view(bed, w, h):
    """Kepala di barat."""
    side = tall(face(bed, 'side'), w)
    if side.height > h * 0.62:
        side = fit(side, w, h * 0.62)
    depth = h - side.height * 0.5
    c = canvas(w, h)
    put(c, fit(face(bed, 'top').rotate(90, expand=True), w * 0.94, depth), w * 0.03, 0)
    put(c, side, 0, h - side.height)
    head = face(bed, 'head_front')
    put(c, fit(head, w * 0.13, h), 0, 0)
    return sharp(c)

def save(im, path):
    im.save(ROOT / path)
    print(path, im.size)

def size(path):
    return Image.open(ROOT / path).size

def ship():
    for name in ('bed', 'bunk'):
        for view in range(4):
            path = 'assets/ship/parts/%s%s.png' % (name, '@%d' % view if view else '')
            w, h = size(path)
            make = {0: front_view, 1: side_view, 2: back_view, 3: side_view}[view]
            if name == 'bed':
                im = make('bed_spaceship', w, h)
            elif view in (0, 2):  # dua ranjang bersebelahan
                im = canvas(w, h)
                half = make('bed_spaceship', w // 2, h)
                put(im, half, 0, 0)
                put(im, half, w - half.width, 0)
            else:  # dua ranjang berderet ke belakang
                im = canvas(w, h)
                half = make('bed_spaceship', w, round(h * 0.54))
                put(im, half, 0, 0)
                put(im, half, 0, h - half.height)
            if view == 3:
                im = im.transpose(Image.FLIP_LEFT_RIGHT)
            save(im, path)

def planet():
    p = 'assets/medieval_housing/parts/bed.png'
    save(front_view('bed_medieval', *size(p)), p)
    p = 'assets/env/rumah/kasur.png'
    save(front_view('bed_luxury', 44, 66), p)

if __name__ == '__main__':
    ship()
    planet()
