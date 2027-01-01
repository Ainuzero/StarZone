extends Node
## Rumah abad pertengahan: satu tempat untuk luar dan dalam. Data: data/houses.json.
## `at` = tengah garis depan rumah. Masuk, keluar, dan tangga memakai tombol AKSI.
enum State { EXTERIOR, ENTERING, INTERIOR, EXITING }
const ART := "res://assets/medieval_housing/"
const MAP := {"rumah_kayu": "cottage", "rumah_jerami": "cottage_wood", "rumah_jerami_2": "cottage",
	"rumah_merah": "town_red", "rumah_merah_2": "merchant", "rumah_batu": "town"}
const SORT := 14.0

static var _data := {}
var key := "cottage"
var at := Vector2.ZERO
var world: Node2D
var neighbours: Array = []  ## rumah lain di pemukiman ini
var dialog: Node = null     ## kotak dialog utama (diberikan oleh pemukiman)
var state := State.EXTERIOR
var floor_index := 0
var info := {}
var size := Vector2(240, 144)  ## denah di tanah
var exterior: Sprite2D
var spots := {}  ## "masuk", "keluar", "naik", "turun"
var _door: Sprite2D
var _floor_nodes: Array[Node] = []
var _solids: Array[Rect2] = []
var _hint := Label.new()
var _darkening := 0.0

static func data() -> Dictionary:
	if _data.is_empty():
		_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/houses.json"))
	return _data

func _ready() -> void:
	info = data().houses[key]
	size = Vector2(data().room[0], data().room[1])
	exterior = _sprite(ART + "house/%s.png" % key, at)
	_door = _sprite(ART + "parts/door_open.png", at + Vector2(0, 0.1))
	_door.visible = false
	for def in [["masuk", "Masuk", Vector2(0, 14)], ["keluar", "Keluar", Vector2(0, -14)], ["naik", "Naik", Vector2.ZERO], ["turun", "Turun", Vector2.ZERO]]:
		spots[def[0]] = _spot(def[0], def[1], at + def[2])
	_hint.add_theme_font_size_override("font_size", 10)
	_hint.add_theme_color_override("font_color", Color.WHITE)
	_hint.add_theme_constant_override("outline_size", 4)
	_hint.add_theme_color_override("font_outline_color", Color("#2b2342"))
	_hint.z_index = 60
	_hint.visible = false
	world.add_child(_hint)
	_make_dark()
	_refresh_spots()

