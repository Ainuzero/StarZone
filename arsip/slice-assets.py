#!/usr/bin/env python3
"""
Automatic Asset Slicer for Star Zone reference sheets.
- Flood-fills pure black exterior backgrounds to alpha=0 (preserving dark interior outlines).
- Extracts Apollo 01 exterior ship sprite (05).
- Extracts 32x32 floor tileset from 09-flooring-tileset.jpg.
- Extracts individual transparent object PNGs from 10..17 object sheets.
- Generates a visual contact sheet (sliced-preview.png) for verification.
"""
from collections import deque
import os
import shutil
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.abspath(__file__))
REFS = os.path.join(ROOT, "references")
OUT = os.path.join(ROOT, "assets", "sliced")


def flood_clear_black(img: Image.Image, thresh: int = 24) -> Image.Image:
    """Turn only exterior connected near-black pixels transparent via edge flood-fill."""
    rgba = img.convert("RGBA")
    w, h = rgba.size
    px = rgba.load()
    visited = bytearray(w * h)
    q = deque()

    def is_bg(x: int, y: int) -> bool:
        r, g, b, a = px[x, y]
        return a > 0 and r <= thresh and g <= thresh and b <= thresh

    for x in range(w):
        if is_bg(x, 0):
            visited[x] = 1
            q.append((x, 0))
        if is_bg(x, h - 1):
            visited[(h - 1) * w + x] = 1
            q.append((x, h - 1))
    for y in range(h):
        if is_bg(0, y) and not visited[y * w]:
            visited[y * w] = 1
            q.append((0, y))
        if is_bg(w - 1, y) and not visited[y * w + w - 1]:
            visited[y * w + w - 1] = 1
            q.append((w - 1, y))

    while q:
        cx, cy = q.popleft()
        px[cx, cy] = (0, 0, 0, 0)
        for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
            if 0 <= nx < w and 0 <= ny < h:
                idx = ny * w + nx
                if not visited[idx] and is_bg(nx, ny):
                    visited[idx] = 1
                    q.append((nx, ny))
    return rgba


def trim_alpha(img: Image.Image, pad: int = 0) -> Image.Image:
    bbox = img.getbbox()
    if not bbox:
        return img
    x1, y1, x2, y2 = bbox
    w, h = img.size
    return img.crop((max(0, x1 - pad), max(0, y1 - pad), min(w, x2 + pad), min(h, y2 + pad)))


def extract_ship_exterior() -> Image.Image:
    src = Image.open(os.path.join(REFS, "05-ship-exterior-top.jpg"))
    clean = trim_alpha(flood_clear_black(src, thresh=22))
    # Resize cleanly to 320px width for space-flight sprite (NEAREST keeps pixel crispness)
    aspect = clean.height / clean.width
    ship = clean.resize((320, round(320 * aspect)), Image.Resampling.NEAREST)
    out_path = os.path.join(OUT, "apollo01-exterior.png")
    ship.save(out_path)
    print(f"[exterior] -> {out_path} ({ship.size})")
    return ship


def find_1d_segments(active: list[bool], min_len: int = 8, merge_gap: int = 3) -> list[tuple[int, int]]:
    segs = []
    start = None
    for i, v in enumerate(active):
        if v and start is None:
            start = i
        elif not v and start is not None:
            segs.append((start, i))
            start = None
    if start is not None:
        segs.append((start, len(active)))
    merged = []
    for s, e in segs:
        if merged and s - merged[-1][1] <= merge_gap:
            merged[-1] = (merged[-1][0], e)
        else:
            merged.append((s, e))
    return [(s, e) for s, e in merged if e - s >= min_len]


def extract_floor_tiles() -> list[Image.Image]:
    """Slice all 72 square floor tiles from 09-flooring-tileset.jpg into 32x32 PNGs + atlas."""
    src = Image.open(os.path.join(REFS, "09-flooring-tileset.jpg")).convert("RGB")
    w, h = src.size
    px = src.load()
    # 3 columns x 3 sections layout below title
    col_ranges = [(0, int(w * 0.34)), (int(w * 0.34), int(w * 0.67)), (int(w * 0.67), w)]
    row_ranges = [(int(h * 0.14), int(h * 0.42)), (int(h * 0.43), int(h * 0.71)), (int(h * 0.72), h)]
    names = [
        "corridor", "crew_quarters", "pantry",
        "cockpit", "bathroom", "storage",
        "engine", "lounge", "meeting",
    ]

    floor_dir = os.path.join(OUT, "floors")
    os.makedirs(floor_dir, exist_ok=True)
    atlas = Image.new("RGBA", (8 * 32, 9 * 32), (0, 0, 0, 0))
    all_tiles = []
    sec_idx = 0

    for ri, (ry1, ry2) in enumerate(row_ranges):
        for ci, (cx1, cx2) in enumerate(col_ranges):
            sec_name = names[ri * 3 + ci]
            # Skip label text strip at top of section by finding rows with bright wide blocks
            y_active = []
            for y in range(ry1, ry2):
                non_black = sum(1 for x in range(cx1, cx2) if max(px[x, y]) > 24)
                y_active.append(non_black > (cx2 - cx1) * 0.25)
            y_bands = [b for b in find_1d_segments(y_active, min_len=45, merge_gap=3)]
            tiles_found = []
            for by1, by2 in y_bands[-2:]:  # last 2 tall bands are the 2 rows of 4 tiles
                ay1, ay2 = ry1 + by1, ry1 + by2
                x_active = []
                for x in range(cx1, cx2):
                    non_black = sum(1 for y in range(ay1, ay2) if max(px[x, y]) > 24)
                    x_active.append(non_black > (ay2 - ay1) * 0.45)
                for bx1, bx2 in find_1d_segments(x_active, min_len=45, merge_gap=2):
                    ax1, ax2 = cx1 + bx1, cx1 + bx2
                    crop = src.crop((ax1 + 2, ay1 + 2, ax2 - 2, ay2 - 2))
                    tile = crop.resize((32, 32), Image.Resampling.NEAREST).convert("RGBA")
                    tiles_found.append(tile)
            for ti, tile in enumerate(tiles_found[:8]):
                tile.save(os.path.join(floor_dir, f"{sec_name}_{ti}.png"))
                atlas.paste(tile, (ti * 32, sec_idx * 32))
                all_tiles.append(tile)
            print(f"[floors] {sec_name}: {len(tiles_found)} tiles")
            sec_idx += 1

    atlas.save(os.path.join(OUT, "floor-atlas-32x32.png"))
    return all_tiles


