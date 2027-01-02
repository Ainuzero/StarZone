extends CanvasLayer
## Edit Pesawat: ketuk untuk memilih, geser dengan tombol arah, magnet merapikan posisi.
const Pad := preload("res://scripts/ui/dpad.gd")
const GRID := 16.0
const PULL := 15.0  # jarak tarik magnet
const CATS := ["Kamar", "Mandi", "Dapur", "Santai", "Gudang", "Mesin", "Kokpit", "Akses", "Tembok", "Pintu", "Lantai", "Lain"]
var ship: Node2D
var player: StarZonePlayer
var hidden_ui: Array = []
var active := false
var selected := -1
var magnet_on := true
var pad := Pad.new()
var _free := Vector2.ZERO  # posisi mentah sebelum ditarik magnet
var _guides: Array = []
var _hit := [false, false]  # sumbu yang menempel ke benda lain
var _open := Button.new()
var _bar := VBoxContainer.new()
var _dock := PanelContainer.new()
var _tabs := HBoxContainer.new()
var _items := HBoxContainer.new()
var _items_scroll: ScrollContainer
var _cat := "Kamar"
var _rotate: Button
var _magnet: Button
var _info := Label.new()
var _mark := Node2D.new()
var _overlay := Control.new()  # kotak pilihan di atas tampilan HD-2D
var _pan := false
var _moved := 0.0
var _home := Vector2.ZERO
var _fingers := {}
var _wipe: Button

func _ready() -> void:
	layer = 3
	_open = _button("EDIT PESAWAT", enter)
	_open.position = Vector2(10, 100)
	preload("res://scripts/ui/cozy.gd").icon(_open, "edit", 16)
	add_child(_open)
	_bar.position = Vector2(8, 6)
	_bar.visible = false
	add_child(_bar)
	var row := HBoxContainer.new()
	_bar.add_child(row)
	row.add_child(_button("Pasang", func(): _dock.visible = not _dock.visible))
	_rotate = _button("Putar", rotate_selected)
	row.add_child(_rotate)
	_magnet = _button("Magnet: ON", func():
		magnet_on = not magnet_on
		_magnet.text = "Magnet: " + ("ON" if magnet_on else "OFF"))
	row.add_child(_magnet)
	row.add_child(_button("Hapus", remove_selected))
	_wipe = _button("Bongkar semua", _ask_wipe)
	row.add_child(_wipe)
	row.add_child(_button("Denah awal", restore))
	row.add_child(_button("Selesai", leave))
	_info.add_theme_font_size_override("font_size", 11)
	_info.add_theme_constant_override("outline_size", 4)
	_info.add_theme_color_override("font_outline_color", Color("#071321"))
	_bar.add_child(_info)
	_build_dock()
	pad.visible = false
	add_child(pad)
	pad.nudge.connect(nudge)
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.draw.connect(_draw_overlay)
	add_child(_overlay)
	move_child(_overlay, 0)
	_mark.z_index = 90
	_mark.draw.connect(_draw_mark)
	ship.add_child.call_deferred(_mark)

func _draw_overlay() -> void:
	var v := _view3d()
	if v == null or not active or selected < 0:
		return
	var r: Rect2 = ship.piece_rect(selected)
	var quad := PackedVector2Array()
	for corner in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), r.position]:
		quad.append(v.plan_to_screen(corner, 0.05))
	_overlay.draw_polyline(quad, Color("#F59E0B"), 2.0, true)
	for g in _guides:
		_overlay.draw_line(v.plan_to_screen(g[0], 0.05), v.plan_to_screen(g[1], 0.05), Color("#5EEAD4"), 1.5, true)

func _draw_mark() -> void:
	if _view3d() != null or not active or selected < 0:
		return
	_mark.draw_rect(ship.piece_rect(selected), Color("#F59E0B"), false, 3.0)
	for g in _guides:
		_mark.draw_line(g[0], g[1], Color("#5EEAD4"), 2.0)

