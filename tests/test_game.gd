extends SceneTree
## godot --headless --path . -s tests/test_game.gd
var fails := 0
func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		printerr("GAGAL: ", what)

func _crystals(p: Node) -> Array:
	return p.world.get_children().filter(func(n): return n is ShipInteractable and n.display_name == "crystal" and not n.is_queued_for_deletion())

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var gs: Node = root.get_node("GameState")
	for f in ["user://save.json", "user://crew.json", "user://layout_v2.json"]:
		DirAccess.remove_absolute(f)
	gs.load_game()
	var gen: GDScript = load("res://scripts/planet/planet_gen.gd")
	check(gen.make(11) == gen.make(11), "planet deterministik")
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var ship: Node = main.get_node("ShipInterior")
	ship.layout = ship.default_layout.duplicate(true)
	ship.rebuild()
	for s in ship.spots():
		var near := false
		for x in range(-56, 57, 8):
			for y in range(-56, 57, 8):
				near = near or (Vector2(x, y).length() <= 56 and ship.is_walkable(s.position + Vector2(x, y + 14)))
		check(near, "spot terjangkau " + s.display_name)
	# Semua aksi harus bisa didatangi berjalan kaki dari lorong.
	var seen := {Vector2i(80, 35): true}
	var queue: Array[Vector2i] = [Vector2i(80, 35)]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_back()
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var q: Vector2i = c + d
			if not seen.has(q) and ship.is_walkable(Vector2(q) * 16.0):
				seen[q] = true
				queue.append(q)
	for s in ship.spots():
		check(seen.keys().any(func(c): return (Vector2(c) * 16.0).distance_to(s.position + Vector2(0, 14)) <= 56.0), "tidak ada jalan ke " + s.display_name)
	# Bongkar semua, pasang, simpan, muat.
	ship.layout = []
	ship.rebuild()
	check(ship.spots().is_empty() and ship.is_walkable(Vector2(928, 440)), "bongkar semua")
	ship.layout = [["deploy", 800, 500]]
	ship.save_layout()
	ship.load_layout()
	ship.rebuild()
	check(ship.layout.size() == 1 and ship.spots().size() == 1, "simpan/muat denah")
	DirAccess.remove_absolute("user://layout_v2.json")
	ship.load_layout()
	ship.rebuild()
	main.set_course(11)
	main._on_spot("EVA Locker")
	check(gs.data.eva and gs.data.planet == 11, "tujuan dan EVA")
	main.queue_free()
	await process_frame
	var p: Node = load("res://scenes/Planet.tscn").instantiate()
	root.add_child(p)
	await process_frame
	# cari petak di sekitar pod sampai ada tiga kristal
	for i in range(0, 12):
		p.streamer.update(p.LANDER + Vector2(i * 400, 0), Vector2(1600, 900), true)
		if _crystals(p).size() >= 3:
			break
	var spots: Array = _crystals(p)
	check(spots.size() >= 3, "kristal tersedia")
	for i in 3:
		spots[i].used.emit()
	check(gs.data.crystal == 3 and gs.data.energy == 85.0, "tambang")
	check(gs.craft_cell() and gs.data.cell == 1 and gs.data.crystal == 0, "rakit")
	gs.load_game()
	check(int(gs.data.cell) == 1 and gs.data.mined.size() == 3, "simpan/muat")
	gs.new_day()
	check(gs.data.energy == 100.0 and gs.data.mined.is_empty(), "hari baru")
	for f in ["user://save.json", "user://crew.json", "user://layout_v2.json"]:
		DirAccess.remove_absolute(f)
	print("HASIL gagal=", fails)
	quit(1 if fails else 0)
