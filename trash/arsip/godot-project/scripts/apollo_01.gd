extends Node2D
class_name Apollo01Scene

const T := 32

@onready var player: PlayerMC = $Player
@onready var hud: TouchHUD = $TouchHUD

# Room definitions matching GDD & APOLLO_01.md (tail left -> cockpit right)
const ROOMS := [
	{ "id": "engine", "name": "Ruang Mesin", "rect": Rect2(2, 2, 6, 16), "floor": Color("4c5666"), "light": Color("ff9f43") },
	{ "id": "pantry", "name": "Pantry (Dapur & Bar)", "rect": Rect2(9, 2, 9, 6), "floor": Color("d4dae2"), "light": Color("ffc978") },
	{ "id": "bed_guest", "name": "Kamar Lain (Kosong)", "rect": Rect2(19, 2, 9, 6), "floor": Color("ccd3de"), "light": Color("ffe0a8") },
	{ "id": "bed_mc", "name": "Kamar MC", "rect": Rect2(29, 2, 9, 6), "floor": Color("c8d0dc"), "light": Color("ffd99e") },
	{ "id": "meeting", "name": "Ruang Meeting", "rect": Rect2(39, 2, 9, 6), "floor": Color("384d69"), "light": Color("57d6ff") },
	{ "id": "corridor", "name": "Lorong Utama", "rect": Rect2(9, 9, 39, 3), "floor": Color("d7dde6"), "light": Color("f0f6ff") },
	{ "id": "medbay", "name": "Ruang Kesehatan", "rect": Rect2(9, 13, 9, 5), "floor": Color("d9eaec"), "light": Color("6ef3d6") },
	{ "id": "food", "name": "Ruang Produksi Makanan", "rect": Rect2(19, 13, 9, 5), "floor": Color("335444"), "light": Color("5ce07f") },
	{ "id": "workshop", "name": "Gudang & Workshop", "rect": Rect2(29, 13, 9, 5), "floor": Color("737b87"), "light": Color("fbbf24") },
	{ "id": "deploy", "name": "Ruang Deploy (Airlock)", "rect": Rect2(39, 13, 9, 5), "floor": Color("4c5666"), "light": Color("eab308") },
	{ "id": "cockpit", "name": "Kokpit Apollo 01", "rect": Rect2(49, 4, 5, 12), "floor": Color("dde2ea"), "light": Color("57d6ff") },
]

var _interactables: Array[Dictionary] = []
var _active_interact: Dictionary = {}
var _light_tex: GradientTexture2D


func _ready() -> void:
	_light_tex = _create_radial_light()
	_build_ship_geometry()
	_build_props()
	_build_lights()
	_register_interactables()

	# Spawn Ryu in Kokpit (right side)
	player.position = Vector2(50.5 * T, 10.2 * T)
	hud.move_vector_changed.connect(player.set_touch_move)
	hud.sprint_toggled.connect(player.set_touch_sprint)
	hud.interact_pressed.connect(_on_interact)
	player.outfit_changed.connect(func(_eva: bool) -> void: _refresh_hud())

	hud.show_dialog(
		player.mc_name,
		"...Tunggu. Ini kan kokpit kapal Apollo 01 dari game Star Zone?! Jelajahi ruangan dan periksa lemari EVA di Ruang Deploy."
	)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact"):
		_on_interact()

	# Detect closest interactable
	var best: Dictionary = {}
	var best_d := INF
	for item in _interactables:
		var d := player.position.distance_to(item["pos"])
		if d < item["radius"] and d < best_d:
			best_d = d
			best = item
	_active_interact = best
	hud.set_interact_prompt(best.get("label", ""))
	_refresh_hud()


func _on_interact() -> void:
	if hud.is_dialog_visible():
		hud.hide_dialog()
		return
	if _active_interact.is_empty():
		return
	var cb: Callable = _active_interact["action"]
	cb.call()


func _refresh_hud() -> void:
	hud.set_player_info(player.mc_name, player.is_eva, _current_room_name())


func _current_room_name() -> String:
	var tile_pos := player.position / T
	for r in ROOMS:
		var rect: Rect2 = r["rect"]
		if rect.has_point(tile_pos):
			return r["name"]
	return "Apollo 01"


