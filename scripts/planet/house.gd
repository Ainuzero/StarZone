extends Node
## Rumah modular yang bisa dimasuki: lantai, dinding, perabot, pintu, dinding depan dan atap.
## Titik acuan `at` = tengah garis depan rumah (di tanah).
const ART := "res://assets/env/rumah/%s.png"
const WALL := 64.0
const DOOR := 34.0
const SORT := 14.0  # pemain diurutkan 14 px di atas kakinya
const INK := Color("#34201c")
## lebar, kedalaman, tembok bawah, tembok atas, genteng, isi ruangan
const SPECS := {
	"rumah_kayu": [160, 112, "batu", "kayu", "genteng_merah", "rumah"],
	"rumah_jerami": [160, 112, "batu", "plester", "jerami", "rumah"],
	"rumah_jerami_2": [160, 112, "kayu", "plester", "jerami", "rumah"],
	"rumah_merah": [160, 112, "batu", "plester", "genteng_merah", "rumah"],
	"rumah_merah_2": [160, 112, "batu", "kayu", "genteng_merah", "rumah"],
	"rumah_batu": [160, 112, "batu", "batu", "genteng_batu", "rumah"],
	"akademi": [256, 144, "batu", "plester", "genteng_batu", "akademi"],
	"istana": [320, 160, "batu", "batu", "genteng_batu", "istana"],
}
## [perabot, x, y] dari titik acuan; jalur dari pintu (x -17..17) dibiarkan kosong.
const ROOMS := {
	"rumah": [["karpet", 0, -30], ["kasur", -54, -58], ["lemari", -20, -96], ["tungku", 18, -96],
		["sekat", 38, -62], ["toilet", 60, -84], ["meja", 50, -18], ["kursi", 26, -18]],
	"akademi": [["karpet", 0, -50], ["rak_buku", -100, -124], ["rak_buku", -50, -124], ["rak_buku", 50, -124],
		["rak_buku", 100, -124], ["meja", -74, -56], ["kursi", -44, -56], ["meja", 74, -56], ["kursi", 44, -56]],
	"istana": [["karpet", 0, -70], ["karpet", 0, -26], ["tahta", 0, -122], ["rak_buku", -124, -138],
		["tungku", -74, -138], ["lemari", 124, -138], ["meja", -100, -62], ["kursi", -70, -62],
		["meja", 100, -62], ["kursi", 70, -62], ["kasur", 128, -10]],
}

var art := "rumah_kayu"
var at := Vector2.ZERO
var world: Node2D
var blocks: Array[Rect2] = []
var is_inside := false
var is_open := false
var _parts: Array[Node] = []
var _front: Node2D
var _door := Sprite2D.new()
var _w := 160.0
var _d := 112.0
var _tex := {}

func _ready() -> void:
	var spec: Array = SPECS[art]
	_w = spec[0]
	_d = spec[1]
	for n in [spec[2], spec[3], spec[4], "lantai", "jendela", "batu"]:
		_tex[n] = load(ART % n)
	var floor_node := _canvas(at, _draw_floor)
	floor_node.z_index = -6
	_canvas(at + Vector2(0, -_d - 16.0), _draw_back)
	for item in ROOMS[spec[5]]:
		_furnish(item[0], Vector2(item[1], item[2]))
	_front = _canvas(at + Vector2(0, -SORT), _draw_front)
	_door.texture = load(ART % "pintu")
	_door.centered = false
	_door.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_door.offset = Vector2(0, -46.0 + SORT)
	_door.position = at + Vector2(-DOOR * 0.5, -SORT + 0.1)
	world.add_child(_door)
	_parts.append(_door)
	var side := (_w - DOOR) * 0.5
	blocks.append(Rect2(at + Vector2(-_w * 0.5, -_d - 4.0), Vector2(_w, 14)))
	blocks.append(Rect2(at + Vector2(-_w * 0.5 - 2.0, -_d), Vector2(10, _d)))
	blocks.append(Rect2(at + Vector2(_w * 0.5 - 8.0, -_d), Vector2(10, _d)))
	blocks.append(Rect2(at + Vector2(-_w * 0.5, -10), Vector2(side, 12)))
	blocks.append(Rect2(at + Vector2(DOOR * 0.5, -10), Vector2(side, 12)))

func _canvas(pos: Vector2, painter: Callable) -> Node2D:
	var n := Node2D.new()
	n.position = pos
	n.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	n.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	n.draw.connect(painter.bind(n))
	world.add_child(n)
	_parts.append(n)
	return n

func _furnish(item: String, offset: Vector2) -> void:
	var s := Sprite2D.new()
	s.texture = load(ART % item)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var size: Vector2 = s.texture.get_size()
	var feet := at + offset
	if item == "karpet":
		s.position = feet
		s.z_index = -5
	else:
		s.position = feet + Vector2(0, -SORT)
		s.offset = Vector2(0, -size.y * 0.5 + SORT)
		if item != "kursi":
			var deep := minf(size.y * 0.6, 34.0)
			blocks.append(Rect2(feet + Vector2(-size.x * 0.45, -deep), Vector2(size.x * 0.9, deep)))
	world.add_child(s)
	_parts.append(s)

func _tile(n: Node2D, name_: String, rect: Rect2, tint := Color.WHITE) -> void:
	n.draw_texture_rect(_tex[name_], rect, true, tint)

