extends Node2D
## Apollo 01: rangka tetap + potongan bongkar pasang (assets/ship/parts). Koordinat = piksel denah.

signal spot_used(action: String)

const SHELL := preload("res://assets/ship/apollo01_shell.png")
const EXTERIOR := preload("res://assets/ship/apollo01_exterior.png")
const DATA := "res://assets/ship/parts/parts.json"
const SAVE := "user://layout_v3.json"
const LAYER := {"floor": -3, "wall": -2, "door": -1, "furn": 0}
var parts := {}
var layout: Array = []  # [[nama, x, y, balik?], ...]  balik: 1 mendatar, 2 tegak, 3 keduanya
var default_layout: Array = []
var inside: Array[Rect2] = []
var nodes: Array[Node2D] = []  # sejajar dengan layout
var _extra: Array[Node] = []
var _solid: Array[Rect2] = []
const LIGHTS := [
	[Vector2(370, 500), "#67E8F9", 2.2], [Vector2(933, 225), "#FFD9A0", 1.8], [Vector2(1285, 225), "#FFD9A0", 2.0],
	[Vector2(1625, 780), "#5EEAD4", 1.8], [Vector2(2250, 560), "#7DD3FC", 2.4], [Vector2(1642, 500), "#FCA5A5", 1.0], [Vector2(1285, 810), "#D89CFF", 1.6],
	[Vector2(1700, 360), "#FDE68A", 1.6], [Vector2(1050, 760), "#A7F3D0", 1.6], [Vector2(690, 360), "#93C5FD", 1.4],
]

func _ready() -> void:
	y_sort_enabled = true
	var bg := Sprite2D.new()
	bg.texture = SHELL
	bg.centered = false
	bg.z_index = -4
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(bg)
	var space := CanvasLayer.new()
	space.layer = -10
	var stars := TextureRect.new()
	stars.texture = preload("res://assets/env/stars.png")
	stars.stretch_mode = TextureRect.STRETCH_TILE
	stars.set_anchors_preset(Control.PRESET_FULL_RECT)
	stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	space.add_child(stars)
	add_child(space)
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
		l.energy = 0.2
		l.add_to_group("ship_lamp")
		add_child(l)
	load_layout()
	rebuild()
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

func load_layout() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	parts = data.parts
	default_layout = data.layout
	inside.clear()
	for r in data.inside:
		inside.append(Rect2(r[0], r[1], r[2], r[3]))
	layout = default_layout.duplicate(true)
	if FileAccess.file_exists(SAVE):
		var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
		if saved is Array:
			layout = saved.filter(func(p): return p is Array and p.size() >= 3 and parts.has(p[0]))

func save_layout() -> void:
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(layout))

func piece_rect(i: int) -> Rect2:
	var p: Dictionary = parts[layout[i][0]]
	return Rect2(layout[i][1], layout[i][2], p.w, p.h)

func flip_of(i: int) -> int:
	return int(layout[i][3]) if layout[i].size() > 3 else 0

func rebuild() -> void:
	for n in nodes + _extra:
		remove_child(n)
		n.queue_free()
	nodes.clear()
	_extra.clear()
	_solid.clear()
	for lamp in get_children():
		if lamp.is_in_group("ship_lamp"):
			lamp.visible = not layout.is_empty()
	for i in layout.size():
		var p: Dictionary = parts[layout[i][0]]
		var r := piece_rect(i)
		var flip := flip_of(i)
		var n: Node2D
		if p.kind == "door":
			n = preload("res://scripts/ship/door.gd").new()
			n.position = r.get_center()
			n.theme = p.theme
			n.kind = p.door
			n.vertical = p.vertical
			n.scale = Vector2(-1.0 if flip & 1 else 1.0, -1.0 if flip & 2 else 1.0)
		else:
			var s := Sprite2D.new()
			s.texture = load("res://assets/ship/parts/%s.png" % layout[i][0])
			s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			s.position = Vector2(r.get_center().x, r.end.y - 14.0)
			s.offset = Vector2(0, 14.0 - r.size.y * 0.5)
			s.flip_h = flip & 1 != 0
			s.flip_v = flip & 2 != 0
			n = s
		# Pintu deploy adalah bagian lantai: karakter menginjaknya.
		n.z_index = -1 if layout[i][0] == "deploy" else LAYER[p.kind]
		add_child(n)
		nodes.append(n)
		for f in [p.foot, p.get("foot2", [0, 0, 0, 0])]:
			if f[2] > 0 and f[3] > 0:
				var at := Vector2(f[0], f[1])
				if flip & 1:
					at.x = p.w - f[0] - f[2]
				if flip & 2:
					at.y = p.h - f[1] - f[3]
				_solid.append(Rect2(r.position + at, Vector2(f[2], f[3])))
		if p.action != "":
			_add_spot(p.action, Vector2(r.get_center().x, r.get_center().y - 14.0 if p.action == "Deploy Pad" else r.end.y - 22.0))

func _add_spot(action: String, at: Vector2) -> void:
	var a := Area2D.new()
	a.set_script(preload("res://scripts/ship/interactable.gd"))
	a.display_name = action
	a.position = at
	var shape := CollisionShape2D.new()
	shape.shape = CircleShape2D.new()
	shape.shape.radius = 34.0
	a.add_child(shape)
	a.used.connect(func(): spot_used.emit(action))
	add_child(a)
	_extra.append(a)

func spots() -> Array:
	return _extra

## Titik = posisi kaki.
func is_walkable(p: Vector2) -> bool:
	for b in _solid:
		if b.has_point(p):
			return false
	for w in inside:
		if w.has_point(p):
			return true
	return false

## Titik bebas terdekat (dipakai setelah mengedit atau pulang dari planet).
func free_spot(p: Vector2) -> Vector2:
	for radius in range(0, 700, 12):
		for k in 16:
			var q := p + Vector2.from_angle(k * TAU / 16.0) * radius
			if is_walkable(q + Vector2(0, 14)):
				return q
	return p