def extract_object_sheet(filename: str, category: str, target_cols_x_frac: float = 0.25) -> list[tuple[str, Image.Image]]:
    """Slice all sprite cells from a 4-way rotation object sheet."""
    src = Image.open(os.path.join(REFS, filename)).convert("RGB")
    w, h = src.size
    px = src.load()
    x_start = int(w * target_cols_x_frac)
    y_start = int(h * 0.14)

    # Find horizontal object rows
    y_active = []
    for y in range(y_start, h):
        cnt = sum(1 for x in range(x_start, w) if max(px[x, y]) > 24)
        y_active.append(cnt > 8)
    y_bands = find_1d_segments(y_active, min_len=18, merge_gap=4)

    cat_dir = os.path.join(OUT, category)
    os.makedirs(cat_dir, exist_ok=True)
    extracted = []

    for r_idx, (by1, by2) in enumerate(y_bands):
        ay1, ay2 = max(0, y_start + by1 - 3), min(h, y_start + by2 + 3)
        x_active = []
        for x in range(x_start, w):
            cnt = sum(1 for y in range(ay1, ay2) if max(px[x, y]) > 24)
            x_active.append(cnt > 3)
        x_bands = find_1d_segments(x_active, min_len=14, merge_gap=6)
        saved_col = 0
        for bx1, bx2 in x_bands:
            ax1, ax2 = max(0, x_start + bx1 - 4), min(w, x_start + bx2 + 4)
            cell = src.crop((ax1, ay1, ax2, ay2))
            clean = trim_alpha(flood_clear_black(cell, thresh=26), pad=1)
            if clean.width < 10 or clean.height < 10:
                continue
            # Filter out stray small label fragments (e.g. "SA)") anywhere near left margin
            if clean.width < 16 or clean.height < 16:
                continue
            scale = 0.28 if w >= 1800 else 0.45
            nw = max(8, round(clean.width * scale))
            nh = max(8, round(clean.height * scale))
            spr = clean.resize((nw, nh), Image.Resampling.NEAREST)
            out_name = f"row{r_idx}_col{saved_col}.png"
            spr.save(os.path.join(cat_dir, out_name))
            extracted.append((f"{category}/{out_name}", spr))
            saved_col += 1

    print(f"[{category}] sliced {len(extracted)} sprites across {len(y_bands)} rows")
    return extracted


def build_contact_sheet(items: list[tuple[str, Image.Image]]) -> None:
    cols = 10
    cell = 72
    pad = 6
    rows = max(1, (len(items) + cols - 1) // cols)
    sheet = Image.new("RGBA", (pad + cols * (cell + pad), pad + rows * (cell + pad)), (22, 30, 46, 255))
    draw = ImageDraw.Draw(sheet)
    for idx, (_name, spr) in enumerate(items):
        r, c = divmod(idx, cols)
        ox = pad + c * (cell + pad)
        oy = pad + r * (cell + pad)
        draw.rectangle([ox, oy, ox + cell - 1, oy + cell - 1], fill=(38, 48, 68, 255))
        # Fit into cell preserving aspect
        fit = min((cell - 8) / spr.width, (cell - 8) / spr.height, 2.0)
        dw, dh = max(1, int(spr.width * fit)), max(1, int(spr.height * fit))
        rs = spr.resize((dw, dh), Image.Resampling.NEAREST)
        sheet.paste(rs, (ox + (cell - dw) // 2, oy + (cell - dh) // 2), rs)
    prev_path = os.path.join(ROOT, "assets", "sliced-preview.png")
    sheet.save(prev_path)
    print(f"[preview] -> {prev_path} ({len(items)} items)")


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    extract_ship_exterior()
    extract_floor_tiles()

    sheets = [
        ("10-storage-workshop-objects.jpg", "workshop", 0.272),
        ("11-pantry-bar-objects.jpg", "pantry", 0.268),
        ("12-lounge-eva-suit-rack-objects.jpg", "lounge", 0.278),
        ("13-bedroom-objects.jpg", "bedroom", 0.268),
        ("14-bathroom-objects.jpg", "bathroom", 0.268),
        ("15-engine-room-objects.jpg", "engine", 0.20),
        ("17-cockpit-objects.jpg", "cockpit", 0.268),
    ]
    preview_items = []
    for fname, cat, xfrac in sheets:
        items = extract_object_sheet(fname, cat, xfrac)
        preview_items.extend(items[:10])  # sample up to 10 per category on contact sheet

    build_contact_sheet(preview_items)

    # Sync sliced assets into both godot-project/assets/sliced and prototype/assets/sliced
    for target in (
        os.path.join(ROOT, "godot-project", "assets", "sliced"),
        os.path.join(ROOT, "prototype", "assets", "sliced"),
    ):
        if os.path.exists(target):
            shutil.rmtree(target)
        shutil.copytree(OUT, target)
        print(f"[sync] -> {target}")


if __name__ == "__main__":
    main()
