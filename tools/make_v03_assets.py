#!/usr/bin/env python3
"""Aset v0.3: kulit luar kapal, bagian pod, awan, aksesori. Jalankan dari root proyek."""
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

def cut(img, thr=22, holes=True):
    """Hapus latar hitam yang tersambung ke tepi."""
    a = np.array(img.convert('RGBA'))
    dark = a[:, :, :3].max(axis=2) < thr
    lab, _ = ndimage.label(dark)
    edge = set(lab[0]) | set(lab[-1]) | set(lab[:, 0]) | set(lab[:, -1])
    a[np.isin(lab, [e for e in edge if e]), 3] = 0
    out = Image.fromarray(a)
    return out.crop(out.getbbox())

# Kulit luar
ext = cut(Image.open('assets/reference/exterior_top.jpg'))
ext.save('assets/ship/apollo01_exterior.png')
print('exterior', ext.size, 'interior bbox', Image.open('assets/ship/apollo01_cutout.png').getbbox())

# Bagian pod: kotak dalam koordinat pratinjau 1456x819
src = Image.open('assets/reference/modular_builder.jpg').convert('RGB')
k = src.width / 1456.0
PARTS = {
 'body_habitat': (50,122,392,270), 'body_kompak': (418,132,602,256), 'body_mesin': (828,122,978,268), 'body_medik': (1216,128,1410,260),
 'nose_apollo': (50,322,332,492), 'nose_jet': (392,324,680,480), 'nose_shuttle': (764,318,1052,482), 'nose_kargo': (1112,324,1410,484),
 'wing_garis': (50,538,248,662), 'wing_delta': (270,538,468,662), 'wing_pendek': (490,538,582,662), 'wing_lebar': (624,538,794,662),
 'thr_tunggal': (820,556,950,650), 'thr_ganda': (982,546,1116,658), 'thr_triple': (1148,530,1282,668), 'thr_mikro': (1314,530,1388,670),
 'acc_jendela': (52,722,112,782), 'acc_antena': (966,722,1024,782), 'acc_tangga': (1046,720,1088,784), 'acc_pipa': (570,724,674,782), 'acc_lampu': (1292,736,1404,772),
}
for name, box in PARTS.items():
    p = cut(src.crop(tuple(int(v * k) for v in box)), 24)
    if name in ('wing_delta', 'wing_lebar'): p = p.transpose(Image.FLIP_TOP_BOTTOM)
    if name == 'thr_tunggal': p = p.transpose(Image.FLIP_LEFT_RIGHT)
    p.save(f'assets/pod/{name}.png')
    print(name, p.size)

# Awan: derau FFT yang bisa diulang (seamless)
rng = np.random.default_rng(7)
n = 512
fx = np.fft.fftfreq(n)[None, :]; fy = np.fft.fftfreq(n)[:, None]
f = np.sqrt(fx**2 + fy**2); f[0, 0] = 1
z = np.real(np.fft.ifft2(np.fft.fft2(rng.standard_normal((n, n))) / f**1.9))
z = (z - z.min()) / np.ptp(z)
alpha = np.clip((z - np.quantile(z, 0.55)) / 0.22, 0, 1)
alpha = (np.round(alpha * 6) / 6 * 235).astype(np.uint8)
c = np.full((n, n, 4), 255, np.uint8); c[:, :, 2] = 255; c[:, :, 0] = 240; c[:, :, 1] = 246; c[:, :, 3] = alpha
Image.fromarray(c).save('assets/env/clouds.png')

# Aksesori 576x256 (baris: atas, kiri, bawah, kanan), ditempel mengikuti kepala tiap frame
head = Image.open('assets/npc/layers/' + __import__('json').load(open('assets/npc/catalog.json'))['items']['heads_human_male']['layers'][0]['male']).convert('RGBA')
def anchors():
    for row in range(4):
        for col in range(9):
            b = head.crop((col*64, row*64, col*64+64, row*64+64)).getbbox()
            yield row, col, b
