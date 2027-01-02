// Generate MC Ryu spritesheets (Casual + NASA Apollo EVA Suit) for Star Zone
// Hair: Short Black Wolfcut | EVA Helmet: White Hard-Shell + Clear Glass Visor
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "..");
const PROJECT = path.join(ROOT, "Universal-LPC-Spritesheet-Character-Generator-master");
const { PNG } = await import(path.join(PROJECT, "node_modules/pngjs/lib/png.js"));
const OUT = path.join(__dirname, "assets");
fs.mkdirSync(OUT, { recursive: true });

const { itemMetadata } = await import(path.join(PROJECT, "dist/item-metadata.js"));
const { itemLayers } = await import(path.join(PROJECT, "dist/layers-metadata.js"));

const BODY_TYPE = "male";
const FRAME = 64;
const COLS = 9;

const OUTFITS = {
  casual: [
    { id: "body", recolor: "light" },
    { id: "legs_pants", recolor: "charcoal" },
    { id: "feet_boots_basic", recolor: "walnut" },
    { id: "torso_clothes_longsleeve", recolor: "white" },
    { id: "torso_jacket_collared", fileVariant: "navy" },
    { id: "belt_leather", recolor: "brown" },
    { id: "shoulders_epaulets", recolor: "yellow" },
    { id: "heads_human_male", recolor: "light" },
    { id: "face_neutral", recolor: "light" },
    { id: "hair_messy1", recolor: "black" },
  ],
  eva: [
    { id: "body", recolor: "light" },
    { id: "legs_pants", recolor: "white" },
    { id: "feet_boots_basic", recolor: "white" },
    { id: "torso_clothes_longsleeve", recolor: "white" },
    { id: "torso_jacket_collared", fileVariant: "white" },
    { id: "arms_gloves", recolor: "silver" },
    { id: "heads_human_male", recolor: "light" },
    { id: "face_neutral", recolor: "light" },
    { id: "hair_messy1", recolor: "black" },
  ],
};

const pngCache = new Map();
function readPng(relPath) {
  if (!pngCache.has(relPath)) {
    const full = path.join(PROJECT, "spritesheets", relPath);
    if (!fs.existsSync(full)) return null;
    pngCache.set(relPath, PNG.sync.read(fs.readFileSync(full)));
  }
  return pngCache.get(relPath);
}

function hexToRgb(hex) {
  const m = /^#?([a-f\d]{2})([a-f\d]{2})([a-f\d]{2})$/i.exec(hex);
  return m ? [parseInt(m[1], 16), parseInt(m[2], 16), parseInt(m[3], 16)] : null;
}

function buildRecolorMap(itemId, targetName) {
  const meta = itemMetadata[itemId];
  const recolor = meta?.recolors?.[0];
  if (!recolor || !targetName) return null;
  const mat = recolor.material;
  const ver = recolor.default || "ulpc";
  const baseMeta = JSON.parse(
    fs.readFileSync(path.join(PROJECT, "palette_definitions", mat, `meta_${mat}.json`), "utf8"),
  );
  if (targetName === baseMeta.base) return null;
  const palettes = JSON.parse(
    fs.readFileSync(path.join(PROJECT, "palette_definitions", mat, `${mat}_${ver}.json`), "utf8"),
  );
  const src = palettes[baseMeta.base];
  const dst = palettes[targetName];
  if (!src || !dst) return null;
  return src.map((c, i) => [hexToRgb(c), hexToRgb(dst[i])]).filter(([a, b]) => a && b);
}

function applyRecolor(r, g, b, map) {
  if (!map) return [r, g, b];
  for (const [src, dst] of map) {
    if (Math.abs(r - src[0]) <= 1 && Math.abs(g - src[1]) <= 1 && Math.abs(b - src[2]) <= 1) {
      return dst;
    }
  }
  return [r, g, b];
}

function collectLayers(selections) {
  const layers = [];
  for (const sel of selections) {
    const meta = itemMetadata[sel.id];
    if (!meta) continue;
    const recolorMap = buildRecolorMap(sel.id, sel.recolor);
    for (let n = 1; n < 10; n++) {
      const layer = itemLayers[sel.id]?.[`layer_${n}`];
      if (!layer) continue;
      let p = layer[BODY_TYPE];
      if (!p) continue;
      for (const [k, v] of Object.entries(meta.replace_in_path || {})) {
        for (const [alias, target] of Object.entries(v)) {
          if (p.includes("${" + k + "}") && /Human_Male/.test(alias)) {
            p = p.replace("${" + k + "}", target);
          }
        }
      }
      if (p.includes("${")) continue;
      layers.push({
        zPos: layer.zPos,
        path: p,
        itemId: sel.id,
        recolorMap: sel.fileVariant ? null : recolorMap,
        fileVariant: sel.fileVariant || null,
      });
    }
  }
  layers.sort((a, b) => a.zPos - b.zPos);
  return layers;
}

