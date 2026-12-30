# Star Zone — Project Context
- Version: v0.1 | Engine: Godot 4.x | Branch: main
- Target: Android landscape; 640x360 logical viewport; stretch=canvas_items, aspect=expand.
- Renderer: gl_compatibility; pixel art uses Nearest filtering and integer-friendly scaling.
- Palette: deep space #071321, panel #101F30, steel #26394D, white #F1F5F9, red #DC2626, gold #F59E0B, cyan #38BDF8.
- Character: Ryu dan SELURUH karakter (termasuk NPC/crew) dihasilkan lewat PixelForge
  (Universal LPC). Frame target 48x48, transparent PNG, nearest filter, integer-friendly
  scale, dark 1-2 px outline. Sprite LPC asli 64x64; perlu pemotongan/koreksi bodi saat masuk engine.
- Outfit: karakter LPC bebas (ras/set/pakaian/warna). Suit astronot, aksesori, dan warna
  dipilih saat karakter dibuat. Ryu = kombinasi ras+set+warna yang dipilih, bukan aset kaku.
- Weapons are modular: empty-hand poses only; attach weapon scenes at WeaponSocket (Marker2D).
- Universal LPC / PixelForge dipakai untuk SEMUA karakter (MC & NPC).
- Lingkungan: tile & objek 32x32 dari paket aset milik pemilik ide (assets/tilesets/apollo, assets/objects).
- Vertical Slice: first ship interior (cockpit + crew quarters), mobile controls, interaction loop.
- Folders: scenes/{ship,player,ui}, scripts/{autoload,player,ui}, assets/{sprites/characters,ui/icons,tilesets/ship,tilesets/apollo,objects,preview}.
- Character animation sheets planned: ryu_core_sheet.png, ryu_life_sheet.png, ryu_combat_sheet.png
  (LPC sheets; 64x64 source). Generated animation sheets pending AutoSprite credits.
- Status: scaffold + playable placeholder ship slice in progress; karakter dihasilkan via PixelForge.
  Sheet animasi karakter LPC dipakai saat atlas diimpor; placeholder prosedural sementara.

## v0.3.0
Zoom kapal/planet, ruang kebun, lemari Ryu, rakit pod. Rincian dan status uji: `PROMPT-lanjutan.md`.
