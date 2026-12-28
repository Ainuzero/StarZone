# Ryu — Animation / SpriteFrames Specification
**Target:** 48x48 px per frame, transparent PNG, nearest filter, integer-friendly scale, dark 1–2 px outline.
**Palette:** suit #F1F5F9/#FFFFFF; red #DC2626; gold #F59E0B; hair/outline #172536.
**Outfit:** original chibi sci-fi Normal Suit; short dark wolfcut. No Universal LPC.
**Weapon rule:** no katana/firearm pixels in character sheets. Empty-hand poses only; attach weapon scene to WeaponSocket (Marker2D).

## Sheet 1 — ryu_core_sheet.png (priority)
idle_down, idle_up, idle_left, idle_right; walk_down, walk_up, walk_left, walk_right; crouch, jump, roll, open_stand, open_crouch.
Left/right may share frames via flip_h only after visual validation.

## Sheet 2 — ryu_life_sheet.png
sit, sit_cross_legged, eat_stand, eat_sit, crawl, prone, sleep, faint, dead.

## Sheet 3 — ryu_combat_sheet.png
unarmed_punch, unarmed_kick, unarmed_block, unarmed_combo;
katana_slash_up, katana_slash_side, katana_thrust, katana_block, katana_combo;
gun_aim, gun_shoot, gun_reload.
All weapon animations are empty-hand poses. Weapon is a separate Sprite2D under WeaponSocket.

## Godot mapping
- One SpriteFrames animation per name above; core movement loops at 8–10 FPS.
- One animation frame = one 48x48 cell. Keep pivot/feet baseline consistent.
- Import: Filter = Nearest; Mipmaps = Off; Repeat = Disabled; compression lossless.
- Current implementation creates all animation slots at runtime. Until sheets are generated/imported, Ryu uses a procedural placeholder drawn by player.gd.
- AutoSprite generated Ryu base character. Eight-direction animation pack is pending: balance is 12 credits; one eight-direction pack costs 15 credits.
