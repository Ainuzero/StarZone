extends RefCounted
## Penampilan Ryu: lembar 576x512 (baris 0-3 jalan, 4-7 diam).

const DEFAULT := {
	"style": "asli", "skin": "light", "head": "heads_human_male",
	"hair": "hair_messy1", "hair_color": "black",
	"shirt": "torso_clothes_longsleeve", "shirt_color": "navy",
	"pants": "legs_pants", "pants_color": "charcoal",
	"shoes": "feet_boots_fold", "shoes_color": "brown",
	"acc": "", "acc_color": "white",
}
const TINTS := {"white": "ffffff", "black": "4a4a55", "red": "ef5350", "blue": "4fa3ff", "gold": "f5b83d", "green": "63d471", "purple": "b98cff"}

static func current() -> Dictionary:
	var d := DEFAULT.duplicate()
	d.merge(GameState.data.get("look", {}), true)
	return d

static func sheet(eva: bool, look: Dictionary = {}) -> Texture2D:
	if eva:
		return load("res://assets/sprites/characters/ryu-eva.png")
	var k := look if not look.is_empty() else current()
	var base: Texture2D = load("res://assets/sprites/characters/ryu-casual.png")
	if k.style == "asli" and k.acc == "":
		return base
	var out: Image
	if k.style == "asli":
		out = base.get_image()
		out.convert(Image.FORMAT_RGBA8)
	else:
		out = _custom(k)
	if k.acc != "":
		_wear(out, k)
	return ImageTexture.create_from_image(out)

static func _custom(k: Dictionary) -> Image:
	var parts := [["body", k.skin], [k.head, k.skin], [k.pants, k.pants_color], [k.shoes, k.shoes_color],
		[k.shirt, k.shirt_color], [k.hair, k.hair_color]]
	var walk := NpcGenerator.build_sheet({"sex": "male", "parts": parts}).get_image()
	var out := Image.create_empty(576, 512, false, Image.FORMAT_RGBA8)
	out.blit_rect(walk, Rect2i(0, 0, 576, 256), Vector2i.ZERO)
	for row in 4:
		for col in 2:
			out.blit_rect(walk, Rect2i(0, row * 64, 64, 64), Vector2i(col * 64, (row + 4) * 64))
	return out

static func _wear(out: Image, k: Dictionary) -> void:
	var acc: Image = (load("res://assets/wardrobe/acc_%s.png" % k.acc) as Texture2D).get_image()
	acc.convert(Image.FORMAT_RGBA8)
	var tint := Color(TINTS.get(k.acc_color, "ffffff") as String)
	for y in acc.get_height():
		for x in acc.get_width():
			var c := acc.get_pixel(x, y)
			if c.a > 0.0:
				acc.set_pixel(x, y, c * tint)
	out.blend_rect(acc, Rect2i(0, 0, 576, 256), Vector2i.ZERO)
	for row in 4:
		for col in 2:
			out.blend_rect(acc, Rect2i(0, row * 64, 64, 64), Vector2i(col * 64, (row + 4) * 64))
