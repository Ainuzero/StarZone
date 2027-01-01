extends Node2D
## Permukaan planet bola: petak dimuat bertahap, tambang, reruntuhan, kembali lewat pod.
const PlanetGen := preload("res://scripts/planet/planet_gen.gd")
const Dialog := preload("res://scripts/ui/dialog.gd")
const Pod := preload("res://scripts/pod/pod.gd")
const PodBuilder := preload("res://scripts/ui/pod_builder.gd")
const Atmosphere := preload("res://scripts/planet/atmosphere.gd")
const Data := preload("res://scripts/planet/planet_data.gd")
const Streamer := preload("res://scripts/planet/chunk_streamer.gd")
const Universe := preload("res://scripts/space/universe.gd")
const Settlement := preload("res://scripts/planet/settlement.gd")
const Guide := preload("res://scripts/planet/guide_arrow.gd")
const SPAWN_RANGE := 24 * 32.0   ## jarak dari tepi pemukiman untuk memunculkannya

signal zoom_tier_changed(tier: String)
signal planet_loaded(planet_id: int)
signal pod_landing_finished

var LANDER := Vector2.ZERO
var data: Data
var streamer: Streamer
var atmosphere: Atmosphere
var ruins: Array[Vector2i] = []
var _landed := false
var towns := {}          ## indeks pemukiman -> node
var target := 0          ## tujuan terpilih: indeks pemukiman, -1 = pod
var guide: Node2D

var planet: Dictionary
var blocks: Array[Rect2] = []
var world := Node2D.new()
var _pod: Node2D
var _pod_block: Rect2
var _pod_spot: ShipInteractable
var player: StarZonePlayer
var dialog: CanvasLayer
var hud: StarZoneMobileHUD

func _ready() -> void:
	planet = PlanetGen.make(int(GameState.data.planet))
	if str(GameState.data.get("planet_name", "")) != "":
		planet.name = GameState.data.planet_name
	data = Data.new(Universe.world_seed(), int(GameState.data.planet), planet.biome)
	LANDER = Vector2(data.origin * Data.TILE)
	world.y_sort_enabled = true
	add_child(world)
	streamer = Streamer.new()
	streamer.data = data
	streamer.world = world
	streamer.prop_used.connect(func(prop, node, spot): collect(prop.id, prop.kind, node, spot))
	add_child(streamer)
	_pod_spot = _spot("KAPAL", "Lander", LANDER)
	_pod_spot.used.connect(func():
		dialog.open("Pod", "Kembali ke Apollo 01?", [["Kembali", go_home], ["Rakit pod", open_pod_builder]]))
	_place_pod()
	_place_ruins()
	player = preload("res://scenes/player/Player.tscn").instantiate()
	player.position = Vector2(LANDER.x, _pod_block.end.y + 56.0)
	world.add_child(player)
	player.walkable = is_walkable
	# Muat petak awal sekaligus sebelum terlihat.
	streamer.update(player.position, Vector2(640, 360), true)
	player.set_eva(true)
	player.camera.free = true
	player.camera.setup(Vector2(1600, 900), 0.15)
	player.camera.descend()
	# Latar parallax (lapisan jauh, bergerak lebih pelan = kedalaman).
	_build_parallax(player.camera)
	# Lapisan HD-2.5D: pencahayaan dinamis, kabut, partikel.
	var hd := preload("res://scripts/planet/hd25d.gd").new()
	hd.world = world
	hd.camera = player.camera
	add_child(hd)
	atmosphere = Atmosphere.new()
	atmosphere.data = data
	atmosphere.camera = player.camera
	atmosphere.zoom_tier_changed.connect(func(t): zoom_tier_changed.emit(t))
	add_child(atmosphere)
	hud = preload("res://scenes/ui/MobileHUD.tscn").instantiate()
	add_child(hud)
	hud.bind(player)
	dialog = Dialog.new()
	dialog.player = player
	add_child(dialog)
	guide = Guide.new()
	guide.z_index = 200
	add_child(guide)
	_build_direction_button()
	target = _nearest()
	_update_towns()
	hud.attack_pressed.connect(dialog.bag)
	planet_loaded.emit.call_deferred(int(GameState.data.planet))

## Pod digambar di atas tanah, di bawah karakter.
func _place_pod() -> void:
	if _pod:
		_pod.queue_free()
		blocks.erase(_pod_block)
	var built := Pod.build(Pod.current())
	var rect: Rect2 = built.rect
	var s := 240.0 / rect.size.x
	_pod = built.node
	_pod.scale = Vector2.ONE * s
	_pod.position = LANDER - Vector2(rect.get_center().x * s, 0)
	add_child(_pod)
	move_child(_pod, world.get_index())
	var hull: float = built.hull_height * s
	_pod_block = Rect2(LANDER.x - 120.0, LANDER.y - hull * 0.5, 240.0, hull)
	blocks.append(_pod_block)
	_pod_spot.position = Vector2(LANDER.x, _pod_block.end.y + 6.0)