function readLayerAnim(layer, anim) {
  if (layer.fileVariant) {
    let png = readPng(`${layer.path}${anim}/${layer.fileVariant}.png`);
    if (!png && anim === "idle") png = readPng(`${layer.path}walk/${layer.fileVariant}.png`);
    return png;
  }
  let png = readPng(`${layer.path}${anim}.png`);
  if (!png && anim === "idle") png = readPng(`${layer.path}walk.png`);
  return png;
}

function blendPx(buf, di, r, g, b, sa) {
  const a = sa / 255;
  const inv = 1 - a;
  buf[di] = Math.round(r * a + buf[di] * inv);
  buf[di + 1] = Math.round(g * a + buf[di + 1] * inv);
  buf[di + 2] = Math.round(b * a + buf[di + 2] * inv);
  buf[di + 3] = Math.round(Math.min(255, sa + buf[di + 3] * inv));
}

function setPx(buf, bufW, ox, oy, x, y, r, g, b, a = 255) {
  if (x < 0 || x >= FRAME || y < 0 || y >= FRAME) return;
  const di = ((oy + y) * bufW + (ox + x)) * 4;
  blendPx(buf, di, r, g, b, a);
}

function rectPx(buf, bufW, ox, oy, x, y, w, h, r, g, b, a = 255) {
  for (let py = y; py < y + h; py++) {
    for (let px = x; px < x + w; px++) {
      setPx(buf, bufW, ox, oy, px, py, r, g, b, a);
    }
  }
}

function drawLayerFrame(dst, dstW, dstH, dstX, dstY, layers, anim, dirRow, frameCol) {
  for (const layer of layers) {
    const png = readLayerAnim(layer, anim);
    if (!png) continue;
    const cols = Math.floor(png.width / FRAME);
    const rows = Math.floor(png.height / FRAME);
    const sr = rows === 1 ? 0 : Math.min(dirRow, rows - 1);
    const sc = Math.min(frameCol, cols - 1);
    for (let y = 0; y < FRAME; y++) {
      const dy = dstY + y;
      if (dy < 0 || dy >= dstH) continue;
      for (let x = 0; x < FRAME; x++) {
        const dx = dstX + x;
        if (dx < 0 || dx >= dstW) continue;
        const si = ((sr * FRAME + y) * png.width + (sc * FRAME + x)) * 4;
        const sa = png.data[si + 3];
        if (sa === 0) continue;
        const [r, g, b] = applyRecolor(png.data[si], png.data[si + 1], png.data[si + 2], layer.recolorMap);
        const di = (dy * dstW + dx) * 4;
        blendPx(dst, di, r, g, b, sa);
      }
    }
  }
}

// Add short black wolfcut layered nape & side wisps
function drawWolfcutAccents(buf, bufW, ox, oy, dirRow) {
  const dark = [14, 17, 24];
  const mid = [30, 35, 46];
  if (dirRow === 2) {
    // Front: slightly flared wolfcut side nape strands peeking behind ears/jaw
    setPx(buf, bufW, ox, oy, 22, 30, ...dark);
    setPx(buf, bufW, ox, oy, 21, 31, ...mid);
    setPx(buf, bufW, ox, oy, 22, 31, ...dark);
    setPx(buf, bufW, ox, oy, 41, 30, ...dark);
    setPx(buf, bufW, ox, oy, 42, 31, ...mid);
    setPx(buf, bufW, ox, oy, 41, 31, ...dark);
  } else if (dirRow === 0) {
    // Back: tapered shaggy wolfcut nape layers
    rectPx(buf, bufW, ox, oy, 26, 30, 12, 2, ...dark);
    rectPx(buf, bufW, ox, oy, 27, 32, 10, 2, ...mid);
    setPx(buf, bufW, ox, oy, 25, 31, ...dark);
    setPx(buf, bufW, ox, oy, 38, 31, ...dark);
    setPx(buf, bufW, ox, oy, 29, 34, ...dark);
    setPx(buf, bufW, ox, oy, 34, 34, ...dark);
  } else if (dirRow === 1) {
    // Left: back nape tail flare
    rectPx(buf, bufW, ox, oy, 36, 28, 3, 4, ...dark);
    setPx(buf, bufW, ox, oy, 38, 31, ...mid);
    setPx(buf, bufW, ox, oy, 39, 32, ...dark);
  } else if (dirRow === 3) {
    // Right: back nape tail flare
    rectPx(buf, bufW, ox, oy, 25, 28, 3, 4, ...dark);
    setPx(buf, bufW, ox, oy, 25, 31, ...mid);
    setPx(buf, bufW, ox, oy, 24, 32, ...dark);
  }
}

