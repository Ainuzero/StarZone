extends CanvasLayer
## Tamu, rekrut, keakraban, hari, simpan/muat, dan panel kru.

const MAX_CREW := 4
const BOND := ["Asing", "Kenal", "Teman", "Sahabat"]
const LINES := {
	"Pilot": "Jalur lompatan berikutnya sudah saya hitung, Kapten.",
	"Teknisi": "Reaktornya sehat. Pipa pendingin saja yang cerewet.",
	"Medis": "Jangan lupa tidur. Itu perintah dokter.",
	"Koki": "Malam ini sup protein. Jangan protes dulu.",
	"Peneliti": "Sinyal dari sektor luar itu polanya aneh sekali.",
	"Penjaga": "Airlock aman. Saya berjaga.",
	"Botanis": "Bibit di pot itu akhirnya bertunas.",
}
var save_path := "user://crew.json"
var state := {"day": 1, "next_seed": 1001, "crew": []}
var ship: Node2D
var player: Node2D
var visitor: Npc
var _panel: PanelContainer
var _box: VBoxContainer

func setup(ship_node: Node2D) -> void:
	ship = ship_node
	player = ship.get_node("Player")

func _ready() -> void:
	layer = 3
	load_state()
	var open := _button("KRU", show_crew)
	open.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	open.position = Vector2(-94, 10)
	open.size = Vector2(82, 36)
	preload("res://scripts/ui/cozy.gd").icon(open, "kru")
	add_child(open)
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_panel.position = Vector2(-190, 16)
	_panel.custom_minimum_size = Vector2(380, 0)
	_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#101F30")
	style.border_color = Color("#38BDF8")
	style.set_border_width_all(2)
	style.set_content_margin_all(10)
	_panel.add_theme_stylebox_override("panel", style)
	add_child(_panel)
	_box = VBoxContainer.new()
	_panel.add_child(_box)
	for i in state.crew.size():
		_spawn(state.crew[i], Vector2(760 + i * 190, 560))
	call_visitor()

func load_state() -> void:
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(save_path)) if FileAccess.file_exists(save_path) else null
	if saved is Dictionary and saved.has("crew"):
		state = saved

func save_state() -> void:
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(state))

func _spawn(data: Dictionary, at: Vector2) -> Npc:
	var n := Npc.new()
	n.data = data
	n.position = at
	n.walkable = ship.is_walkable
	n.talked.connect(talk)
	ship.add_child(n)
	return n

func call_visitor() -> void:
	if is_instance_valid(visitor) or state.crew.size() >= MAX_CREW:
		return
	visitor = _spawn(NpcGenerator.generate(int(state.next_seed)), Vector2(1400, 545))

func recruit() -> bool:
	if not is_instance_valid(visitor) or state.crew.size() >= MAX_CREW:
		return false
	visitor.data.merge({"bond": 0, "talk_day": 0})
	state.crew.append(visitor.data)
	visitor = null
	state.next_seed = int(state.next_seed) + 1
	save_state()
	_close()
	return true

func reject() -> void:
	if is_instance_valid(visitor):
		visitor.queue_free()
		visitor = null
		state.next_seed = int(state.next_seed) + 1
		save_state()
	_close()

func dismiss(data: Dictionary) -> void:
	state.crew.erase(data)
	for n in ship.get_children():
		if n is Npc and is_same(n.data, data):
			n.queue_free()
	save_state()
	show_crew()

func next_day() -> void:
	state.day = int(state.day) + 1
	save_state()
	call_visitor()
	_open("Hari ke-%d" % state.day, "Kamu bangun dengan segar.")

func talk(n: Npc) -> void:
	var d := n.data
	var info := "%s, %d th · %s · %s · keahlian %d/5" % [d.species, int(d.age), d.role, d.trait, int(d.skill)]
	if n == visitor:
		_open(d.name, info + "\n\"Boleh saya ikut di kapal ini, Kapten?\"", [["Rekrut", recruit], ["Tolak", reject]], n)
		return
	if int(d.talk_day) != int(state.day):
		d.talk_day = int(state.day)
		d.bond = mini(int(d.bond) + 1, BOND.size() * 3 - 1)
		save_state()
	_open(d.name, "%s\nKeakraban: %s\n\"%s\"" % [info, BOND[int(d.bond) / 3], LINES[d.role]], [], n)

func show_crew() -> void:
	var rows := []
	for d in state.crew:
		rows.append(["Turunkan " + d.name, dismiss.bind(d)])
	var text := "\n".join(state.crew.map(func(d): return "%s — %s, %s (%s)" % [d.name, d.role, d.species, BOND[int(d.bond) / 3]]))
	rows.append(["Kredit", show_credits])
	_open("Kru %d/%d · Hari %d" % [state.crew.size(), MAX_CREW, int(state.day)], text if text != "" else "Belum ada kru.", rows)

func show_credits() -> void:
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/npc/credits.json"))
	var seen := {}
	for c in all.values():
		var k: Variant = c.kredit
		seen["%s: %s [%s]" % [c.item, str(k[1]).strip_edges(), str(k[2]).strip_edges()] if k is Array else str(k)] = true
	_open("Kredit sprite (Universal LPC)", "\n".join(seen.keys()), [], null, true)

func _button(text: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 30)
	b.pressed.connect(action)
	return b

func _open(title: String, text: String, actions: Array = [], n: Npc = null, scroll := false) -> void:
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
	body.custom_minimum_size = Vector2(360, 0)
	body.add_theme_font_size_override("font_size", 11)
	if scroll:
		var s := ScrollContainer.new()
		s.custom_minimum_size = Vector2(360, 220)
		s.add_child(body)
		_box.add_child(s)
	else:
		_box.add_child(body)
	for a in actions:
		_box.add_child(_button(a[0], a[1]))
	_box.add_child(_button("Tutup", _close))
	_panel.visible = true
	_panel.reset_size()
	player.set_physics_process(false)

func _close() -> void:
	_panel.visible = false
	player.set_physics_process(true)
