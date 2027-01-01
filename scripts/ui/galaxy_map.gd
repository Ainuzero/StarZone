extends CanvasLayer
## Peta semesta 4 tingkat dengan kartu pop up dan konfirmasi terbang.
signal travel(dest: Dictionary)

const Universe := preload("res://scripts/space/universe.gd")
const Body := preload("res://scripts/space/body.gd")
const KIND := ["Supergugus", "Gugus galaksi", "Bintang", "Planet"]

var player: StarZonePlayer
var path: Array = []
var items: Array = []
var selected := {}
var _root := Control.new()
var _field := Control.new()
var _marks := Control.new()
var _crumb := Label.new()
var _back: Button
var _card := PanelContainer.new()
var _card_text := Label.new()
var _go: Button
var _spots := {}
var _confirm := false
var _time := 0.0

func _ready() -> void:
	layer = 6
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_to_group("modal")
	add_child(_root)
	var bg := ColorRect.new()
	bg.color = Color("#0b1026")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(bg)
	var stars := TextureRect.new()
	stars.texture = preload("res://assets/env/stars.png")
	stars.stretch_mode = TextureRect.STRETCH_TILE
	stars.set_anchors_preset(Control.PRESET_FULL_RECT)
	stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(stars)
	_field.set_anchors_preset(Control.PRESET_FULL_RECT)
	_field.offset_top = 44.0
	_root.add_child(_field)
	_marks.set_anchors_preset(Control.PRESET_FULL_RECT)
	_marks.offset_top = 44.0
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.draw.connect(_draw_marks)
	_root.add_child(_marks)
	var bar := HBoxContainer.new()
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_left = 8.0
	bar.offset_right = -8.0
	bar.offset_top = 6.0
	_root.add_child(bar)
	_back = _button("< Kembali", func(): open(path.slice(0, path.size() - 1)))
	bar.add_child(_back)
	_crumb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_crumb.clip_text = true
	_crumb.add_theme_font_size_override("font_size", 11)
	bar.add_child(_crumb)
	bar.add_child(_button("Tutup", close))
	_root.add_child(_card)
	var box := VBoxContainer.new()
	_card.add_child(box)
	_card_text.custom_minimum_size = Vector2(190, 0)
	_card_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_text.add_theme_font_size_override("font_size", 12)
	box.add_child(_card_text)
	_go = _button("", _act)
	box.add_child(_go)
	box.add_child(_button("Batal", func(): _pick({})))
	if player:
		player.set_physics_process(false)
		player.set_mobile_vector(Vector2.ZERO)
	open(Universe.current())