// NASA Apollo PLSS Backpack (behind character for front/sides, full view for back)
function drawApolloBackpack(buf, bufW, ox, oy, dirRow) {
  const out = [46, 54, 68];
  const hi = [238, 242, 247];
  const base = [212, 220, 232];
  const shade = [166, 178, 196];
  const red = [208, 62, 52];
  const vent = [72, 82, 98];

  if (dirRow === 0) {
    // Back view: full bulky white PLSS pack
    rectPx(buf, bufW, ox, oy, 22, 28, 20, 22, ...out);
    rectPx(buf, bufW, ox, oy, 23, 29, 18, 20, ...base);
    rectPx(buf, bufW, ox, oy, 24, 29, 16, 4, ...hi);
    // Red stripe near top
    rectPx(buf, bufW, ox, oy, 24, 31, 4, 2, ...red);
    rectPx(buf, bufW, ox, oy, 36, 31, 4, 2, ...red);
    // Vent & panels
    rectPx(buf, bufW, ox, oy, 29, 33, 6, 4, ...vent);
    rectPx(buf, bufW, ox, oy, 25, 39, 14, 7, ...shade);
    rectPx(buf, bufW, ox, oy, 29, 41, 6, 3, ...vent);
    // Harness straps around hips
    rectPx(buf, bufW, ox, oy, 24, 49, 4, 2, ...vent);
    rectPx(buf, bufW, ox, oy, 36, 49, 4, 2, ...vent);
  } else if (dirRow === 1) {
    // Facing left -> PLSS pack on right side (back)
    rectPx(buf, bufW, ox, oy, 38, 29, 8, 20, ...out);
    rectPx(buf, bufW, ox, oy, 39, 30, 6, 18, ...base);
    rectPx(buf, bufW, ox, oy, 39, 30, 4, 4, ...hi);
    rectPx(buf, bufW, ox, oy, 40, 32, 4, 2, ...red);
    rectPx(buf, bufW, ox, oy, 41, 37, 3, 4, ...vent);
    rectPx(buf, bufW, ox, oy, 41, 44, 3, 3, ...shade);
  } else if (dirRow === 3) {
    // Facing right -> PLSS pack on left side (back)
    rectPx(buf, bufW, ox, oy, 18, 29, 8, 20, ...out);
    rectPx(buf, bufW, ox, oy, 19, 30, 6, 18, ...base);
    rectPx(buf, bufW, ox, oy, 21, 30, 4, 4, ...hi);
    rectPx(buf, bufW, ox, oy, 20, 32, 4, 2, ...red);
    rectPx(buf, bufW, ox, oy, 20, 37, 3, 4, ...vent);
    rectPx(buf, bufW, ox, oy, 20, 44, 3, 3, ...shade);
  } else if (dirRow === 2) {
    // Front view: top corners of PLSS shoulder pods peeking behind helmet
    rectPx(buf, bufW, ox, oy, 19, 25, 4, 10, ...out);
    rectPx(buf, bufW, ox, oy, 20, 26, 2, 8, ...base);
    rectPx(buf, bufW, ox, oy, 41, 25, 4, 10, ...out);
    rectPx(buf, bufW, ox, oy, 42, 26, 2, 8, ...base);
  }
}

// Chest control module & harness straps matching Image 1
function drawApolloSuitChestDetails(buf, bufW, ox, oy, dirRow) {
  const out = [52, 60, 74];
  const white = [236, 240, 246];
  const shade = [174, 184, 200];
  const strap = [64, 72, 86];
  if (dirRow === 2) {
    // Chest display/life-support unit
    rectPx(buf, bufW, ox, oy, 27, 37, 10, 8, ...out);
    rectPx(buf, bufW, ox, oy, 28, 38, 8, 6, ...white);
    rectPx(buf, bufW, ox, oy, 29, 39, 3, 2, 92, 185, 245); // blue screen
    rectPx(buf, bufW, ox, oy, 33, 39, 2, 2, ...shade);
    setPx(buf, bufW, ox, oy, 29, 42, 220, 68, 60); // tiny red switch
    setPx(buf, bufW, ox, oy, 31, 42, 92, 185, 245);
    // Harness straps on hips
    rectPx(buf, bufW, ox, oy, 25, 47, 4, 2, ...strap);
    rectPx(buf, bufW, ox, oy, 35, 47, 4, 2, ...strap);
  } else if (dirRow === 1) {
    // Side chest unit protruding left
    rectPx(buf, bufW, ox, oy, 24, 37, 4, 7, ...out);
    rectPx(buf, bufW, ox, oy, 25, 38, 2, 5, ...white);
    setPx(buf, bufW, ox, oy, 25, 39, 92, 185, 245);
  } else if (dirRow === 3) {
    // Side chest unit protruding right
    rectPx(buf, bufW, ox, oy, 36, 37, 4, 7, ...out);
    rectPx(buf, bufW, ox, oy, 37, 38, 2, 5, ...white);
    setPx(buf, bufW, ox, oy, 38, 39, 92, 185, 245);
  }
}