func _build_dock() -> void:
	_dock.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_dock.offset_left = 8.0
	_dock.offset_right = -8.0
	_dock.offset_top = -128.0
	_dock.offset_bottom = -4.0
	_dock.visible = false
	_dock.add_to_group("no_pinch")
	add_child(_dock)
	var box := VBoxContainer.new()
	_dock.add_child(box)
	box.add_child(_scroller(_tabs, 32))
	_items_scroll = _scroller(_items, 74)
	box.add_child(_items_scroll)
	for cat in CATS:
		if ship.parts.keys().any(func(n): return _cat_of(n) == cat and not ship.parts[n].has("base")):
			var tab := _button(cat, _show_cat.bind(cat))
			tab.name = cat
			tab.mouse_filter = Control.MOUSE_FILTER_PASS
			_tabs.add_child(tab)
	_show_cat(_cat)

func _scroller(row: HBoxContainer, height: float) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.custom_minimum_size = Vector2(0, height)
	s.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	s.add_child(row)
	return s

func _cat_of(n: String) -> String:
	var kind: String = ship.parts[n].kind
	if kind == "furn":
		return ship.parts[n].get("cat", "Lain")
	return {"floor": "Lantai", "wall": "Tembok", "door": "Pintu"}[kind]

func _show_cat(cat: String) -> void:
	_cat = cat
	for tab in _tabs.get_children():
		tab.modulate = Color("#ff9d7a") if tab.name == cat else Color.WHITE
	for old in _items.get_children():
		_items.remove_child(old)
		old.queue_free()
	for n in ship.parts:
		if ship.parts[n].has("base") or _cat_of(n) != cat:
			continue
		var b := _button(ship.parts[n].label, add_piece.bind(n))
		if ship.parts[n].kind != "door":
			b.icon = load("res://assets/ship/parts/%s.png" % n)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.clip_text = true
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.tooltip_text = ship.parts[n].label
		b.custom_minimum_size = Vector2(86, 72)
		b.add_theme_font_size_override("font_size", 9)
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		_items.add_child(b)
	_items_scroll.scroll_horizontal = 0

func _views(i: int) -> Array:
	var n: String = ship.layout[i][0]
	return ship.parts[ship.parts[n].get("base", n)].get("views", [])

## Ganti arah 4 sisi bila ada asetnya; bila tidak, balik: normal, mendatar, tegak, keduanya.
func rotate_selected() -> void:
	if selected < 0:
		return
	var views := _views(selected)
	if views.size() >= 2:
		var next: String = views[(views.find(ship.layout[selected][0]) + 1) % views.size()]
		var r: Rect2 = ship.piece_rect(selected)
		var p: Dictionary = ship.parts[next]
		ship.layout[selected] = [next, roundf(r.get_center().x - p.w * 0.5), roundf(r.end.y - p.h)]
	else:
		var entry: Array = ship.layout[selected]
		if entry.size() < 4:
			entry.append(0)
		entry[3] = (int(entry[3]) + 1) % 4
	ship.rebuild()
	_free = ship.piece_rect(selected).position
	_mark.queue_redraw()

## Tarik ke tepi/tengah benda lain; bila tidak ada, ke grid. Pintu menempel ke tengah dinding.
func magnet(i: int, at: Vector2) -> Vector2:
	_guides.clear()
	_hit = [false, false]
	if not magnet_on:
		return at.snapped(Vector2.ONE * 2.0)
	var size: Vector2 = ship.piece_rect(i).size
	var out := at.snapped(Vector2.ONE * GRID)
	var best := Vector2(PULL, PULL)
	var door: bool = ship.parts[ship.layout[i][0]].kind == "door"
	for j in ship.layout.size():
		if j == i:
			continue
		var o: Rect2 = ship.piece_rect(j)
		if not o.grow(40).intersects(Rect2(at, size)):
			continue
		for axis in 2:
			var lines := [
				[o.position[axis], 0.0], [o.end[axis], 0.0], [o.position[axis], size[axis]],
				[o.end[axis], size[axis]], [o.get_center()[axis], size[axis] * 0.5]]
			if door and ship.parts[ship.layout[j][0]].kind == "wall":
				var thin := 0 if o.size.x < o.size.y else 1
				if axis == thin:
					lines = [[o.get_center()[axis], size[axis] * 0.5]]
					best[axis] = maxf(best[axis], 32.0)
			for line in lines:
				var d := absf(line[0] - line[1] - at[axis])
				if d < best[axis]:
					best[axis] = d
					_hit[axis] = true
					out[axis] = line[0] - line[1]
	var rect := Rect2(out, size)
	for axis in 2:
		if _hit[axis]:
			var a := rect.position - Vector2(24, 24)
			var b := rect.end + Vector2(24, 24)
			a[axis] = rect.position[axis]
			b[axis] = rect.position[axis]
			_guides.append([a, b])
	return out

