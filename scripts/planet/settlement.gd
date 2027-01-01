extends Node2D
## Satu pemukiman (desa, kota, atau kerajaan): bangunan, perabot, dan warganya.
## Dibuat saat pemain mendekat, dibuang saat jauh. Tata letak dalam satuan ubin dari pusat.
const Layout := preload("res://scripts/planet/settlement_layout.gd")
const ART := "res://assets/env/kota/%s.png"
const Modular := preload("res://scripts/planet/modular.gd")
const House := preload("res://scripts/planet/house.gd")
const Medieval := preload("res://scripts/medieval_housing/medieval_house.gd")
const ROLES := {
	"desa": ["Petani", "Peternak", "Tukang Kayu", "Penimba Air", "Pedagang"],
	"kota": ["Pedagang", "Pengajar", "Mahasiswa", "Koki", "Pandai Besi", "Penjaga"],
	"kerajaan": ["Penjaga", "Penjaga", "Bangsawan", "Juru Tulis", "Pedagang", "Pelayan"],
}
const LINES := [
	"Selamat datang di %s, Penjelajah.",
	"Jarang ada kapal dari langit mendarat dekat %s.",
	"Kalau tersesat, ikuti saja jalan tanahnya.",
	"Di %s, sumur dan pasar selalu ramai pagi hari.",
	"Reruntuhan tua itu lebih tua dari %s.",
]

var info: Dictionary        ## {type, name, center, half}
var world: Node2D           ## induk y-sort
var walkable: Callable
var dialog: CanvasLayer
var directions: Callable    ## teks arah ke tempat lain
var center := Vector2.ZERO  ## posisi piksel pusat (salinan terdekat dari pemain)
var blocks: Array[Rect2] = []
var nodes: Array[Node] = []
var houses: Array[Node] = []
var people: Array[Npc] = []
var _waiting: Array = []    ## [seed, posisi, peran] belum dimunculkan

func _ready() -> void:
	var items: Array = Layout.items(info.type, info.half) + Modular.extras(info.type, info.half)
	var lots: Array[Rect2] = []  # lahan rumah yang bisa dimasuki, dikosongkan dari benda lain
	for item in items:
		if Medieval.MAP.has(item[0]):
			lots.append(Rect2(center + item[1] * 32.0 + Vector2(-132, -156), Vector2(264, 190)))
	for item in items:
		var feet: Vector2 = center + item[1] * 32.0
		if Medieval.MAP.has(item[0]) or item[2] == "dekal" or not lots.any(func(l): return l.has_point(feet)):
			_place(item[0], feet, item[2])
	var r := RandomNumberGenerator.new()
	r.seed = hash(info.name)
	var roles: Array = ROLES[info.type]
	var spots: Array = Layout.people(info.type, info.half)
	for i in spots.size():
		var where: Vector2 = center + spots[i] * 32.0
		for lot in lots:
			if lot.has_point(where):
				where.y = lot.end.y + 8.0
		_waiting.append([r.randi() % 900000 + 100, where, roles[i % roles.size()]])

## kind: "bangunan" dan "benda" menghalangi, "hias" bisa dilewati, "dekal" di bawah kaki.
func _place(art: String, feet: Vector2, kind: String) -> void:
	if Medieval.MAP.has(art):
		_shadow(feet, 150.0)
		var m := Medieval.new()
		m.key = Medieval.MAP[art]
		m.at = feet
		m.world = world
		m.neighbours = houses
		m.dialog = dialog
		add_child(m)
		houses.append(m)
		_warm_light(feet)
		return
	if House.SPECS.has(art):
		var h := House.new()
		h.art = art
		h.at = feet
		h.world = world
		add_child(h)
		houses.append(h)
		blocks.append_array(h.blocks)
		return
	var s := Sprite2D.new()
	art = Modular.SWAP.get(art, art)
	s.texture = Modular.texture(art.substr(2)) if art.begins_with("m:") else load(ART % art)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var size: Vector2 = s.texture.get_size()
	s.offset = Vector2(0, -size.y * 0.5)
	s.position = feet
	if kind == "dekal":
		s.z_index = -5
	else:  # urutkan setara pemain (14 px di atas kaki)
		s.position.y -= 14.0
		s.offset.y += 14.0
	world.add_child(s)
	nodes.append(s)
	match kind:
		"bangunan":
			var tall := size.y * 0.42
			blocks.append(Rect2(feet + Vector2(-size.x * 0.43, -tall), Vector2(size.x * 0.86, tall - 6.0)))
		"tembok":
			blocks.append(Rect2(feet + Vector2(-size.x * 0.5, -30.0), Vector2(size.x, 28.0)))
		"tembok_tegak":
			blocks.append(Rect2(feet + Vector2(-size.x * 0.5, -50.0), Vector2(size.x, 50.0)))
		"benda":
			var w := minf(size.x * 0.7, 100.0)
			blocks.append(Rect2(feet + Vector2(-w * 0.5, -16.0), Vector2(w, 14.0)))

## Bayangan bulat lembut di bawah bangunan: memberi kesan bangunan berdiri di atas tanah.
func _shadow(feet: Vector2, w: float) -> void:
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0.5))
	g.set_color(1, Color(0, 0, 0, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 128
	tex.height = 128
	var s := Sprite2D.new()
	s.texture = tex
	s.position = feet + Vector2(0, -2)
	s.scale = Vector2(w / 128.0, w * 0.45 / 128.0)
	s.z_index = -5
	world.add_child(s)
	nodes.append(s)

## Lampu hangat di depan tiap rumah (menyala sore/malam).
func _warm_light(feet: Vector2) -> void:
	var l := PointLight2D.new()
	l.position = feet + Vector2(0, -28)
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 96
	tex.height = 96
	l.texture = tex
	l.texture_scale = 2.2
	l.color = Color(1.0, 0.80, 0.48)
	l.energy = 0.7
	l.add_to_group("warm_light")
	world.add_child(l)

## Warga dimunculkan satu per frame supaya pembuatan lembar karakter tidak membuat patah-patah.
func _process(_delta: float) -> void:
	if _waiting.is_empty():
		return
	var next: Array = _waiting.pop_front()
	var data := NpcGenerator.generate(next[0])
	data.role = next[2]
	var n := Npc.new()
	n.data = data
	n.position = next[1]
	n.walkable = walkable
	n.talked.connect(_talk)
	world.add_child(n)
	people.append(n)
	nodes.append(n)

func _talk(n: Npc) -> void:
	var line: String = LINES[int(n.data.seed) % LINES.size()]
	if "%s" in line:
		line = line % info.name
	dialog.open("%s · %s" % [n.data.name, n.data.role], "%s\n\n%s" % [line, directions.call()])

func _exit_tree() -> void:
	for n in nodes:
		if is_instance_valid(n):
			n.queue_free()