// White Apollo Hard-Shell Helmet with CLEAR Glass Visor (kaca bening)
function drawApolloHelmetClearVisor(buf, bufW, ox, oy, dirRow) {
  const cx = 31.5;
  const cy = 22.0;

  if (dirRow === 0) {
    // Back view: solid white rounded Apollo helmet shell + side pods + neck ring
    for (let y = 7; y <= 35; y++) {
      for (let x = 18; x <= 45; x++) {
        const nx = (x - cx) / 13.0;
        const ny = (y - cy) / 13.0;
        const d = Math.hypot(nx, ny);
        if (d <= 1.04) {
          if (d > 0.92) setPx(buf, bufW, ox, oy, x, y, 52, 60, 74);
          else if (ny < -0.25) setPx(buf, bufW, ox, oy, x, y, 242, 245, 250);
          else if (ny < 0.45) setPx(buf, bufW, ox, oy, x, y, 218, 225, 236);
          else setPx(buf, bufW, ox, oy, x, y, 178, 188, 204);
        }
      }
    }
    // Side camera pods
    rectPx(buf, bufW, ox, oy, 17, 17, 3, 6, 90, 98, 114);
    rectPx(buf, bufW, ox, oy, 44, 17, 3, 6, 90, 98, 114);
    // Neck seal ring
    rectPx(buf, bufW, ox, oy, 22, 33, 20, 3, 120, 130, 148);
    return;
  }

  if (dirRow === 2) {
    // Front view: thick white hard shell on top & sides + CLEAR glass visor centered over face
    for (let y = 6; y <= 35; y++) {
      for (let x = 18; x <= 45; x++) {
        const nx = (x - cx) / 13.4;
        const ny = (y - 21.0) / 13.6;
        const d = Math.hypot(nx, ny);
        // Visor window centered at y=24.8 so eyes, face & wolfcut bangs show clearly
        const vx = (x - cx) / 9.8;
        const vy = (y - 24.8) / 8.2;
        const vd = Math.hypot(vx, vy);

        if (d <= 1.04 && vd > 1.0) {
          if (d > 0.93) setPx(buf, bufW, ox, oy, x, y, 52, 60, 74);
          else if (ny < -0.22) setPx(buf, bufW, ox, oy, x, y, 244, 247, 252);
          else setPx(buf, bufW, ox, oy, x, y, 214, 222, 234);
        } else if (vd <= 1.0 && vd > 0.87) {
          setPx(buf, bufW, ox, oy, x, y, 76, 86, 102, 235);
        } else if (vd <= 0.87) {
          // CLEAR glass visor (kaca bening)
          setPx(buf, bufW, ox, oy, x, y, 175, 235, 255, 22);
          if (vx > -0.66 && vx < -0.24 && vy > -0.64 && vy < -0.22) {
            setPx(buf, bufW, ox, oy, x, y, 255, 255, 255, 110);
          }
        }
      }
    }
    rectPx(buf, bufW, ox, oy, 17, 17, 3, 6, 82, 92, 108);
    rectPx(buf, bufW, ox, oy, 44, 17, 3, 6, 82, 92, 108);
    rectPx(buf, bufW, ox, oy, 22, 33, 20, 3, 130, 140, 156);
    rectPx(buf, bufW, ox, oy, 24, 34, 16, 1, 185, 195, 210);
    return;
  }

  // Side views (1 = left, 3 = right): smooth curved clear visor in front of face
  const facingLeft = dirRow === 1;
  const vcx = facingLeft ? 23.0 : 40.0;
  const vcy = 24.5;
  for (let y = 6; y <= 35; y++) {
    for (let x = 18; x <= 45; x++) {
      const nx = (x - cx) / 13.2;
      const ny = (y - 21.0) / 13.4;
      const d = Math.hypot(nx, ny);
      if (d > 1.04) continue;
      const vd = Math.hypot((x - vcx) / 7.4, (y - vcy) / 7.6);
      if (vd <= 1.0 && d <= 0.94) {
        if (vd > 0.84) setPx(buf, bufW, ox, oy, x, y, 76, 86, 102, 230);
        else {
          setPx(buf, bufW, ox, oy, x, y, 175, 235, 255, 24);
          if (ny < 0.05 && ny > -0.3) setPx(buf, bufW, ox, oy, x, y, 255, 255, 255, 95);
        }
      } else {
        if (d > 0.93) setPx(buf, bufW, ox, oy, x, y, 52, 60, 74);
        else if (ny < -0.22) setPx(buf, bufW, ox, oy, x, y, 244, 247, 252);
        else setPx(buf, bufW, ox, oy, x, y, 214, 222, 234);
      }
    }
  }
  // Side comm/camera pod on temple
  const podX = facingLeft ? 30 : 30;
  rectPx(buf, bufW, ox, oy, podX, 17, 4, 5, 90, 100, 116);
  rectPx(buf, bufW, ox, oy, 22, 33, 20, 3, 130, 140, 156);
}