func _build_ship_geometry() -> void:
	var ship_layer := Node2D.new()
	ship_layer.name = "ShipDeck"
	ship_layer.z_index = -10
	add_child(ship_layer)

	# Outer NASA Apollo hull shell (cream-white with orange/navy border)
	_add_rect(ship_layer, Rect2(1, 1, 48, 18), Color("bcc6d4"))
	_add_rect(ship_layer, Rect2(49, 3, 6, 14), Color("bcc6d4"))

	for r in ROOMS:
		_add_rect(ship_layer, r["rect"], r["floor"])
		_tile_room_floor(ship_layer, r["id"], r["rect"])

	# En-suite bathrooms in Kamar Lain & Kamar MC
	_add_rect(ship_layer, Rect2(19, 2, 3, 2), Color("7da1b2"))
	_add_rect(ship_layer, Rect2(29, 2, 3, 2), Color("7da1b2"))
	_tile_room_floor(ship_layer, "bathroom", Rect2(19, 2, 3, 2))
	_tile_room_floor(ship_layer, "bathroom", Rect2(29, 2, 3, 2))

	# Doorway cutouts connecting rooms & corridor
	for door_rect in [
		Rect2(8, 9, 1, 2), Rect2(48, 9, 1, 2),
		Rect2(12, 8, 2, 1), Rect2(23, 8, 2, 1), Rect2(33, 8, 2, 1), Rect2(42, 8, 2, 1),
		Rect2(12, 12, 2, 1), Rect2(23, 12, 2, 1), Rect2(33, 12, 2, 1), Rect2(42, 12, 2, 1),
	]:
		_add_rect(ship_layer, door_rect, Color("c8d0db"))

	# Wall collision segments around hull & room partitions
	var walls := StaticBody2D.new()
	walls.name = "HullColliders"
	add_child(walls)
	var wall_rects: Array[Rect2] = [
		Rect2(1, 1, 48, 1), Rect2(1, 18, 48, 1), # Top/bottom outer hull
		Rect2(1, 1, 1, 18), # Stern outer wall
		Rect2(49, 3, 6, 1), Rect2(49, 16, 6, 1), Rect2(54, 4, 1, 12), # Cockpit hull
		# Engine partition (gap y=9..11)
		Rect2(8, 2, 1, 7), Rect2(8, 11, 1, 7),
		# Cockpit partition (gap y=9..11)
		Rect2(48, 2, 1, 7), Rect2(48, 11, 1, 7),
		# Vertical dividers between top & bottom rooms
		Rect2(18, 2, 1, 6), Rect2(28, 2, 1, 6), Rect2(38, 2, 1, 6),
		Rect2(18, 13, 1, 5), Rect2(28, 13, 1, 5), Rect2(38, 13, 1, 5),
		# Corridor top walls (with 2-tile doors)
		Rect2(9, 8, 3, 1), Rect2(14, 8, 9, 1), Rect2(25, 8, 8, 1), Rect2(35, 8, 7, 1), Rect2(44, 8, 4, 1),
		# Corridor bottom walls (with 2-tile doors)
		Rect2(9, 12, 3, 1), Rect2(14, 12, 9, 1), Rect2(25, 12, 8, 1), Rect2(35, 12, 7, 1), Rect2(44, 12, 4, 1),
		# En-suite bathroom partitions (doorways at x=20 & x=30)
		Rect2(19, 4, 1, 1), Rect2(21, 4, 2, 1), Rect2(22, 2, 1, 2),
		Rect2(29, 4, 1, 1), Rect2(31, 4, 2, 1), Rect2(32, 2, 1, 2),
	]
	for wr in wall_rects:
		_add_wall_collider(walls, wr)


func _tile_room_floor(parent: Node2D, room_id: String, tile_rect: Rect2) -> void:
	var floor_map := {
		"corridor": "res://assets/sliced/floors/corridor_4.png",
		"engine": "res://assets/sliced/floors/engine_0.png",
		"pantry": "res://assets/sliced/floors/pantry_0.png",
		"bed_guest": "res://assets/sliced/floors/crew_quarters_0.png",
		"bed_mc": "res://assets/sliced/floors/crew_quarters_2.png",
		"bathroom": "res://assets/sliced/floors/bathroom_0.png",
		"meeting": "res://assets/sliced/floors/meeting_0.png",
		"cockpit": "res://assets/sliced/floors/cockpit_0.png",
		"workshop": "res://assets/sliced/floors/storage_0.png",
		"deploy": "res://assets/sliced/floors/engine_4.png",
	}
	if not floor_map.has(room_id):
		return
	var tex := load(floor_map[room_id]) as Texture2D
	if tex == null:
		return
	var x0 := int(tile_rect.position.x)
	var y0 := int(tile_rect.position.y)
	var w := int(tile_rect.size.x)
	var h := int(tile_rect.size.y)
	for ty in range(y0, y0 + h):
		for tx in range(x0, x0 + w):
			var spr := Sprite2D.new()
			spr.texture = tex
			spr.centered = false
			spr.position = Vector2(tx * T, ty * T)
			parent.add_child(spr)


