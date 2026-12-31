extends CanvasLayer
## Menu Edit Pesawat: pilih & seret potongan, pasang baru, hapus, bongkar semua, denah awal.
const SNAP := 8.0
var ship: Node2D
var player: StarZonePlayer
var hidden_ui: Array = []
var active := false
var selected := -1
var _open := Button.new()
var _bar := VBoxContainer.new()
var _dock := PanelContainer.new()
var _tabs := HBoxContainer.new()
var _items := HBoxContainer.new()
var _items_scroll: ScrollContainer
var _cat := "Kamar"
var _rotate: Button
const CATS := ["Kamar", "Mandi", "Dapur", "Santai", "Gudang", "Mesin", "Kokpit", "Akses", "Tembok", "Pintu", "Lantai", "Lain"]
var _info := Label.new()
var _mark := Node2D.new()
var _drag := false
var _pan := false
var _grab := Vector2.ZERO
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
	_mark.z_index = 90
	_mark.draw.connect(func():
		if active and selected >= 0:
			_mark.draw_rect(ship.piece_rect(selected), Color("#F59E0B"), false, 3.0))
	ship.add_child.call_deferred(_mark)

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

func rotate_selected() -> void:
	if selected < 0 or _views(selected).size() < 2:
		return
	var views := _views(selected)
	var next: String = views[(views.find(ship.layout[selected][0]) + 1) % views.size()]
	var r: Rect2 = ship.piece_rect(selected)
	var p: Dictionary = ship.parts[next]
	ship.layout[selected] = [next, roundf(r.get_center().x - p.w * 0.5), roundf(r.end.y - p.h)]
	ship.rebuild()
	_mark.queue_redraw()

func _button(text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 30)
	b.add_theme_font_size_override("font_size", 12)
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
	player.camera.set_zoom_target(player.camera.fit_zoom() * 1.4)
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
	player.camera.set_zoom_target(player.camera.NORMAL)
	_select(-1)

func _select(i: int) -> void:
	selected = i
	_wipe.text = "Bongkar semua"
	var actions: Array = ship.layout.map(func(p): return ship.parts[p[0]].action)
	var missing := []
	for need in [["Deploy Pad", "pintu deploy"], ["Cockpit Console", "peta kokpit"], ["Ryu Bed", "ranjang Ryu"]]:
		if not actions.has(need[0]):
			missing.append(need[1])
	_info.text = "Dipilih: " + ship.parts[ship.layout[i][0]].label if i >= 0 else "Ketuk benda lalu seret. Seret area kosong untuk geser layar."
	if not missing.is_empty():
		_info.text += "\nBelum terpasang: " + ", ".join(missing)
	_rotate.disabled = i < 0 or _views(i).size() < 2
	_mark.queue_redraw()

func add_piece(name: String) -> void:
	var p: Dictionary = ship.parts[name]
	var at: Vector2 = (player.camera.global_position - Vector2(p.w, p.h) * 0.5).snapped(Vector2.ONE * SNAP)
	ship.layout.append([name, at.x, at.y])
	ship.rebuild()
	_dock.visible = false
	_select(ship.layout.size() - 1)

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

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_fingers[event.index] = true
		else:
			_fingers.erase(event.index)
		if _fingers.size() > 1:  # sedang cubit zoom
			_drag = false
			_pan = false

func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var at := ship.get_global_mouse_position()
			var i := pick(at)
			_select(i)
			_drag = i >= 0
			_pan = i < 0
			if _drag:
				_grab = at - ship.piece_rect(i).position
		else:
			_drag = false
			_pan = false
	elif event is InputEventMouseMotion and _fingers.size() < 2:
		if _drag and selected >= 0:
			var to := (ship.get_global_mouse_position() - _grab).snapped(Vector2.ONE * SNAP)
			to = to.clamp(Vector2(200, 160), Vector2(2340, 950) - ship.piece_rect(selected).size)
			if to != ship.piece_rect(selected).position:
				ship.layout[selected] = [ship.layout[selected][0], to.x, to.y]
				ship.rebuild()
				_mark.queue_redraw()
		elif _pan:
			player.position -= event.relative / player.camera.zoom.x