func open_pod_builder() -> void:
	var b := PodBuilder.new()
	add_child(b)
	b.saved.connect(func(config: Dictionary):
		GameState.data.pod = config
		GameState.save_game()
		_place_pod()
		if _pod_block.has_point(player.position + Vector2(0, 14)):
			player.position.y = _pod_block.end.y + 20.0)
	b.start(player)

func is_walkable(p: Vector2) -> bool:
	if blocks.any(func(b): return b.has_point(p)):
		return false
	for t in towns.values():
		if t.blocks.any(func(b): return b.has_point(p)):
			return false
		if t.houses.any(func(h): return h.has_method("blocked") and h.blocked(p)):
			return false
	return streamer.is_walkable(p)

func _place_ruins() -> void:
	ruins = data.ruins()
	for i in ruins.size():
		# Salinan terdekat dari pod (dunia berulang ke timur-barat).
		var dx := posmod(ruins[i].x - data.origin.x + Data.W / 2, Data.W) - Data.W / 2
		var at := Vector2((data.origin.x + dx) * Data.TILE, ruins[i].y * Data.TILE)
		streamer.sprite("res://assets/env/pack/pilar.png" if data.biome == "gurun" else "res://assets/env/ruin.png", at)
		blocks.append(Rect2(at + Vector2(-34, -22), Vector2(68, 22)))
		_spot("RERUNTUHAN", "ruin", at + Vector2(0, 20)).used.connect(study.bind(i))
		_place_chest(i, at + Vector2(62, 4))

## Pusat pemukiman dalam piksel: salinan terdekat dari pemain (planet berulang ke timur-barat).
func town_position(i: int) -> Vector2:
	var s: Dictionary = data.settlements[i]
	var x: float = s.center.x * Data.TILE
	var around := float(Data.W * Data.TILE)
	var from := player.position.x if player else LANDER.x
	x += roundf((from - x) / around) * around
	return Vector2(x, s.center.y * Data.TILE)

func _nearest() -> int:
	var best := -1
	var distance := INF
	for i in data.settlements.size():
		var d := town_position(i).distance_to(player.position)
		if d < distance:
			distance = d
			best = i
	return best

## "120 m ↗" dari pemain ke sebuah titik.
func bearing(to: Vector2) -> String:
	var v := to - player.position
	var arrow: String = ["→", "↘", "↓", "↙", "←", "↖", "↑", "↗"][posmod(roundi(v.angle() / (PI / 4.0)), 8)]
	return "%d m %s" % [int(v.length() / Data.TILE), arrow]

func directions_text() -> String:
	var lines := []
	for i in data.settlements.size():
		lines.append("%s: %s" % [data.settlements[i].name, bearing(town_position(i))])
	return "\n".join(lines)

func open_directions() -> void:
	var choices := []
	for i in data.settlements.size():
		choices.append(["%s  (%s)" % [data.settlements[i].name, bearing(town_position(i))], func(): target = i])
	choices.append(["Pod  (%s)" % bearing(LANDER), func(): target = -1])
	dialog.open("Arah", "Pilih tujuan. Ikuti panah kuning di dekat kaki.", choices)

func _build_direction_button() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	var b := Button.new()
	b.name = "Arah"
	b.text = "ARAH"
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 12)
	b.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	b.offset_left = -118.0
	b.offset_right = -66.0
	b.offset_top = 56.0
	b.offset_bottom = 96.0
	b.add_to_group("no_pinch")
	b.pressed.connect(func():
		if not dialog.is_open():
			open_directions())
	layer.add_child(b)

func _update_towns() -> void:
	for i in data.settlements.size():
		var s: Dictionary = data.settlements[i]
		var at := town_position(i)
		var gap := (player.position - at).abs() - Vector2(s.half) * Data.TILE
		var far := maxf(gap.x, gap.y)
		if towns.has(i) and (far > SPAWN_RANGE * 1.5 or towns[i].center != at):
			towns[i].queue_free()
			towns.erase(i)
		if not towns.has(i) and far < SPAWN_RANGE:
			var t := Settlement.new()
			t.info = s
			t.center = at
			t.world = world
			t.walkable = is_walkable
			t.dialog = dialog
			t.directions = directions_text
			add_child(t)
			towns[i] = t

## Peti bekal di samping reruntuhan, sekali ambil.
func _place_chest(i: int, at: Vector2) -> void:
	var id := "peti:%d:%d" % [data.seed, i]
	if id in GameState.data.mined or not is_walkable(at):
		return
	var chest: Sprite2D = streamer.sprite("res://assets/env/extra/peti.png", at)
	var spot := _spot("PETI", "peti", at)
	spot.used.connect(func():
		GameState.data.food = int(GameState.data.food) + 2
		GameState.data.mined.append(id)
		chest.queue_free()
		spot.queue_free()
		GameState.save_game()
		dialog.open("Peti tua", "Isinya bekal yang masih awet. Makanan +2."))