func _poly(n: Node2D, name_: String, points: PackedVector2Array, tint := Color.WHITE) -> void:
	var uvs := PackedVector2Array()
	for p in points:
		uvs.append(p / 32.0)
	n.draw_colored_polygon(points, tint, uvs, _tex[name_])

func _draw_floor(n: Node2D) -> void:
	_tile(n, "lantai", Rect2(-_w * 0.5, -_d, _w, _d))
	for x in [-_w * 0.5, _w * 0.5 - 8.0]:
		n.draw_rect(Rect2(x, -_d - 48.0, 8, _d + 48.0), Color("#6b442c"))
		n.draw_rect(Rect2(x, -_d - 48.0, 8, _d + 48.0), INK, false, 1.0)
	var side := (_w - DOOR) * 0.5
	for x in [-_w * 0.5, DOOR * 0.5]:
		_tile(n, SPECS[art][2], Rect2(x, -9, side, 9))
		n.draw_rect(Rect2(x, -9, side, 9), INK, false, 1.0)

func _draw_back(n: Node2D) -> void:
	_tile(n, SPECS[art][3], Rect2(-_w * 0.5, -32, _w, 48), Color(0.86, 0.84, 0.82))
	n.draw_rect(Rect2(-_w * 0.5, -32, _w, 48), INK, false, 2.0)
	n.draw_rect(Rect2(-_w * 0.5, 11, _w, 5), Color("#6b442c"))
	for x in [-_w * 0.25, _w * 0.25]:
		n.draw_texture(_tex["jendela"], Vector2(x - 12.0, -24))

func _draw_front(n: Node2D) -> void:
	var spec: Array = SPECS[art]
	n.draw_set_transform(Vector2(0, SORT))
	var half := _w * 0.5
	var side := (_w - DOOR) * 0.5
	var ridge := _w * 0.3
	for x in [-half, DOOR * 0.5]:
		_tile(n, spec[2], Rect2(x, -32, side, 32))
		_tile(n, spec[3], Rect2(x, -WALL, side, 32))
		n.draw_rect(Rect2(x, -WALL, side, WALL), INK, false, 2.0)
		n.draw_line(Vector2(x, -32), Vector2(x + side, -32), INK, 3.0)
	_tile(n, spec[3], Rect2(-DOOR * 0.5, -WALL, DOOR, WALL - 46.0))
	if spec[3] == "plester":
		for x in [-half + 3.0, -DOOR * 0.5 - 3.0, DOOR * 0.5 + 3.0, half - 3.0]:
			n.draw_line(Vector2(x, -WALL), Vector2(x, -32), INK, 4.0)
	for x in [-half + 34.0, half - 34.0]:
		n.draw_texture(_tex["jendela"], Vector2(x - 12.0, -58))
	var left := Vector2(-half, -WALL)
	var top := Vector2(0, -WALL - ridge)
	var right := Vector2(half, -WALL)
	_poly(n, spec[3], PackedVector2Array([left, top, right]))
	n.draw_texture(_tex["jendela"], Vector2(-12, -WALL - ridge * 0.55))
	var depth := Vector2(0, -_d)
	var eave := Vector2(-half - 8.0, -WALL + 6.0)
	var eave_r := Vector2(half + 8.0, -WALL + 6.0)
	_poly(n, spec[4], PackedVector2Array([eave, top, top + depth, eave + depth]))
	_poly(n, spec[4], PackedVector2Array([top, eave_r, eave_r + depth, top + depth]), Color(0.76, 0.74, 0.78))
	n.draw_polyline(PackedVector2Array([eave, eave + depth, top + depth, eave_r + depth, eave_r]), INK, 2.0)
	n.draw_line(top, top + depth, INK, 3.0)
	for end in [eave, eave_r]:
		n.draw_line(end, top, INK, 8.0)
		n.draw_line(end, top, Color("#8a5a34"), 4.0)
	var chimney := Rect2(half * 0.45, -WALL - _d, 18, 30)
	_tile(n, "batu", chimney)
	n.draw_rect(chimney, INK, false, 2.0)

func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null or not camera.get_parent() is Node2D:
		return
	var feet: Vector2 = (camera.get_parent() as Node2D).global_position + Vector2(0, 14)
	_set_door(Rect2(at + Vector2(-DOOR, -34), Vector2(DOOR * 2.0, 62)).has_point(feet))
	_set_inside(Rect2(at + Vector2(-_w * 0.5, -_d), Vector2(_w, _d + 2.0)).has_point(feet))

## Daun pintu terdorong ke dalam, berengsel di kiri.
func _set_door(open: bool) -> void:
	if open == is_open:
		return
	is_open = open
	var t := _door.create_tween().set_parallel()
	t.tween_property(_door, "scale:x", 0.2 if open else 1.0, 0.25)
	t.tween_property(_door, "skew", -0.45 if open else 0.0, 0.25)
	t.tween_property(_door, "modulate", Color(0.65, 0.6, 0.6) if open else Color.WHITE, 0.25)

func _set_inside(value: bool) -> void:
	if value == is_inside:
		return
	is_inside = value
	_front.create_tween().tween_property(_front, "modulate:a", 0.0 if value else 1.0, 0.25)

func _exit_tree() -> void:
	for n in _parts:
		if is_instance_valid(n):
			n.queue_free()