func _build_props() -> void:
	var props_layer := Node2D.new()
	props_layer.name = "Props"
	props_layer.y_sort_enabled = true
	add_child(props_layer)

	var props := [
		["res://assets/sliced/engine/row0_col0.png", Vector2(5.0, 10.0), Vector2(64, 64)],
		["res://assets/sliced/engine/row1_col0.png", Vector2(3.3, 3.5), Vector2(44, 48)],
		["res://assets/sliced/engine/row1_col0.png", Vector2(6.2, 3.5), Vector2(44, 48)],
		["res://assets/sliced/pantry/row0_col0.png", Vector2(12.0, 2.7), Vector2(72, 36)],
		["res://assets/sliced/pantry/row1_col0.png", Vector2(11.2, 5.0), Vector2(72, 34)],
		["res://assets/sliced/pantry/row2_col0.png", Vector2(16.4, 2.8), Vector2(44, 44)],
		["res://assets/sliced/pantry/row5_col0.png", Vector2(15.7, 5.4), Vector2(64, 38)],
		["res://assets/sliced/bathroom/row0_col0.png", Vector2(19.7, 2.7), Vector2(30, 34)],
		["res://assets/sliced/bathroom/row2_col0.png", Vector2(21.0, 2.5), Vector2(26, 24)],
		["res://assets/sliced/bathroom/row1_col0.png", Vector2(21.6, 3.0), Vector2(22, 24)],
		["res://assets/sliced/bedroom/row0_col0.png", Vector2(26.2, 3.4), Vector2(44, 58)],
		["res://assets/sliced/bedroom/row1_col0.png", Vector2(24.0, 2.7), Vector2(46, 32)],
		["res://assets/sliced/bathroom/row0_col0.png", Vector2(29.7, 2.7), Vector2(30, 34)],
		["res://assets/sliced/bathroom/row2_col0.png", Vector2(31.0, 2.5), Vector2(26, 24)],
		["res://assets/sliced/bathroom/row1_col0.png", Vector2(31.6, 3.0), Vector2(22, 24)],
		["res://assets/sliced/bedroom/row0_col0.png", Vector2(36.1, 3.4), Vector2(48, 60)],
		["res://assets/sliced/bedroom/row1_col0.png", Vector2(33.8, 2.7), Vector2(46, 32)],
		["res://assets/sliced/cockpit/row3_col0.png", Vector2(43.4, 4.9), Vector2(64, 56)],
		["res://assets/sliced/workshop/row0_col0.png", Vector2(30.4, 15.6), Vector2(44, 40)],
		["res://assets/sliced/workshop/row2_col0.png", Vector2(34.7, 15.5), Vector2(62, 40)],
		["res://assets/sliced/workshop/row1_col0.png", Vector2(36.9, 14.6), Vector2(44, 62)],
		["res://assets/sliced/lounge/row1_col1.png", Vector2(40.1, 14.8), Vector2(46, 66)],
		["res://assets/sliced/lounge/row0_col1.png", Vector2(46.1, 15.3), Vector2(46, 56)],
		["res://assets/sliced/cockpit/row1_col3.png", Vector2(52.5, 10.0), Vector2(42, 64)],
		["res://assets/sliced/cockpit/row0_col1.png", Vector2(51.1, 10.0), Vector2(34, 42)],
	]
	for item in props:
		var tex := load(item[0]) as Texture2D
		if tex == null:
			continue
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.position = item[1] * T
		var target_sz: Vector2 = item[2]
		var s := minf(target_sz.x / tex.get_width(), target_sz.y / tex.get_height())
		spr.scale = Vector2(s, s)
		props_layer.add_child(spr)


func _add_rect(parent: Node2D, tile_rect: Rect2, color: Color) -> void:
	var r := ColorRect.new()
	r.position = tile_rect.position * T
	r.size = tile_rect.size * T
	r.color = color
	parent.add_child(r)


func _add_wall_collider(parent: StaticBody2D, tile_rect: Rect2) -> void:
	var cs := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = tile_rect.size * T
	cs.shape = shape
	cs.position = (tile_rect.position + tile_rect.size * 0.5) * T
	parent.add_child(cs)


func _build_lights() -> void:
	var mod := CanvasModulate.new()
	mod.color = Color(0.76, 0.80, 0.88)
	add_child(mod)

	for r in ROOMS:
		var light := PointLight2D.new()
		var rect: Rect2 = r["rect"]
		light.position = (rect.position + rect.size * 0.5) * T
		light.texture = _light_tex
		light.color = r["light"]
		light.energy = 0.85
		light.texture_scale = maxf(rect.size.x, rect.size.y) * 0.25
		add_child(light)


func _create_radial_light() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 256
	tex.height = 256
	return tex


func _register_interactables() -> void:
	_interactables = [
		{
			"pos": Vector2(40.2 * T, 14.8 * T),
			"radius": 52.0,
			"label": "GANTI EVA",
			"action": _use_wardrobe,
		},
		{
			"pos": Vector2(52.2 * T, 10.0 * T),
			"radius": 52.0,
			"label": "PETA GALAKSI",
			"action": _use_cockpit,
		},
		{
			"pos": Vector2(5.0 * T, 10.0 * T),
			"radius": 64.0,
			"label": "WARP CORE",
			"action": _use_warp_core,
		},
	]


func _use_wardrobe() -> void:
	var eva := player.toggle_eva_suit()
	hud.show_dialog("Lemari Baju Astronot", "Memakai Baju Astronot Apollo 01 (helm kaca bening)." if eva else "Kembali ke seragam kapten kasual.")


func _use_cockpit() -> void:
	hud.show_dialog("Konsol Kokpit", "Sistem navigasi manual & Auto-Pilot Waypoint siap dikembangkan di Fase 2!")


func _use_warp_core() -> void:
	hud.show_dialog("Ruang Mesin", "Reaktor Apollo 01 dan 3 pendorong ekor bekerja stabil 100%.")
