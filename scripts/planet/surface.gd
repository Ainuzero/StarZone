extends Node2D
## Permukaan planet: tambang kristal, panen tanaman, kembali lewat lander.
const PlanetGen := preload("res://scripts/planet/planet_gen.gd")
const Dialog := preload("res://scripts/ui/dialog.gd")
const Pod := preload("res://scripts/pod/pod.gd")
const PodBuilder := preload("res://scripts/ui/pod_builder.gd")
const SkyLayer := preload("res://scripts/planet/sky.gd")
const SIZE := Vector2(1280, 960)
const LANDER := Vector2(640, 440)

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
	var ground := Sprite2D.new()
	ground.texture = load("res://assets/env/ground_%s.png" % planet.biome)
	ground.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	ground.region_enabled = true
	# Tanah dilebihkan jauh di luar area jalan untuk zoom out.
	ground.region_rect = Rect2(Vector2(-3840, -3840), SIZE + Vector2(7680, 7680))
	ground.position = Vector2(-3840, -3840)
	ground.centered = false
	add_child(ground)
	world.y_sort_enabled = true
	add_child(world)
	_pod_spot = _spot("KAPAL", "Lander", LANDER)
	_pod_spot.used.connect(func():
		dialog.open("Pod", "Kembali ke Apollo 01?", [["Kembali", go_home], ["Rakit pod", open_pod_builder]]))
	_place_pod()
	_scatter()
	_decorate()
	player = preload("res://scenes/player/Player.tscn").instantiate()
	player.position = Vector2(LANDER.x, _pod_block.end.y + 56.0)
	world.add_child(player)
	player.walkable = is_walkable
	player.set_eva(true)
	player.camera.setup(SIZE, 0.45)
	player.camera.descend()
	var sky := SkyLayer.new()
	sky.camera = player.camera
	add_child(sky)
	hud = preload("res://scenes/ui/MobileHUD.tscn").instantiate()
	add_child(hud)
	hud.bind(player)
	dialog = Dialog.new()
	dialog.player = player
	add_child(dialog)
	hud.attack_pressed.connect(dialog.bag)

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
	if not Rect2(16, 32, SIZE.x - 32, SIZE.y - 48).has_point(p):
		return false
	return not blocks.any(func(b): return b.has_point(p))

func _scatter() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = int(planet.seed)
	var used: Array[Vector2] = [LANDER]
	var i := 0
	while i < 60:
		var at := Vector2(r.randf_range(60, SIZE.x - 60), r.randf_range(70, SIZE.y - 40)).round()
		if used.any(func(u): return u.distance_to(at) < (170.0 if u == LANDER else 62.0)):
			continue
		used.append(at)
		var kind: String = "crystal" if i < 14 else ("plant" if i < 30 else "rock")
		var id := i
		i += 1
		if id in GameState.data.mined.map(func(v): return int(v)):
			continue
		var node := _prop("res://assets/env/%s_%s.png" % [kind, planet.biome], at)
		if kind == "rock":
			blocks.append(Rect2(at + Vector2(-24, -20), Vector2(48, 24)))
		else:
			var spot := _spot("", kind, at)
			spot.used.connect(collect.bind(id, kind, node, spot))

## Posisi = kaki benda, supaya y-sort benar.
func _prop(path: String, at: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(path)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.offset = Vector2(0, -s.texture.get_height() * 0.5)
	s.position = at
	world.add_child(s)
	return s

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

func collect(id: int, kind: String, node: Node, spot: Node) -> void:
	var d: Dictionary = GameState.data
	if id in d.mined.map(func(v): return int(v)):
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
	if not dialog.is_open():
		d.o2 = maxf(0.0, float(d.o2) - delta * 0.6)
		if d.o2 <= 0.0:
			set_process(false)
			go_home()
	hud.set_status(d.energy, d.o2, "%s · kristal %d" % [planet.name, int(d.crystal)])

## Hiasan bioma, selalu sama untuk planet yang sama.
func _decorate() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = int(planet.seed) + 999
	for i in 40:
		var at := Vector2(r.randf_range(50, SIZE.x - 50), r.randf_range(120, SIZE.y - 30)).round()
		var path := "res://assets/env/deco_%s_%d.png" % [planet.biome, r.randi() % 4]
		if at.distance_to(LANDER) < 220.0 or not ResourceLoader.exists(path):
			continue
		if world.get_children().any(func(n): return n is Node2D and n.position.distance_to(at) < 66.0):
			continue
		_prop(path, at)
		blocks.append(Rect2(at + Vector2(-14, -14), Vector2(28, 16)))