func move_to(at: Vector2) -> void:
	var size: Vector2 = ship.piece_rect(selected).size
	_free = at.clamp(Vector2(200, 160), Vector2(2340, 950) - size)
	var to := magnet(selected, _free)
	if to != ship.piece_rect(selected).position:
		ship.layout[selected][1] = to.x
		ship.layout[selected][2] = to.y
		ship.rebuild()
	_mark.queue_redraw()

## Geser 2 px. Magnet hanya menarik bila garis bantu sudah dekat dan searah.
func nudge(dir: Vector2) -> void:
	if not active or selected < 0:
		return
	var now: Vector2 = ship.piece_rect(selected).position
	var to := now + dir * 2.0
	_guides.clear()
	if magnet_on:
		var pulled := magnet(selected, to)
		var axis := 0 if dir.x != 0.0 else 1
		if _hit[axis] and absf(pulled[axis] - to[axis]) <= 6.0 and signf(pulled[axis] - now[axis]) == dir[axis]:
			to[axis] = pulled[axis]
		else:
			_guides.clear()
	var size: Vector2 = ship.piece_rect(selected).size
	to = to.clamp(Vector2(200, 160), Vector2(2340, 950) - size)
	_free = to
	ship.layout[selected][1] = to.x
	ship.layout[selected][2] = to.y
	ship.rebuild()
	_mark.queue_redraw()

func _process(delta: float) -> void:
	_overlay.queue_redraw()
	if not active:
		return
	var view := get_viewport().get_visible_rect().size
	pad.visible = selected >= 0
	pad.position = Vector2(8, view.y - (282.0 if _dock.visible else 156.0))
	if selected < 0:
		return
	if pad.value != Vector2.ZERO:
		move_to(_free + pad.value * delta)
		# Kamera mengikuti benda supaya selalu di tengah layar.
		player.position = player.position.lerp(ship.piece_rect(selected).get_center(), minf(delta * 4.0, 1.0))

func _button(text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 30)
	b.add_theme_font_size_override("font_size", 11)
	b.add_to_group("no_pinch")
	b.pressed.connect(action)
	return b

func enter() -> void:
	active = true
	_home = player.position
	player.mobile_vector = Vector2.ZERO
	player.set_physics_process(false)
	player.visible = false
	for ui in hidden_ui:
		ui.visible = false
	_open.visible = false
	_bar.visible = true
	# HD-2D: mulai cukup dekat untuk mengetuk benda; cubit atau tombol - untuk menjauh.
	player.camera.set_zoom_target(player.camera.NORMAL * 0.75 if _view3d() != null else player.camera.fit_zoom() * 1.4)
	_select(-1)

func leave() -> void:
	active = false
	ship.save_layout()
	player.position = ship.free_spot(_home)
	player.visible = true
	player.set_physics_process(true)
	for ui in hidden_ui:
		ui.visible = true
	_open.visible = true
	_bar.visible = false
	_dock.visible = false
	pad.visible = false
	pad.release()
	player.camera.set_zoom_target(player.camera.NORMAL)
	_select(-1)

