extends CanvasLayer
## Kotak dialog dengan pilihan. Gerak pemain dijeda selama terbuka.
var player: Node
var _panel := PanelContainer.new()
var _box := VBoxContainer.new()

func _ready() -> void:
	layer = 4
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#101F30")
	style.border_color = Color("#38BDF8")
	style.set_border_width_all(2)
	style.set_content_margin_all(10)
	_panel.add_theme_stylebox_override("panel", style)
	_panel.custom_minimum_size = Vector2(360, 0)
	_panel.visible = false
	add_child(_panel)
	_panel.add_child(_box)

func is_open() -> bool:
	return _panel.visible

## actions: [[teks, Callable], ...]
func open(title: String, text: String, actions: Array = []) -> void:
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	var head := Label.new()
	head.text = title
	head.add_theme_color_override("font_color", Color("#F59E0B"))
	_box.add_child(head)
	var body := Label.new()
	body.text = text
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(340, 0)
	body.add_theme_font_size_override("font_size", 12)
	_box.add_child(body)
	for a in actions + [["Tutup", Callable()]]:
		var b := Button.new()
		b.text = a[0]
		b.custom_minimum_size = Vector2(0, 32)
		b.pressed.connect(_choose.bind(a[1]))
		_box.add_child(b)
	_panel.visible = true
	_panel.reset_size()
	_panel.position = Vector2((get_viewport().get_visible_rect().size.x - 360) * 0.5, 14)
	if player:
		player.set_physics_process(false)

func _choose(action: Callable) -> void:
	_panel.visible = false
	if player:
		player.set_physics_process(true)
	if action.is_valid():
		action.call()

func bag() -> void:
	var d: Dictionary = GameState.data
	open("Tas", "Makanan: %d\nKristal: %d\nSel energi: %d" % [int(d.food), int(d.crystal), int(d.cell)],
		[["Makan (+30 energi)", func(): _after(GameState.eat(), "Kamu makan.", "Makanan habis.")],
		["Pakai sel energi", func(): _after(GameState.use_cell(), "Energi penuh.", "Belum punya sel energi.")]])

func _after(ok: bool, yes: String, no: String) -> void:
	open("Tas", yes if ok else no)
