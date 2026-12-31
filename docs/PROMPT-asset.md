# Prompt universal aset Star Zone

Cara pakai: unggah `docs/referensi_gaya_aset.png` ke generator gambar, tempel prompt di bawah, lalu isi bagian ASSET REQUEST di akhir.

```
You are creating 2D game assets for "Star Zone", a cozy sci-fi pixel-art space RPG on Android.
The attached image is the STYLE REFERENCE. New assets must look like they belong to the same set.
Its magenta background is only a backdrop. Do not copy the objects shown unless requested.

STYLE
- Detailed HD pixel art (16/32-bit inspired), crisp pixel edges, no blur, no painterly or 3D-render look.
- Thin dark navy outline around every object (not pure black).
- Soft cel shading with 3-4 tones per material; light comes from the top-left.
- Ship palette: off-white and cool grey hull, blue-grey gunmetal, navy shadows, small orange/yellow hazard
  stripes, cyan glow for screens and energy.
- Nature palette: saturated but soft greens, warm sand and terracotta for desert, pale blue and white for ice.
- Cozy and clean, light wear only. No gore, no brands, no existing game or film characters.

CAMERA
- Top-down 3/4 view (like Stardew Valley): the top face and the front face are visible.
- Orthographic, no perspective distortion, object facing the viewer (south) unless I ask for other directions.
- Floor and ground textures are straight top-down.

SCALE (a standing adult character is about 48 px tall inside a 64x64 cell)
- Small item/pickup: 32-48 px. Rock or bush: 40-64 px. Tree: about 64x112 px.
- Furniture: 64-150 px. Large machine or platform: 150-200 px.
- Ship or pod module: about 300x210 px, side pointing right = front.
- Ground texture: 256x256, seamlessly tileable.

OUTPUT RULES
- Flat solid magenta #FF00FF background (except seamless textures). No gradient, floor, or cast shadow
  outside the object. Do not use magenta inside the object.
- No text, labels, numbers, watermark, UI frame, or grid lines.
- One object centred with empty margin. If I ask for several, lay them out in an evenly spaced grid,
  same scale, not touching each other.
- If I ask for 4 directions: one row in the order back, left, front, right, identical design and size.

ASSET REQUEST
Asset: [what you want]
Theme/biome: [ship interior / forest / desert / ice / other]
Size: [target px]
Variants: [number]
Directions: [front only / 4 directions]
Extra details: [colours, function, mood]
```

## Contoh isian
Asset: ancient alien ruin pillar with a glowing rune
Theme/biome: forest
Size: 96x80
Variants: 3
Directions: front only
Extra details: mossy stone, small cyan glow

## Catatan
- Generator jarang menghasilkan ukuran piksel yang tepat. Kirim hasil aslinya (resolusi penuh), nanti dipotong,
  dibuat transparan, dan diperkecil saat dipasang.
- Karakter dan pakaian tetap memakai Universal LPC beserta kreditnya, jadi jangan dibuat dengan prompt ini.
