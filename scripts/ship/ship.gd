extends Node2D
## Apollo 01: latar dari denah, area jalan, interaksi, cahaya. Koordinat = piksel denah.

const MAP := preload("res://assets/ship/apollo01_cutout.png")
const EXTERIOR := preload("res://assets/ship/apollo01_exterior.png")
const GARDEN := preload("res://assets/env/garden_room.png")
const WALK: Array[Rect2] = [
	Rect2(625, 505, 1180, 112), # lorong tengah
	Rect2(218, 495, 397, 238), Rect2(600, 515, 40, 88), # mesin (kiri)
	Rect2(1795, 515, 45, 88), Rect2(1832, 465, 358, 270), # kokpit (kanan)
	# --- BARIS ATAS: 4 ruang, urut kanan -> kiri (dekat kokpit -> dekat mesin) ---
	Rect2(1542, 300, 270, 120), Rect2(1612, 410, 62, 110), # 1. Ruang Rapat (Meeting)
	Rect2(1120, 300, 405, 120), Rect2(1264, 410, 48, 110), # 2. Pantry
	Rect2(818, 300, 284, 120), Rect2(914, 410, 48, 110), # 3. Kamar Ryu (MC + kamar mandi)
	Rect2(638, 315, 164, 105), Rect2(700, 410, 48, 110), # 4. Kamar Kru (2 tempat tidur + kamar mandi)
	# --- BARIS BAWAH: 4 ruang, urut kanan -> kiri ---
	Rect2(1438, 690, 374, 240), Rect2(1610, 600, 56, 105), # 1. Ruang Deploy (drop-gate/pad)
	Rect2(1150, 690, 270, 240), Rect2(1262, 600, 52, 105), # 2. Produksi (kebun, herb, bioreaktor)
	Rect2(636, 690, 312, 240), Rect2(750, 600, 52, 105), # 3. Gudang & Workshop
	Rect2(964, 690, 170, 240), Rect2(1025, 600, 52, 105), # 4. Medis (body-scan pod)
]
const BLOCK: Array[Rect2] = [
	Rect2(228, 665, 105, 70), Rect2(415, 678, 90, 57), Rect2(520, 675, 80, 60),
	# --- BARIS ATAS (kanan -> kiri) ---
	Rect2(1690, 335, 105, 65), # meeting: meja briefing
	Rect2(1256, 312, 64, 40), Rect2(1340, 300, 45, 52), # pantry: counter + meja makan
	Rect2(830, 300, 70, 25), Rect2(960, 300, 42, 45), Rect2(1042, 390, 60, 30), Rect2(820, 398, 35, 22), # kamar Ryu
	Rect2(638, 370, 60, 50), Rect2(752, 315, 50, 105), # kamar kru: 2 ranjang + kamar mandi
	# --- BARIS BAWAH (kanan -> kiri) ---
	Rect2(1546, 728, 160, 130), Rect2(1440, 690, 65, 66), Rect2(1745, 690, 67, 66), Rect2(1440, 858, 120, 72), Rect2(1690, 858, 122, 72), # deploy: drop-gate/pad
	Rect2(1158, 726, 92, 40), Rect2(1158, 802, 92, 40), Rect2(1158, 878, 92, 40), # produksi: planter baris 1
	Rect2(1320, 726, 92, 40), Rect2(1320, 802, 92, 40), Rect2(1320, 878, 92, 40), # produksi: planter baris 2
	Rect2(645, 690, 87, 60), Rect2(835, 690, 110, 60), Rect2(638, 795, 100, 66), Rect2(828, 812, 72, 52), # gudang: rak & crate
	Rect2(795, 865, 88, 65), Rect2(645, 878, 54, 45), Rect2(905, 878, 36, 50), Rect2(912, 798, 34, 70), # gudang: workbench
	Rect2(968, 690, 54, 80), Rect2(1080, 700, 54, 190), Rect2(968, 832, 60, 55), # medis: body-scan pod
	Rect2(1900, 470, 80, 40),
	Rect2(1990, 672, 36, 48), Rect2(2040, 678, 62, 45), Rect2(2088, 505, 44, 100),
]
const SPOTS := [
	["KOKPIT", Vector2(2170, 560), "Cockpit Console"],
	["RAPAT", Vector2(1662, 340), "Meeting Table"],
	["MAKAN", Vector2(1400, 420), "Pantry"],
	["TIDUR", Vector2(875, 335), "Ryu Bed"],
	["KAMAR KRU", Vector2(690, 350), "Crew Bed"],
	["BAJU EVA", Vector2(1440, 310), "EVA Locker"],
	["REAKTOR", Vector2(370, 505), "Reactor"],
	["DEPLOY", Vector2(1638, 660), "Deploy Pad"],
	["KEBUN", Vector2(1285, 800), "Hydro Rack"],
	["RAKIT", Vector2(880, 775), "Workshop"],
	["MEDIS", Vector2(1050, 760), "Body-Scan Pod"],
	["LEMARI", Vector2(1076, 312), "Wardrobe"],
]
## [posisi, lebar, tegak]
const DOORS := [
	# pintu baris atas (kanan -> kiri): meeting, pantry, kamar Ryu, kamar kru
	[Vector2(1638, 470), 50.0, false], [Vector2(1288, 470), 50.0, false],
	[Vector2(933, 470), 50.0, false], [Vector2(724, 470), 50.0, false],
	# pintu baris bawah (kanan -> kiri): deploy, produksi, gudang, medis
	[Vector2(1638, 662), 54.0, false], [Vector2(1288, 662), 50.0, false],
	[Vector2(769, 662), 50.0, false], [Vector2(1051, 662), 50.0, false],
	[Vector2(630, 560), 88.0, true], [Vector2(1815, 560), 88.0, true],
]
const LIGHTS := [
	[Vector2(370, 500), "#67E8F9", 2.2], [Vector2(933, 225), "#FFD9A0", 1.8], [Vector2(1285, 225), "#FFD9A0", 2.0],
	[Vector2(1625, 780), "#5EEAD4", 1.8], [Vector2(2250, 560), "#7DD3FC", 2.4], [Vector2(1642, 500), "#FCA5A5", 1.0], [Vector2(1285, 810), "#D89CFF", 1.6],
	[Vector2(1700, 360), "#FDE68A", 1.6], [Vector2(1050, 760), "#A7F3D0", 1.6], [Vector2(690, 360), "#93C5FD", 1.4],
]