INK = (25, 25, 32, 255); W = (235, 235, 235, 255); M = (170, 170, 170, 255)
def draw(name):
    out = Image.new('RGBA', (576, 256)); d = ImageDraw.Draw(out)
    for row, col, (l, t, r, b) in anchors():
        ox, oy = col*64, row*64
        l += ox; r += ox - 1; t += oy; cx = (l + r) // 2
        eye = t + round((b + oy - t) * 0.52) + 3
        side = -1 if row == 1 else 1  # arah hadap samping
        front = l if row == 1 else r
        if name in ('kacamata', 'visor'):
            if row == 2:
                if name == 'visor':
                    d.rectangle([cx-6, eye-1, cx+6, eye+1], fill=W, outline=INK)
                else:
                    for x0 in (cx-6, cx+2):
                        d.rectangle([x0, eye-1, x0+4, eye+2], outline=W)
                    d.line([cx-1, eye, cx+1, eye], fill=W)
            elif row in (1, 3):
                x0, x1 = sorted([front - side*3, front - side*7])
                if name == 'visor': d.rectangle([x0, eye-1, x1, eye+1], fill=W, outline=INK)
                else: d.rectangle([x0, eye-1, x1, eye+2], outline=W)
                d.line([front - side*7, eye, front - side*11, eye], fill=W)
        elif name == 'topi':
            d.pieslice([l-1, t-3, r+1, t+11], 180, 360, fill=W, outline=INK)
            if row == 2: d.rectangle([l+1, t+4, r-1, t+6], fill=M, outline=INK)
            elif row in (1, 3): d.rectangle(sorted_box(front - side*4, t+3, front + side*4, t+5), fill=M, outline=INK)
        elif name == 'bandana':
            d.rectangle([l, t+4, r, t+6], fill=W, outline=None)
            d.line([l, t+7, r, t+7], fill=INK)
            if row != 2:
                kx = cx if row == 0 else (r if row == 1 else l)
                d.polygon([(kx-1, t+6), (kx+2, t+11), (kx-3, t+10)], fill=M)
        elif name == 'headphone':
            if row in (0, 2):
                d.arc([l-1, t-2, r+1, t+18], 180, 360, fill=M, width=2)
                for x in (l-2, r-1): d.rectangle([x, eye-3, x+3, eye+3], fill=W, outline=INK)
            else:
                ex = cx - side*1
                d.line([ex, t-1, ex, eye-3], fill=M, width=2)
                d.rectangle([ex-2, eye-3, ex+2, eye+3], fill=W, outline=INK)
        elif name == 'syal':
            y = b + oy - 1
            d.rectangle([cx-6, y, cx+6, y+2], fill=W)
            if row == 2: d.rectangle([cx+2, y+2, cx+4, y+8], fill=M)
            elif row == 0: d.rectangle([cx-3, y+2, cx+1, y+7], fill=M)
            else: d.polygon([(cx-side*3, y+1), (cx-side*9, y+5), (cx-side*5, y+6)], fill=M)
    out.save(f'assets/wardrobe/acc_{name}.png')
def sorted_box(x0, y0, x1, y1): return [min(x0, x1), y0, max(x0, x1), y1]
import os; os.makedirs('assets/wardrobe', exist_ok=True)
for a in ('kacamata', 'visor', 'topi', 'bandana', 'headphone', 'syal'): draw(a)

# Ruang kebun: menutup kamar kru kosong (denah x 1150..1420, y 696..930)
g = Image.new('RGBA', (270, 234), (66, 84, 92, 255)); d = ImageDraw.Draw(g)
for x in range(0, 270, 18): d.line([x, 0, x, 233], fill=(54, 70, 78, 255))
for y in range(0, 234, 18): d.line([0, y, 269, y], fill=(54, 70, 78, 255))
d.rectangle([104, 0, 166, 233], fill=(148, 160, 170, 255))
for y in range(12, 234, 24): d.line([108, y, 162, y], fill=(120, 134, 146, 255), width=2)
plant = Image.open('assets/env/plant_hutan.png').convert('RGBA'); plant = plant.crop(plant.getbbox()); plant.thumbnail((30, 34), Image.NEAREST)
for x in (8, 170):
    for y in (10, 86, 162):
        d.rectangle([x, y+22, x+91, y+60], fill=(160, 172, 186, 255), outline=(32, 40, 52, 255), width=2)
        d.rectangle([x+6, y+28, x+85, y+46], fill=(92, 62, 44, 255))
        d.line([x+6, y+4, x+85, y+4], fill=(214, 120, 255, 255), width=4)   # lampu tumbuh
        for px in range(x+8, x+70, 26):
            g.alpha_composite(plant, (px, y + 42 - plant.height))
g.save('assets/env/garden_room.png')
# tutup sisa monitor di dinding; asal gambar jadi (1150, 672)
ship = Image.open('assets/ship/apollo01_cutout.png').convert('RGBA')
full = Image.new('RGBA', (270, 258)); full.paste(g, (0, 24))
full.paste(ship.crop((1318, 672, 1340, 696)).resize((68, 24)), (196, 0))
full.save('assets/env/garden_room.png')