## Sprite berdiri di `feet`, diurutkan setara pemain.
func _sprite(path: String, feet: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(path)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.position = feet + Vector2(0, -SORT)
	s.offset = Vector2(0, -s.texture.get_height() * 0.5 + SORT)
	world.add_child(s)
	return s

func _spot(id: String, text: String, feet: Vector2) -> ShipInteractable:
	var a := ShipInteractable.new()
	a.display_name = text
	a.position = feet + Vector2(0, -SORT)
	var shape := CollisionShape2D.new()
	shape.shape = CircleShape2D.new()
	shape.shape.radius = 20.0
	a.add_child(shape)
	a.z_index = -4
	world.add_child(a)
	a.used.connect(use.bind(id))
	return a

func _refresh_spots() -> void:
	var floor_data: Dictionary = info.floors[floor_index]
	var on := {"masuk": state == State.EXTERIOR, "keluar": state == State.INTERIOR and floor_index == 0,
		"naik": state == State.INTERIOR and floor_data.up != null, "turun": state == State.INTERIOR and floor_data.down != null}
	for id in spots:
		var a: ShipInteractable = spots[id]
		if id in ["naik", "turun"]:
			var where: Variant = floor_data.up if id == "naik" else floor_data.down
			if where != null:
				a.position = at + Vector2(where[0], where[1] - SORT)
		a.visible = on[id]
		a.monitorable = on[id]
		a.get_child(0).set_deferred("disabled", not on[id])

func _player() -> Node2D:
	var camera := get_viewport().get_camera_2d()
	return camera.get_parent() as Node2D if camera else null

func use(id: String) -> void:
	match id:
		"masuk":
			ask_enter()
		"keluar":
			ask_leave()
		"naik":
			change_floor(1)
		"turun":
			change_floor(-1)

## Konfirmasi sebelum masuk (ala Pokemon): tanya dulu, baru pindah ke dalam.
func ask_enter() -> void:
	if state != State.EXTERIOR:
		return
	var dlg := _dialog()
	if dlg == null:
		enter()
		return
	dlg.open("Pintu Rumah", "Masuk ke dalam rumah?", [["Masuk", enter], ["Batal", Callable()]])

## Konfirmasi sebelum keluar.
func ask_leave() -> void:
	if state != State.INTERIOR or floor_index != 0:
		return
	var dlg := _dialog()
	if dlg == null:
		leave()
		return
	dlg.open("Pintu Rumah", "Keluar rumah?", [["Keluar", leave], ["Batal", Callable()]])

## Kotak dialog: pakai yang diberikan pemukiman; bila tidak ada, cari di scene.
func _dialog() -> Node:
	if dialog != null and is_instance_valid(dialog):
		return dialog
	var n: Node = get_tree().root.find_child("Dialog", true, false)
	if n != null:
		return n
	var cur := get_tree().current_scene
	if cur == null:
		return null
	for c in cur.get_children():
		if c.has_method("open") and c.has_method("is_open"):
			return c
	return null

func enter(player: Node2D = null) -> void:
	player = player if player else _player()
	if state != State.EXTERIOR or player == null:
		return
	state = State.ENTERING
	_refresh_spots()
	_door.visible = true
	await get_tree().create_timer(0.2).timeout
	floor_index = 0
	_build_floor()
	player.position = at + Vector2(0, -14 - SORT)
	_reveal(true)
	state = State.INTERIOR
	_refresh_spots()

func leave(player: Node2D = null) -> void:
	player = player if player else _player()
	if state != State.INTERIOR or floor_index != 0 or player == null:
		return
	state = State.EXITING
	_refresh_spots()
	_clear_floor()
	_reveal(false)
	player.position = at + Vector2(0, 14 - SORT)
	await get_tree().create_timer(0.2).timeout
	_door.visible = false
	state = State.EXTERIOR
	_refresh_spots()

func change_floor(step: int, player: Node2D = null) -> void:
	player = player if player else _player()
	var next := floor_index + step
	if state != State.INTERIOR or next < 0 or next >= info.floors.size() or player == null:
		return
	floor_index = next
	_build_floor()
	# Mendarat di depan tangga pasangannya.
	var stair: Array = info.floors[next].down if step > 0 else info.floors[next].up
	player.position = at + Vector2(stair[0], stair[1] + 22 - SORT)
	_refresh_spots()

## Layar gelap keliling ala Pokemon: satu overlay dibagi semua rumah.
static var _press_rect: ColorRect

func _make_dark() -> void:
	if _press_rect == null:
		var layer := CanvasLayer.new()
		layer.layer = 3
		layer.name = "HouseDarkVignette"
		_press_rect = ColorRect.new()
		_press_rect.name = "Dark"
		_press_rect.color = Color(0, 0, 0, 0)
		_press_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		_press_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(_press_rect)
		get_tree().root.add_child(layer)

func _set_dark(inside: bool) -> void:
	if _press_rect == null:
		return
	var tw := create_tween()
	tw.tween_property(_press_rect, "color:a", 0.72 if inside else 0.0, 0.25)

## Saat di dalam: dinding depan dan atap disembunyikan, rumah yang menutupi dipudarkan.
func _reveal(inside: bool) -> void:
	_set_dark(inside)
	exterior.create_tween().tween_property(exterior, "modulate:a", 0.0 if inside else 1.0, 0.2)
	_door.visible = _door.visible and not inside
	var room := Rect2(at - Vector2(size.x * 0.5, size.y + data().room[2]), size + Vector2(0, data().room[2]))
	for other in neighbours:
		if other != self and other.get("exterior") != null:
			var s: Sprite2D = other.exterior
			var shown := Rect2(other.at - Vector2(s.texture.get_width() * 0.5, s.texture.get_height()), s.texture.get_size())
			if other.at.y > at.y and shown.intersects(room):
				s.modulate.a = 0.25 if inside else 1.0

func _clear_floor() -> void:
	for n in _floor_nodes:
		n.queue_free()
	_floor_nodes.clear()
	_solids.clear()

func _build_floor() -> void:
	_clear_floor()
	var floor_data: Dictionary = info.floors[floor_index]
	var room: Array = data().room
	var bg := Sprite2D.new()
	bg.texture = load(ART + "house/%s.png" % floor_data.bg)
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.centered = false
	bg.position = at + Vector2(-room[0] * 0.5 - 12.0, -room[1] - room[2])
	bg.z_index = -6
	world.add_child(bg)
	_floor_nodes.append(bg)
	for def in [["stairs_up", floor_data.up], ["stairs_down", floor_data.down]]:
		if def[1] != null:
			var st := _sprite(ART + "parts/%s.png" % def[0], at + Vector2(def[1][0], def[1][1] + 20))
			st.z_index = -5
			_floor_nodes.append(st)
	for item in floor_data.items:
		var s := _sprite(ART + "parts/%s.png" % item[0], at + Vector2(item[1], item[2]))
		_floor_nodes.append(s)
		var w := s.texture.get_width() * 0.8
		var deep := minf(s.texture.get_height() * 0.45, 30.0)
		_solids.append(Rect2(at + Vector2(item[1] - w * 0.5, item[2] - deep), Vector2(w, deep)))
	for p in floor_data.partitions:
		_solids.append(Rect2(at + Vector2(p[0], p[1]), Vector2(p[2], p[3])))
		for y in range(int(p[1]), int(p[1] + p[3]), 22):
			var post := _sprite(ART + "parts/post_wood.png", at + Vector2(p[0] + p[2] * 0.5, minf(y + 40.0, p[1] + p[3])))
			_floor_nodes.append(post)

## Apakah titik kaki `p` terhalang rumah ini.
func blocked(p: Vector2) -> bool:
	var local := p - at
	var footprint := Rect2(-size.x * 0.5, -size.y, size.x, size.y)
	if state != State.INTERIOR:
		return footprint.has_point(local)
	if not footprint.grow_individual(-8, -6, -8, -4).has_point(local):
		return footprint.grow(14).has_point(local)  # cincin dinding
	return _solids.any(func(r): return r.has_point(p))

func _process(_delta: float) -> void:
	_hint.visible = false
	for a: ShipInteractable in spots.values():
		if a.visible and a.highlighted:
			_hint.text = "AKSI · " + a.display_name
			_hint.position = a.position + Vector2(-28, 20)
			_hint.visible = true

func _exit_tree() -> void:
	_clear_floor()
	for n in [exterior, _door, _hint] + spots.values():
		if is_instance_valid(n):
			n.queue_free()