func _button(text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(76, 32)
	b.add_theme_font_size_override("font_size", 12)
	b.pressed.connect(action)
	return b

func open(to: Array) -> void:
	path = to
	items = Universe.children(path)
	_pick({})
	_spots.clear()
	for c in _field.get_children():
		_field.remove_child(c)
		c.queue_free()
	var names := ["Semesta"]
	for i in path.size():
		names.append(Universe.title(path.slice(0, i + 1)))
	_crumb.text = " > ".join(names) + "  (%d)" % items.size()
	_back.disabled = path.is_empty()
	var level := path.size()
	var area := get_viewport().get_visible_rect().size - Vector2(0, 44)
	var cols: int = items.size() if level == 3 else int(ceil(sqrt(items.size() * area.x / area.y)))
	var rows := int(ceil(float(items.size()) / cols))
	var cell := Vector2((area.x - (90.0 if level == 3 else 16.0)) / cols, area.y / rows)
	var r := RandomNumberGenerator.new()
	r.seed = hash(str(path))
	if level == 3:  # bintang induk di kiri
		var sun := Body.make(2, int(Universe.children(path.slice(0, 2))[int(path[2])].seed), 150.0)
		sun.position = Vector2(-60, area.y * 0.5 - 75)
		_field.add_child(sun)
	var here := Universe.current()
	for i in items.size():
		var item: Dictionary = items[i]
		var size := minf(cell.x, cell.y - 12.0) * ([0.95, 0.9, 0.8, 0.85][level] as float)
		var center := Vector2((i % cols + 0.5) * cell.x, (i / cols + 0.5) * cell.y - 5.0)
		if level == 3:
			center = Vector2(90.0 + (i + 0.5) * cell.x, area.y * 0.5 + sin(i * 1.9) * 70.0)
			size = minf(cell.x, 90.0) * r.randf_range(0.7, 1.0)
		else:
			center += Vector2(r.randf_range(-0.12, 0.12) * cell.x, r.randf_range(-0.08, 0.08) * cell.y)
		var body := Body.make(level, int(item.seed), size, item.biome)
		body.position = center - Vector2(size, size) * 0.5
		_field.add_child(body)
		var label := Label.new()
		label.text = item.name.replace("Super Gugus ", "").replace("Gugus ", "")
		if level < 3 and here.slice(0, level + 1) == item.path:
			label.text = "> " + label.text + " <"
			label.add_theme_color_override("font_color", Color("#ffd166"))
		label.add_theme_font_size_override("font_size", 9)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.size = Vector2(maxf(cell.x, 56.0), 12)
		label.position = center + Vector2(-label.size.x * 0.5, size * 0.42)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_field.add_child(label)
		var hit := Button.new()
		hit.flat = true
		hit.focus_mode = Control.FOCUS_NONE
		hit.size = Vector2.ONE * maxf(size, 36.0)
		hit.position = center - hit.size * 0.5
		hit.pressed.connect(_pick.bind(item))
		_field.add_child(hit)
		_spots[int(item.path[-1])] = [center, size]

func _pick(item: Dictionary) -> void:
	selected = item
	_confirm = false
	_card.visible = not item.is_empty()
	_marks.queue_redraw()
	if item.is_empty():
		return
	var level := path.size()
	var info := "%s\n%s" % [item.name, KIND[level]]
	if level < 3:
		info += "\nBerisi %d %s" % [Universe.children(item.path).size(), KIND[level + 1].to_lower()]
	else:
		info += " - bioma " + item.biome
	_card_text.text = info
	_go.text = "Buka peta" if level < 3 else "Terbang ke sini"
	var view := get_viewport().get_visible_rect().size
	var at: Vector2 = _spots[int(item.path[-1])][0]
	_card.reset_size()
	_card.position = Vector2(8.0 if at.x > view.x * 0.5 else view.x - 214.0, view.y - 150.0)

func _act() -> void:
	if selected.is_empty():
		return
	if path.size() < 3:
		open(selected.path)
	elif not _confirm:
		_confirm = true
		_card_text.text = "Berangkat ke %s?\nMesin akan dinyalakan dan auto-pilot mengambil alih." % selected.name
		_go.text = "Ya, berangkat"
	else:
		var dest := selected.duplicate()
		close()
		travel.emit(dest)

## Bidik bergaya "picker planet" pada benda terpilih.
func _draw_marks() -> void:
	if selected.is_empty():
		return
	var spot: Array = _spots[int(selected.path[-1])]
	var c: Vector2 = spot[0]
	var radius: float = maxf(spot[1] * 0.55, 20.0)
	var col := Color("#fff4dc")
	for k in 4:
		var a := k * PI * 0.5 + _time * 0.8
		_marks.draw_arc(c, radius, a + 0.2, a + PI * 0.5 - 0.2, 12, col, 2.0)
		var d := Vector2.from_angle(k * PI * 0.5)
		_marks.draw_line(c + d * (radius - 4.0), c + d * (radius + 6.0), col, 2.0)

func _process(delta: float) -> void:
	_time += delta
	_marks.queue_redraw()

func close() -> void:
	_root.remove_from_group("modal")
	if player:
		player.set_physics_process(true)
	queue_free()
