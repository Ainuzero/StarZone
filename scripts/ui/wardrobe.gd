extends "res://scripts/ui/option_panel.gd"
## Lemari kamar Ryu.

const Look := preload("res://scripts/player/look.gd")
const NAMES := {
	"asli": "Seragam Kapten", "kustom": "Kustom", "": "Tanpa",
	"heads_human_male": "Biasa", "heads_human_male_plump": "Bulat", "heads_human_male_gaunt": "Tirus",
	"hair_afro": "Afro", "hair_bob": "Bob", "hair_plain": "Polos", "hair_buzzcut": "Cepak", "hair_longhawk": "Mohawk",
	"hair_dreadlocks_short": "Gimbal", "hair_ponytail": "Kuncir", "hair_long": "Panjang", "hair_pixie": "Pixie",
	"hair_messy1": "Acak", "hair_bangsshort": "Poni", "hair_curly_short": "Keriting",
	"torso_clothes_longsleeve": "Lengan panjang", "torso_clothes_longsleeve2_polo": "Polo",
	"torso_clothes_longsleeve_formal": "Formal", "torso_clothes_shortsleeve": "Lengan pendek",
	"torso_clothes_longsleeve2_vneck": "Kerah V", "torso_clothes_vest": "Rompi",
	"legs_pants": "Panjang", "legs_pants2": "Santai", "legs_formal": "Formal", "legs_cuffed": "Gulung",
	"feet_boots_basic": "Bot", "feet_boots_fold": "Bot lipat", "feet_shoes_basic": "Sepatu",
	"kacamata": "Kacamata", "visor": "Visor", "topi": "Topi", "bandana": "Bandana", "headphone": "Headphone", "syal": "Syal",
	"light": "Terang", "amber": "Kuning langsat", "olive": "Zaitun", "taupe": "Sawo", "bronze": "Perunggu", "brown": "Cokelat",
	"black": "Hitam", "white": "Putih", "red": "Merah", "blue": "Biru", "gold": "Emas", "green": "Hijau", "purple": "Ungu",
	"navy": "Biru tua", "charcoal": "Arang", "maroon": "Marun", "teal": "Toska", "gray": "Abu", "forest": "Hijau tua",
	"yellow": "Kuning", "orange": "Jingga", "pink": "Merah muda", "tan": "Krem", "sky": "Biru muda",
	"blonde": "Pirang", "chestnut": "Kastanye", "dark_brown": "Cokelat tua", "ash": "Abu perak", "platinum": "Platina",
}
var _sprite := TextureRect.new()
var _sheet: Texture2D
var _dir := 2
var _time := 0.0

func start(target: Node) -> void:
	player = target
	var items: Dictionary = NpcGenerator.catalog().items
	var ramps: Dictionary = NpcGenerator.catalog().ramps
	var pick := func(slot: String) -> Array:
		return items.keys().filter(func(k): return items[k].slot == slot and items[k].layers.any(func(l): return l.has("male")))
	var cloth: Array = ramps.cloth.keys()
	build("Lemari Ryu", [
		["style", "Gaya", ["asli", "kustom"]],
		["acc", "Aksesori", ["", "kacamata", "visor", "topi", "bandana", "headphone", "syal"]],
		["acc_color", "Warna aksesori", Look.TINTS.keys()],
		["hair", "Rambut", pick.call("hair")], ["hair_color", "Warna rambut", ramps.hair.keys()],
		["head", "Wajah", pick.call("head_male")], ["skin", "Kulit", NpcGenerator.SKINS["Manusia"]],
		["shirt", "Baju", pick.call("shirt")], ["shirt_color", "Warna baju", cloth],
		["pants", "Celana", pick.call("pants")], ["pants_color", "Warna celana", cloth],
		["shoes", "Sepatu", pick.call("shoes")], ["shoes_color", "Warna sepatu", cloth],
	], Look.current())
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_sprite.set_anchors_preset(Control.PRESET_FULL_RECT)
	preview.add_child(_sprite)
	var turn := _button("Putar", func():
		_dir = (_dir + 1) % 4
		_draw_frame())
	preview.add_child(turn)

func changed(key: String) -> void:
	if not key in ["style", "acc", "acc_color"]:
		config.style = "kustom"

func pretty(value: String) -> String:
	return NAMES.get(value, value.capitalize())

func refresh() -> void:
	_sheet = Look.sheet(false, config)
	_draw_frame()

func _draw_frame() -> void:
	var atlas := AtlasTexture.new()
	atlas.atlas = _sheet
	atlas.region = Rect2((1 + int(_time * 9.0) % 8) * 64, _dir * 64, 64, 64)
	_sprite.texture = atlas

func _process(delta: float) -> void:
	if _sheet:
		_time += delta
		_draw_frame()
