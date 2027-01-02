#!/usr/bin/env python3
"""
slice_asset2.py — Pemotong otomatis sprite sheet asset bank memakai Pillow (tanpa OpenCV).

Cocok dijalankan di PC maupun Termux (Android):
    pip install pillow

Contoh pemakaian:
    # Potong semua biom dari folder chroma/ (otomatis ubah #FF00FF -> transparan RGBA)
    python3 slice_asset2.py --all

    # Potong satu biom tertentu saja
    python3 slice_asset2.py --biome 01_river

    # Potong dari PNG transparan langsung
    python3 slice_asset2.py --all --use-transparent

    # Paksa semua tile grid di-resize ke 32x32 (Nearest Neighbor, aman untuk pixel art)
    python3 slice_asset2.py --all --resize-tile 32
"""

import argparse
import json
import os
from collections import deque
from PIL import Image


CHROMA_KEY = (255, 0, 255)


def is_chroma(rgb, tol=8):
    r, g, b = rgb[:3]
    return abs(r - CHROMA_KEY[0]) <= tol and abs(g - CHROMA_KEY[1]) <= tol and abs(b - CHROMA_KEY[2]) <= tol


def chroma_to_rgba(img: Image.Image, tol=8) -> Image.Image:
    """Ubah piksel latar chroma-key #FF00FF menjadi transparan RGBA."""
    rgba = img.convert("RGBA")
    px = rgba.load()
    w, h = rgba.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if is_chroma((r, g, b), tol=tol):
                px[x, y] = (0, 0, 0, 0)
    return rgba


def trim_transparent(img: Image.Image, pad=0) -> Image.Image:
    """Crop rapat batas alpha > 0 dengan padding opsional."""
    bbox = img.getbbox()
    if not bbox:
        return img
    x0, y0, x1, y1 = bbox
    w, h = img.size
    x0 = max(0, x0 - pad)
    y0 = max(0, y0 - pad)
    x1 = min(w, x1 + pad)
    y1 = min(h, y1 + pad)
    return img.crop((x0, y0, x1, y1))


