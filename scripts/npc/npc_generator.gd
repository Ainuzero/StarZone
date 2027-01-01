class_name NpcGenerator
extends RefCounted
## Pembuat NPC deterministik dari seed, memakai lapisan LPC hasil ekspor PixelForge. Semua NPC dewasa.

const DIR := "res://assets/npc/"
const NAMES := {
	"male": ["Arga", "Bima", "Dimas", "Eko", "Galih", "Juna", "Raka", "Satria", "Kael", "Orin"],
	"female": ["Ayu", "Citra", "Dewi", "Kirana", "Laras", "Maya", "Nadia", "Sekar", "Lyra", "Vega"],
}
const ROLES := ["Pilot", "Teknisi", "Medis", "Koki", "Peneliti", "Penjaga", "Botanis"]
const TRAITS := ["tenang", "ceria", "teliti", "pemberani", "pendiam", "usil", "setia"]
const SKINS := {"Manusia": ["light", "amber", "olive", "taupe", "bronze", "brown"], "Orc": ["green"], "Serigala": ["brown", "bronze", "taupe"], "Goblin": ["green"]}
static var _catalog: Dictionary

static func catalog() -> Dictionary:
	if _catalog.is_empty():
		_catalog = JSON.parse_string(FileAccess.get_file_as_string(DIR + "catalog.json"))
	return _catalog

static func _pick(rng: RandomNumberGenerator, list: Array) -> Variant:
	return list[rng.randi() % list.size()]

## Hanya item yang punya lapisan untuk jenis kelamin tersebut.
static func _slot(slot: String, sex: String) -> Array:
	return catalog().items.keys().filter(func(k): return catalog().items[k].slot == slot and catalog().items[k].layers.any(func(l): return l.has(sex)))

static func _color(rng: RandomNumberGenerator, item: String, wanted: Array = []) -> String:
	var it: Dictionary = catalog().items[item]
	if it.mat == null:
		return ""
	var ramp: Dictionary = catalog().ramps[it.mat]
	var ok := wanted.filter(func(c): return ramp.has(c))
	return _pick(rng, ok if not ok.is_empty() else ramp.keys())

static func generate(seed_value: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var sex: String = _pick(rng, ["male", "female"])
	var roll := rng.randf()
	var species := "Manusia" if roll < 0.7 else ("Orc" if roll < 0.8 else ("Serigala" if roll < 0.9 else "Goblin"))
	var head: String
	match species:
		"Manusia": head = _pick(rng, _slot("head_" + sex, sex))
		"Orc": head = "heads_orc_" + sex
		"Serigala": head = "heads_wolf_" + sex
		_: head = "heads_goblin"
	var skin: String = _pick(rng, SKINS[species])
	var parts := [["body", skin], [head, skin]]
	for slot in ["pants", "shoes", "shirt"]:
		var item: String = _pick(rng, _slot(slot, sex))
		parts.append([item, _color(rng, item)])
	if species == "Manusia" or species == "Orc":
		var hair: String = _pick(rng, _slot("hair", sex))
		parts.append([hair, _color(rng, hair)])
	return {
		"seed": seed_value, "name": _pick(rng, NAMES[sex]), "sex": sex, "species": species,
		"age": rng.randi_range(21, 55), "role": _pick(rng, ROLES), "trait": _pick(rng, TRAITS),
		"skill": rng.randi_range(1, 5), "parts": parts,
	}

## Lembar jalan 576x256: baris atas, kiri, bawah, kanan; kolom 0 = diam.
static func build_sheet(npc: Dictionary) -> ImageTexture:
	var layers := []
	for part in npc.parts:
		var it: Dictionary = catalog().items[part[0]]
		for l in it.layers:
			if l.has(npc.sex):
				layers.append([int(l.z), layers.size(), l[npc.sex], it, part[1]])
	layers.sort_custom(func(a, b): return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	var out := Image.create_empty(576, 256, false, Image.FORMAT_RGBA8)
	for l in layers:
		var img: Image = (load(DIR + "layers/" + l[2]) as Texture2D).get_image()
		img.convert(Image.FORMAT_RGBA8)
		_recolor(img, l[3], l[4])
		out.blend_rect(img, Rect2i(0, 0, 576, 256), Vector2i.ZERO)
	return ImageTexture.create_from_image(out)

static func _recolor(img: Image, it: Dictionary, color: String) -> void:
	if color == "" or it.mat == null or color == it.base:
		return
	var from: Array = catalog().ramps[it.mat][it.base]
	var to: Array = catalog().ramps[it.mat][color]
	var map := {}
	for i in from.size():
		map[Color(from[i]).to_rgba32()] = Color(to[mini(i, to.size() - 1)])
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.0:
				var hit: Variant = map.get(Color(c, 1.0).to_rgba32())
				if hit != null:
					img.set_pixel(x, y, Color(hit, c.a))