func _ready() -> void:
	y_sort_enabled = true
	var bg := Sprite2D.new()
	bg.texture = MAP
	bg.centered = false
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(bg)
	move_child(bg, 0)
	var space := CanvasLayer.new()
	space.layer = -10
	var stars := TextureRect.new()
	stars.texture = preload("res://assets/env/stars.png")
	stars.stretch_mode = TextureRect.STRETCH_TILE
	stars.set_anchors_preset(Control.PRESET_FULL_RECT)
	stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	space.add_child(stars)
	add_child(space)
	var garden := Sprite2D.new()
	garden.texture = GARDEN
	garden.centered = false
	garden.position = Vector2(1150, 672)
	garden.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(garden)
	move_child(garden, 1)
	for d in DOORS:
		var door := preload("res://scripts/ship/door.gd").new()
		door.position = d[0]
		door.width = d[1]
		door.vertical = d[2]
		add_child(door)
	var mod := CanvasModulate.new()
	mod.color = Color(0.74, 0.76, 0.86)
	add_child(mod)
	var g := Gradient.new()
	g.set_color(0, Color.WHITE)
	g.set_color(1, Color(1, 1, 1, 0))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 128
	tex.height = 128
	for d in LIGHTS:
		var l := PointLight2D.new()
		l.position = d[0]
		l.color = Color(d[1])
		l.texture = tex
		l.texture_scale = d[2]
		l.energy = 0.45
		add_child(l)
	for d in SPOTS:
		var a := Area2D.new()
		a.set_script(preload("res://scripts/ship/interactable.gd"))
		a.display_name = d[2]
		a.position = d[1]
		var shape := CollisionShape2D.new()
		shape.shape = CircleShape2D.new()
		shape.shape.radius = 34.0
		a.add_child(shape)
		# Tidak ada label teks di dalam ruangan (sesuai desain baru);
		# penanda interaksi memakai cincin lantai dari interactable.gd.
		add_child(a)
	var post := CanvasLayer.new()
	var r := ColorRect.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = preload("res://assets/shaders/hd2d_post.gdshader")
	r.material = m
	post.add_child(r)
	add_child(post)
	var player: StarZonePlayer = $Player
	player.walkable = is_walkable
	_camera = player.camera
	_camera.setup(Vector2(2576, 1104), 0.65)
	# Kulit luar kapal: muncul saat zoom lebih jauh dari "seluruh kapal".
	_hull.texture = EXTERIOR
	_hull.position = Vector2(1286.5, 552.5)
	_hull.scale = Vector2.ONE * (2471.0 / EXTERIOR.get_width())
	_hull.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_hull.z_index = 100
	_hull.light_mask = 0
	_hull.modulate.a = 0.0
	add_child(_hull)

var _hull := Sprite2D.new()
var _camera: ZoomCamera

func _process(_delta: float) -> void:
	var fit := _camera.fit_zoom()
	_hull.modulate.a = clampf((fit * 0.92 - _camera.zoom.x) / (fit * 0.17), 0.0, 1.0)

## Titik = posisi kaki.
func is_walkable(p: Vector2) -> bool:
	for b in BLOCK:
		if b.has_point(p):
			return false
	for w in WALK:
		if w.has_point(p):
			return true
	return false
