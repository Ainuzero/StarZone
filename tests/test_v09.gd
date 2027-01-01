extends SceneTree
## godot --headless --path . -s tests/test_v09.gd
var fails := 0
func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		printerr("GAGAL: ", what)

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var gs: Node = root.get_node("GameState")
	for f in ["user://save.json", "user://crew.json", "user://layout_v3.json"]:
		DirAccess.remove_absolute(f)
	gs.load_game()
	var D: GDScript = load("res://scripts/planet/planet_data.gd")
	for biome in ["hutan", "gurun", "es"]:
		var a: Object = D.new(5, 42, biome)
		var b: Object = D.new(5, 42, biome)
		check(a.chunk(3, 1) == b.chunk(3, 1), "petak deterministik " + biome)
		check(a.chunk(0, 0) == a.chunk(256, 0) and a.tile(-1, 5) == a.tile(D.W - 1, 5), "bumi bulat tersambung " + biome)
		check(absf(a.elevation(0, 100) - a.elevation(D.W - 1, 100)) < 0.05, "tanpa garis sambung " + biome)
		check(D.passable(a.tile(a.origin.x, a.origin.y)), "landasan aman " + biome)
		var kinds := {}
		for y in range(-800, 800, 40):
			for x in range(0, D.W, 40):
				kinds[a.tile(x, y)] = true
		check(kinds.size() >= 6, "sub-bioma %s: %d" % [biome, kinds.size()])
		check(a.ruins().size() == 8, "reruntuhan " + biome)
	check(D.seed_for(5, 42) != D.seed_for(5, 43), "benih per planet")
	# aset bioma: semua ada, sungai punya jembatan, rimba muncul, tepi air terpasang
	for biome in D.SCATTER:
		for rules in D.SCATTER[biome].values():
			for rule in rules:
				for n in rule[2]:
					var path: String = "res://assets/env/deco_%s_%s.png" % [biome, n.substr(1)] if n.begins_with("@") else "res://assets/env/pack/%s.png" % n
					if ResourceLoader.exists("res://assets/env/extra/%s.png" % n):
						continue
					check(ResourceLoader.exists(path), "aset " + path)
	var h: Object = D.new(5, 42, "hutan")
	var found := {}
	for y in range(-600, 600, 2):
		for x in range(0, 1200, 2):
			found[h.tile(x, y)] = true
	check(found.has(D.RIMBA) and found.has(D.JEMBATAN), "rimba dan jembatan")
	var shore := false
	for cx in 12:
		var cells: PackedInt32Array = h.chunk(cx, 0).cells
		for i in range(0, cells.size(), 3):
			shore = shore or (cells[i + 1] == 2 and cells[i + 2] < 15)
	check(shore, "tepi melengkung")
	check(found.has(D.RAWA), "rawa")
	var props: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/env/pack/props.json"))
	check(props.size() > 75, "jumlah benda")

	# pintu deploy rata lantai dan tombol arah
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var ship: Node = main.get_node("ShipInterior")
	for i in ship.layout.size():
		if ship.layout[i][0] == "deploy":
			check(ship.nodes[i].z_index < 0, "deploy di bawah karakter")
	var editor: Node = main.get_children().filter(func(n): return n.has_method("magnet"))[0]
	editor.enter()
	ship.layout = [["deploy", 800, 500]]
	ship.rebuild()
	editor._select(0)
	editor.magnet_on = false
	editor._process(0.0)
	editor.pad.press(3)
	check(ship.layout[0][1] == 802.0, "ketuk = geser 2 px")
	for i in 60:
		editor.pad._process(0.05)
		editor._process(0.05)
	check(ship.layout[0][1] > 900.0, "tahan = jalan terus")
	editor.pad.release()
	var stop: float = ship.layout[0][1]
	editor._process(0.1)
	check(ship.layout[0][1] == stop, "lepas = berhenti")
	editor.magnet_on = true
	ship.layout = [["deploy", 800, 500], ["deploy", 960, 504]]
	ship.rebuild()
	editor._select(1)
	editor.nudge(Vector2.UP)
	check(ship.layout[1][2] == 500.0, "magnet meluruskan saat diketuk")
	editor.nudge(Vector2.UP)
	check(ship.layout[1][2] == 498.0, "ketuk lagi = lepas dari magnet")
	editor.wipe()
	editor.restore()
	editor.leave()
	main.queue_free()
	await process_frame

	gs.data.planet = 1203
	var p: Node = load("res://scenes/Planet.tscn").instantiate()
	var tiers := []
	var landed := [false]
	p.zoom_tier_changed.connect(func(t): tiers.append(t))
	p.pod_landing_finished.connect(func(): landed[0] = true)
	root.add_child(p)
	for i in 400:
		await process_frame
		if landed[0]:
			break
	check(landed[0], "pendaratan selesai")
	check(p.is_walkable(p.player.position + Vector2(0, 14)), "titik muncul bebas")
	var cam: Object = p.player.camera
	cam.set_zoom_target(0.0)
	for i in 240:
		cam._process(0.05)
	p.atmosphere._process(0.0)
	check(p.atmosphere.tier == "orbit", "zoom sampai orbit")
	for i in 80:
		p.atmosphere._bake()
	check(p.atmosphere._globe_row >= p.atmosphere.GLOBE.y, "tekstur bola selesai")
	for i in 200:
		p.streamer.update(p.LANDER + Vector2(i * 512, 0), Vector2(1600, 900), true)
	check(p.streamer.cache.size() <= p.streamer.CACHE_MAX, "cache LRU")
	check(p.streamer.loaded.size() <= 63, "petak aktif terbatas: %d" % p.streamer.loaded.size())
	p.study(0)
	check(p._found().size() == 1, "reruntuhan tercatat")
	p.queue_free()
	for f in ["user://save.json", "user://crew.json", "user://layout_v3.json"]:
		DirAccess.remove_absolute(f)
	print("HASIL gagal=", fails)
	quit(1 if fails else 0)