def find_islands_pillow(rgba: Image.Image, min_area=100, gap_merge=2):
    """
    Deteksi bounding box tiap objek terpisah (prop/decal/tile) murni pakai Pillow.
    Menggunakan BFS 8-arah pada kanal alpha > 0.
    """
    w, h = rgba.size
    alpha = rgba.getchannel("A").load()
    visited = bytearray(w * h)
    boxes = []

    neighbors = [(-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (1, -1), (-1, 1), (1, 1)]
    if gap_merge > 1:
        # Perluas pencarian sederhana untuk menggabungkan fragmen sangat dekat (mis. titik air / batu kecil)
        neighbors = [
            (dx, dy)
            for dy in range(-gap_merge, gap_merge + 1)
            for dx in range(-gap_merge, gap_merge + 1)
            if not (dx == 0 and dy == 0)
        ]

    for sy in range(h):
        row_off = sy * w
        for sx in range(w):
            if visited[row_off + sx] or alpha[sx, sy] == 0:
                continue
            q = deque([(sx, sy)])
            visited[row_off + sx] = 1
            min_x = max_x = sx
            min_y = max_y = sy
            area = 0
            while q:
                x, y = q.popleft()
                area += 1
                if x < min_x: min_x = x
                if x > max_x: max_x = x
                if y < min_y: min_y = y
                if y > max_y: max_y = y
                for dx, dy in neighbors:
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h:
                        nidx = ny * w + nx
                        if not visited[nidx] and alpha[nx, ny] > 0:
                            visited[nidx] = 1
                            q.append((nx, ny))
            if area >= min_area:
                boxes.append((min_x, min_y, max_x + 1, max_y + 1))

    # Urutkan dari atas ke bawah, lalu kiri ke kanan
    boxes.sort(key=lambda b: (b[1] // 48, b[0]))
    return boxes


def slice_grid(section_img: Image.Image, cols: int, rows: int, out_dir: str, prefix: str, resize_tile=None):
    """Potong bagian grid menjadi file tile individual row x col."""
    os.makedirs(out_dir, exist_ok=True)
    w, h = section_img.size
    count = 0
    for r in range(rows):
        y0 = int(round(r * h / rows))
        y1 = int(round((r + 1) * h / rows))
        for c in range(cols):
            x0 = int(round(c * w / cols))
            x1 = int(round((c + 1) * w / cols))
            tile = section_img.crop((x0, y0, x1, y1))
            if resize_tile:
                tile = tile.resize((resize_tile, resize_tile), Image.Resampling.NEAREST)
            out_path = os.path.join(out_dir, f"{prefix}_r{r}_c{c}.png")
            tile.save(out_path, "PNG")
            count += 1
    return count


def slice_islands(section_img: Image.Image, out_dir: str, prefix: str, min_area=120, pad=2, gap_merge=2):
    """Potong setiap prop / decal / transisi terpisah berdasarkan transparansi."""
    os.makedirs(out_dir, exist_ok=True)
    boxes = find_islands_pillow(section_img, min_area=min_area, gap_merge=gap_merge)
    for idx, box in enumerate(boxes):
        x0 = max(0, box[0] - pad)
        y0 = max(0, box[1] - pad)
        x1 = min(section_img.width, box[2] + pad)
        y1 = min(section_img.height, box[3] + pad)
        crop = section_img.crop((x0, y0, x1, y1))
        out_path = os.path.join(out_dir, f"{prefix}_{idx:02d}.png")
        crop.save(out_path, "PNG")
    return len(boxes)


def process_biome(biome_name: str, meta: dict, input_dir: str, output_dir: str, use_transparent=False, resize_tile=None):
    rel_file = meta["transparent_file"] if use_transparent else meta["chroma_file"]
    img_path = os.path.join(input_dir, rel_file)
    if not os.path.exists(img_path):
        print(f"[SKIP] File tidak ditemukan: {img_path}")
        return

    print(f"Memproses {biome_name} -> {img_path}")
    img = Image.open(img_path)
    rgba = img.convert("RGBA") if use_transparent else chroma_to_rgba(img)

    total_saved = 0
    for sec_name, cfg in meta["sections"].items():
        box = cfg["box"]  # [x0, y0, x1, y1]
        sec_img = rgba.crop(tuple(box))
        sec_out = os.path.join(output_dir, biome_name, sec_name)
        sec_type = cfg["type"]

        if sec_type == "mockup":
            os.makedirs(sec_out, exist_ok=True)
            sec_img.save(os.path.join(sec_out, f"{biome_name}_mockup.png"), "PNG")
            print(f"  - {sec_name}: 1 mockup")
            total_saved += 1
        elif sec_type == "grid":
            n = slice_grid(
                sec_img,
                cols=cfg["cols"],
                rows=cfg["rows"],
                out_dir=sec_out,
                prefix=f"{biome_name}_{sec_name}",
                resize_tile=resize_tile,
            )
            print(f"  - {sec_name}: {n} tile ({cfg['cols']}x{cfg['rows']})")
            total_saved += n
        elif sec_type == "islands":
            min_area = cfg.get("min_area", 120)
            n = slice_islands(
                sec_img,
                out_dir=sec_out,
                prefix=f"{biome_name}_{sec_name}",
                min_area=min_area,
                pad=2,
                gap_merge=2,
            )
            print(f"  - {sec_name}: {n} objek terdeteksi")
            total_saved += n

    print(f"  Total tersimpan: {total_saved} file PNG\n")


def main():
    parser = argparse.ArgumentParser(description="Pemotong otomatis biome sprite sheet asset bank (Pillow).")
    parser.add_argument("--map", default="asset2_slice_map.json", help="Path ke file JSON jalur potongan.")
    parser.add_argument("--input-dir", default=".", help="Folder induk berisi subfolder chroma/ dan transparent/.")
    parser.add_argument("--output-dir", default="sliced_asset2", help="Folder hasil potongan PNG.")
    parser.add_argument("--biome", help="Nama biom tertentu (mis. 01_river).")
    parser.add_argument("--all", action="store_true", help="Potong semua biom yang ada di slice_map.json.")
    parser.add_argument("--use-transparent", action="store_true", help="Baca dari folder transparent/ (RGBA langsung).")
    parser.add_argument("--resize-tile", type=int, default=None, help="Resize semua tile grid ke NxN px (Nearest Neighbor).")
    args = parser.parse_args()

    with open(args.map, "r", encoding="utf-8") as f:
        slice_map = json.load(f)

    if args.biome:
        if args.biome not in slice_map:
            raise SystemExit(f"Biom '{args.biome}' tidak ada. Pilihan: {', '.join(slice_map.keys())}")
        process_biome(args.biome, slice_map[args.biome], args.input_dir, args.output_dir, args.use_transparent, args.resize_tile)
    elif args.all:
        for bname, meta in slice_map.items():
            process_biome(bname, meta, args.input_dir, args.output_dir, args.use_transparent, args.resize_tile)
    else:
        parser.print_help()


if __name__ == "__main__":
    main()
