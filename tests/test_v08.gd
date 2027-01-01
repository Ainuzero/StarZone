extends SceneTree
## godot --headless --path . -s tests/test_v08.gd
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
	var u: GDScript = load("res://scripts/space/universe.gd")
	check(u.children([]).size() == 5, "5 supergugus")
	var path := []
	for level in range(1, 4):
		path.append(0)
		var n: int = u.children(path).size()
		check(n >= u.RANGES[level][0] and n <= u.RANGES[level][1], "jumlah tingkat %d: %d" % [level, n])
		check(u.children(path) == u.children(path), "semesta tetap")
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var ship: Node = main.get_node("ShipInterior")
	var editor: Node = main.get_children().filter(func(n): return n.has_method("magnet"))[0]
	editor.enter()
	ship.layout = [["deploy", 800, 500]]
	ship.rebuild()
	editor._select(0)
	editor.move_to(Vector2(905, 517))
	check(int(ship.layout[0][1]) % 16 == 0 and int(ship.layout[0][2]) % 16 == 0, "magnet grid")
	ship.layout.append(["deploy", 1100, 520])
	ship.rebuild()
	editor._select(1)
	editor.move_to(Vector2(1100, ship.layout[0][2] + 7.0))
	check(ship.layout[1][2] == ship.layout[0][2], "magnet sejajar")
	editor.rotate_selected()
	check(ship.layout[1].size() == 4 or ship.layout[1][0] != "deploy", "putar")
	editor.leave()
	var count: int = ship.layout.size()
	ship.load_layout()
	ship.rebuild()
	check(ship.layout.size() == count, "simpan/muat balik")
	main.show_scan()
	await process_frame
	var map: Node = main.get_children().filter(func(n): return n.has_method("open") and n.has_signal("travel"))[0]
	for to in [[], [1], [1, 2], [1, 2, 3]]:
		map.open(to)
		map._pick(map.items[0])
		await process_frame
	for i in 3:
		map._act()
		if i == 0:
			check(map._confirm, "konfirmasi dulu")
			break
	map._act()
	await process_frame
	var flight: Node = main.get_children().filter(func(n): return n.has_method("skip"))[0]
	for i in 200:  # jalankan seluruh sinematik
		if is_instance_valid(flight) and not flight._done:
			flight._process(0.2)
	await process_frame
	check(int(gs.data.planet) > 0 and u.current() == [1, 2, 3], "tiba di tujuan")
	main.queue_free()
	await process_frame
	var p: Node = load("res://scenes/Planet.tscn").instantiate()
	root.add_child(p)
	await process_frame
	check(p.planet.name == gs.data.planet_name, "nama planet")
	p.queue_free()
	for f in ["user://save.json", "user://crew.json", "user://layout_v3.json"]:
		DirAccess.remove_absolute(f)
	print("HASIL gagal=", fails)
	quit(1 if fails else 0)