func _select(i: int) -> void:
	selected = i
	_guides.clear()
	_wipe.text = "Bongkar semua"
	var actions: Array = ship.layout.map(func(p): return ship.parts[p[0]].action)
	var missing := []
	for need in [["Deploy Pad", "pintu deploy"], ["Cockpit Console", "peta kokpit"], ["Ryu Bed", "ranjang Ryu"]]:
		if not actions.has(need[0]):
			missing.append(need[1])
	if i >= 0:
		_free = ship.piece_rect(i).position
		_info.text = "Dipilih: " + ship.parts[ship.layout[i][0]].label + " - tombol arah: ketuk = sedikit, tahan = terus."
	else:
		_info.text = "Ketuk benda untuk memilih. Seret area kosong untuk geser layar."
	if not missing.is_empty():
		_info.text += "\nBelum terpasang: " + ", ".join(missing)
	_rotate.disabled = i < 0
	_mark.queue_redraw()

func add_piece(name: String) -> void:
	var p: Dictionary = ship.parts[name]
	var at: Vector2 = _plan_at(get_viewport().get_visible_rect().size * 0.5) - Vector2(p.w, p.h) * 0.5
	ship.layout.append([name, at.x, at.y])
	ship.rebuild()
	_dock.visible = false
	_select(ship.layout.size() - 1)
	move_to(at)

func remove_selected() -> void:
	if selected < 0:
		return
	ship.layout.remove_at(selected)
	ship.rebuild()
	_select(-1)

func _ask_wipe() -> void:
	if _wipe.text != "Yakin bongkar?":
		_wipe.text = "Yakin bongkar?"
		return
	wipe()

func wipe() -> void:
	ship.layout = []
	ship.rebuild()
	_select(-1)

func restore() -> void:
	ship.layout = ship.default_layout.duplicate(true)
	ship.rebuild()
	_select(-1)

## Benda paling atas di titik itu. Lantai kalah prioritas dari dinding dan perabot.
func pick(at: Vector2) -> int:
	var best := -1
	var score := -INF
	for i in ship.layout.size():
		var r: Rect2 = ship.piece_rect(i)
		if r.grow(6).has_point(at):
			var p: Dictionary = ship.parts[ship.layout[i][0]]
			var s: float = ship.LAYER[p.kind] * 1e7 - r.get_area()
			if s > score:
				best = i
				score = s
	return best

func _view3d() -> Node:
	return get_tree().get_first_node_in_group("hd_ship")

func _plan_at(screen: Vector2) -> Vector2:
	var v := _view3d()
	return v.screen_to_plan(screen) if v != null else ship.get_canvas_transform().affine_inverse() * screen

## Pilih benda dari ketukan layar HD-2D: bidang layar tiap benda mencakup tinggi berdirinya.
func pick_screen(screen: Vector2) -> int:
	var v := _view3d()
	if v == null:
		return pick(_plan_at(screen))
	var best := -1
	var score := -INF
	for i in ship.layout.size():
		var r: Rect2 = ship.piece_rect(i)
		var kind: String = ship.parts[ship.layout[i][0]].kind
		var tall := 0.0
		if kind == "furn":
			tall = clampf(r.size.y / 32.0, 0.5, 2.5)
		elif kind != "floor":
			tall = 1.5
		var box := Rect2(v.plan_to_screen(r.position), Vector2.ZERO)
		for corner in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
			box = box.expand(v.plan_to_screen(corner))
		for x in [r.position.x, r.end.x]:
			box = box.expand(v.plan_to_screen(Vector2(x, r.end.y), tall))
		if box.grow(3).has_point(screen):
			# Perabot > dinding > lantai; di antara yang setara, yang pusatnya paling dekat ketukan menang.
			var off := (screen - box.get_center()) / box.size
			var s: float = ship.LAYER[kind] * 1e7 - off.length() * 1000.0
			if s > score:
				best = i
				score = s
	return best

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_fingers[event.index] = true
		else:
			_fingers.erase(event.index)

## Ketuk = pilih; seret = geser layar (tidak pernah menyeret benda).
func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_pan = true
			_moved = 0.0
		else:
			if _pan and _moved < 8.0 and _fingers.size() < 2:
				_select(pick_screen(event.position))
			_pan = false
	elif event is InputEventMouseMotion and _pan and _fingers.size() < 2:
		_moved += event.relative.length()
		if _moved >= 8.0:
			player.position -= _plan_at(event.position) - _plan_at(event.position - event.relative)
