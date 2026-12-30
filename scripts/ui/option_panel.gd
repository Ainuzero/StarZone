extends CanvasLayer
## Panel layar penuh: pratinjau di kiri, baris pilihan di kanan. Dipakai lemari dan perakit pod.

signal saved(config: Dictionary)

var config: Dictionary
var player: Node
var preview := Control.new()
var _values := {}
var _root := PanelContainer.new()

## rows: [[kunci, label, [nilai, ...]], ...]
func build(title: String, rows: Array, start: Dictionary) -> void:
	layer = 6
	config = start.duplicate()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#101F30")
	style.set_content_margin_all(8)
	_root.add_theme_stylebox_override("panel", style)
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_to_group("modal")
	add_child(_root)
	var side := HBoxContainer.new()
	_root.add_child(side)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.add_child(left)
	var head := Label.new()
	head.text = title
	head.add_theme_color_override("font_color", Color("#F59E0B"))
	left.add_child(head)
	preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview.clip_contents = true
	left.add_child(preview)
	var buttons := HBoxContainer.new()
	left.add_child(buttons)
	for def in [["Simpan", _save], ["Batal", close]]:
		var b := _button(def[0], def[1])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		buttons.add_child(b)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(330, 0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	side.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for row in rows:
		var line := HBoxContainer.new()
		list.add_child(line)
		var name_label := _label(row[1], 108)
		line.add_child(name_label)
		line.add_child(_button("<", _step.bind(row[0], row[2], -1)))
		var value := _label(pretty(config[row[0]]), 110)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_values[row[0]] = value
		line.add_child(value)
		line.add_child(_button(">", _step.bind(row[0], row[2], 1)))
	if player:
		player.set_physics_process(false)
		player.set_mobile_vector(Vector2.ZERO)
	refresh.call_deferred()

func _label(text: String, width: int) -> Label:
	var l := Label.new()
	l.text = text
	l.custom_minimum_size = Vector2(width, 0)
	l.clip_text = true
	l.add_theme_font_size_override("font_size", 12)
	return l

func _button(text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(40, 34)
	b.pressed.connect(action)
	return b

func _step(key: String, options: Array, dir: int) -> void:
	config[key] = options[posmod(options.find(config[key]) + dir, options.size())]
	changed(key)
	for k in _values:
		_values[k].text = pretty(config[k])
	refresh()

## Diisi turunan.
func changed(_key: String) -> void:
	pass

func refresh() -> void:
	pass

func pretty(value: String) -> String:
	return value

func _save() -> void:
	saved.emit(config)
	close()

func close() -> void:
	_root.remove_from_group("modal")
	if player:
		player.set_physics_process(true)
	queue_free()