function generateOutfit(name, selections, isEva) {
  console.log(`Generating ${name}...`);
  const layers = collectLayers(selections);
  const W = COLS * FRAME;
  const H = 8 * FRAME;
  const png = new PNG({ width: W, height: H });

  const renderCell = (col, rowOffset, anim, dir) => {
    const ox = col * FRAME;
    const oy = (rowOffset + dir) * FRAME;
    // If EVA and facing front/sides, draw PLSS backpack first so body sits in front
    if (isEva && dir !== 0) drawApolloBackpack(png.data, W, ox, oy, dir);
    drawLayerFrame(png.data, W, H, ox, oy, layers, anim, dir, col);
    drawWolfcutAccents(png.data, W, ox, oy, dir);
    if (isEva) {
      drawApolloSuitChestDetails(png.data, W, ox, oy, dir);
      drawApolloHelmetClearVisor(png.data, W, ox, oy, dir);
      if (dir === 0) drawApolloBackpack(png.data, W, ox, oy, dir);
    }
  };

  for (let dir = 0; dir < 4; dir++) {
    for (let col = 0; col < COLS; col++) renderCell(col, 0, "walk", dir);
    for (let col = 0; col < 2; col++) renderCell(col, 4, "idle", dir);
  }

  const outPath = path.join(OUT, `ryu-${name}.png`);
  fs.writeFileSync(outPath, PNG.sync.write(png));
  console.log(`  Saved -> ${outPath}`);
  return png;
}

const casual = generateOutfit("casual", OUTFITS.casual, false);
const eva = generateOutfit("eva", OUTFITS.eva, true);

// 3× crisp preview image
const scale = 3;
const pad = 8;
const cell = FRAME * scale;
const pw = pad + 4 * (cell + pad);
const ph = pad + 2 * (cell + pad);
const preview = new PNG({ width: pw, height: ph });
for (let i = 0; i < preview.data.length; i += 4) {
  preview.data[i] = 18; preview.data[i + 1] = 24; preview.data[i + 2] = 36; preview.data[i + 3] = 255;
}
const order = [2, 3, 1, 0]; // down, right, left, up
[casual, eva].forEach((sheet, rowIdx) => {
  order.forEach((dir, colIdx) => {
    const ox = pad + colIdx * (cell + pad);
    const oy = pad + rowIdx * (cell + pad);
    for (let y = 0; y < cell; y++) {
      for (let x = 0; x < cell; x++) {
        const di = ((oy + y) * pw + (ox + x)) * 4;
        preview.data[di] = 32; preview.data[di + 1] = 40; preview.data[di + 2] = 56; preview.data[di + 3] = 255;
      }
    }
    const syBase = (4 + dir) * FRAME;
    for (let y = 0; y < FRAME; y++) {
      for (let x = 0; x < FRAME; x++) {
        const si = ((syBase + y) * sheet.width + x) * 4;
        const sa = sheet.data[si + 3];
        if (!sa) continue;
        for (let dy = 0; dy < scale; dy++) {
          for (let dx = 0; dx < scale; dx++) {
            const di = ((oy + y * scale + dy) * pw + (ox + x * scale + dx)) * 4;
            blendPx(preview.data, di, sheet.data[si], sheet.data[si + 1], sheet.data[si + 2], sa);
          }
        }
      }
    }
  });
});
const prevPath = path.join(OUT, "ryu-preview.png");
fs.writeFileSync(prevPath, PNG.sync.write(preview));
console.log(`Saved preview -> ${prevPath}`);