func _found() -> Array:
	return GameState.data.get("ruins", {}).get(str(data.seed), [])

func study(i: int) -> void:
	var all: Dictionary = GameState.data.get("ruins", {})
	var mine: Array = _found()
	if mine.any(func(v): return int(v) == i):
		dialog.open("Reruntuhan", "Ukiran ini sudah kamu catat.")
		return
	mine.append(i)
	all[str(data.seed)] = mine
	GameState.data["ruins"] = all
	GameState.data.crystal = int(GameState.data.crystal) + 2
	GameState.save_game()
	dialog.open("Reruntuhan %d/%d" % [mine.size(), ruins.size()], "Ukiran kuno tentang penjaga waktu tercatat. Kristal +2.")

func _spot(text: String, id: String, at: Vector2) -> ShipInteractable:
	var a := ShipInteractable.new()
	a.display_name = id
	a.position = at + Vector2(0, -10)
	var shape := CollisionShape2D.new()
	shape.shape = CircleShape2D.new()
	shape.shape.radius = 20.0
	a.add_child(shape)
	if text != "":
		var label := Label.new()
		label.text = text
		label.position = Vector2(-50, 16)
		label.size = Vector2(100, 20)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 11)
		a.add_child(label)
	world.add_child(a)
	return a

func collect(id: String, kind: String, node: Node, spot: Node) -> void:
	var d: Dictionary = GameState.data
	if id in d.mined:
		return
	if float(d.energy) < 5.0:
		dialog.open("Lelah", "Energi habis. Makan lewat TAS atau tidur di kapal.")
		return
	d.energy = float(d.energy) - 5.0
	var key := "crystal" if kind == "crystal" else "food"
	d[key] = int(d[key]) + 1
	d.mined.append(id)
	node.queue_free()
	spot.queue_free()
	GameState.save_game()

func go_home() -> void:
	GameState.data.from_planet = true
	GameState.save_game()
	get_tree().change_scene_to_file.call_deferred("res://scenes/Main.tscn")

func _process(delta: float) -> void:
	var d: Dictionary = GameState.data
	var cam: ZoomCamera = player.camera
	streamer.update(player.position, get_viewport_rect().size / cam.zoom.x)
	_update_towns()
	var goal := town_position(target) if target >= 0 else LANDER
	guide.position = player.position
	guide.direction = goal - player.position
	guide.queue_redraw()
	if not _landed and cam.zoom.x > ZoomCamera.NORMAL * 0.95:
		_landed = true
		pod_landing_finished.emit()
	var home := LANDER - player.position
	if not dialog.is_open():
		# Dekat pod tabung O2 terisi kembali; di luar itu berkurang.
		d.o2 = clampf(float(d.o2) + delta * (20.0 if home.length() < 260.0 else -0.25), 0.0, 100.0)
		if d.o2 <= 0.0:
			set_process(false)
			go_home()
	var arrow: String = ["→", "↘", "↓", "↙", "←", "↖", "↑", "↗"][posmod(roundi(home.angle() / (PI / 4.0)), 8)]
	var here := Vector2i((player.position / Data.TILE).floor())
	hud.set_status(d.energy, d.o2, "%s · %s\nPod %d m %s · Reruntuhan %d/%d · Kristal %d" % [planet.name, data.area_name(here.x, here.y),
		int(home.length() / Data.TILE), arrow, _found().size(), ruins.size(), int(d.crystal)]
		+ ("\nTujuan: %s %s" % [data.settlements[target].name, bearing(goal)] if target >= 0 else ""))


## Lapisan parallax jauh: puncak gunung/bukit samar yang bergerak lebih lambat.
var _parallax: Parallax2D

func _build_parallax(cam: Camera2D) -> void:
	_parallax = Parallax2D.new()
	_parallax.scroll_scale = Vector2(0.35, 0.22)
	_parallax.z_index = -40
	add_child(_parallax)
	var hue: Color = Color(0.30, 0.38, 0.52, 0.55)
	for i in 26:
		var hill := Polygon2D.new()
		var w := 380.0
		var h := 90.0 + (i % 4) * 34.0
		var x := i * 340.0 - 200.0
		hill.polygon = PackedVector2Array([
			Vector2(x, 120), Vector2(x + w * 0.22, 120 - h * 0.55),
			Vector2(x + w * 0.5, 120 - h), Vector2(x + w * 0.8, 120 - h * 0.6),
			Vector2(x + w, 120)])
		hill.color = hue.darkened((i % 3) * 0.12)
		_parallax.add_child(hill)
