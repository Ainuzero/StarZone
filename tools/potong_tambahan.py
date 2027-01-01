#!/usr/bin/env python3
"""Benda yang belum diambil import_biomes.py: tambang, rel, dermaga, perahu, peti, ikan, capung, riak.
Sumber: assets/planet/source. Koordinat mengacu pada lembar yang dilebarkan jadi 2576x1093."""
from pathlib import Path
import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parent.parent
SRC, OUT = ROOT / "assets/planet/source", ROOT / "assets/env/extra"
# nama: (lembar, kotak, latar luar saja)
ITEMS = {
    "tambang": ("1128505", (540, 835, 672, 940), False), "rel_gerobak": ("1128505", (2155, 582, 2485, 672), False),
    "peti": ("1128505", (1175, 806, 1222, 846), False), "dermaga": ("1128509", (1780, 265, 1985, 400), False),
    "perahu": ("1128509", (2035, 305, 2165, 378), False), "riak": ("1128504", (1874, 885, 1970, 928), True),
    "ikan": ("1128509", (2318, 815, 2405, 885), True), "capung": ("1128509", (1908, 925, 1975, 982), True),
}

def cut(img, box, closed, kisi):
    a = np.asarray(img.crop(box).convert("RGB")).astype(np.int16)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    border = np.concatenate([a[0], a[-1], a[:, 0], a[:, -1]])
    light = border[border.sum(1) > 660]
    paper = np.median(light, 0) if len(light) else np.array([248, 241, 216])
    bg = np.abs(a - paper).max(2) < 22
    # Garis kisi (tipis, abu-cokelat muda) di balik prop: hanya piksel tipis pada baris/kolom garis.
    mx, mn = a.max(2), a.min(2)
    grid = (mx > 120) & (mx < 236) & (mx - mn < 75) & (r - b > 8) & (g - b > 2) & (r - g < 40)
    grid &= ~ndimage.binary_opening(grid, np.ones((6, 6)))  # hanya garis tipis, bukan badan benda
    if not kisi:
        grid[:] = False
    seed = grid | bg
    for axis in (0, 1):
        on = (seed.mean(axis) > 0.55) & (grid.mean(axis) > 0.12)
        on = ndimage.binary_dilation(on)
        bg |= grid & (on[None, :] if axis == 0 else on[:, None])
    # Bayangan abu di atas kertas.
    shade = (mx - mn < 34) & (mx > 140) & (mx < 215) & ((r - b) >= 4)
    lab, _ = ndimage.label(bg | shade)
    edge = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    outside = np.isin(lab, list(edge))
    clear = outside if closed else (outside | (bg & (np.abs(a - paper).max(2) < 12)))
    alpha = np.where(clear, 0, 255)
    alpha[clear & shade & ~bg] = 70
    # Buang potongan tetangga yang ikut terambil.
    lab, n = ndimage.label(alpha == 255, structure=np.ones((3, 3)))
    if n:
        size = ndimage.sum(np.ones_like(lab), lab, range(1, n + 1))
        touch = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]])))
        for i, s in enumerate(size, 1):
            if s < 12 or (i in touch and s < size.max() * 0.25):
                alpha[lab == i] = 0
    rgb = a.copy()
    rgb[alpha == 70] = (20, 24, 40)
    return np.dstack([rgb, alpha]).astype(np.uint8)

def shrink(rgba, factor=3):
    h, w = rgba.shape[:2]
    size = (max(1, round(w / factor)), max(1, round(h / factor)))
    f = rgba.astype(np.float32)
    al = f[..., 3:] / 255.0
    pre = [np.asarray(Image.fromarray((f[..., i] * al[..., 0]).astype(np.float32), "F").resize(size, Image.BOX)) for i in range(3)]
    cov = np.asarray(Image.fromarray(al[..., 0].astype(np.float32), "F").resize(size, Image.BOX))
    rgb = np.dstack(pre) / np.maximum(cov[..., None], 1e-3)
    out = np.where(cov > 0.55, 255, np.where(cov > 0.14, 70, 0))
    rgb[out == 70] = (20, 24, 40)
    im = Image.fromarray(np.dstack([np.clip(rgb, 0, 255), out]).astype(np.uint8), "RGBA")
    box = im.getbbox()
    return im.crop(box) if box else im

if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for name, (board, box, closed) in ITEMS.items():
        img = Image.open(SRC / f"{board}.jpg").convert("RGB").resize((2576, 1093), Image.LANCZOS)
        shrink(cut(img, box, closed, board == "1128509"), {"tambang": 1.9, "peti": 2.0, "perahu": 2.1}.get(name, 3)).save(OUT / f"{name}.png")
    print(len(ITEMS), "benda")
