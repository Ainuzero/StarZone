extends SceneTree
## godot --headless --path . -s tests/test_npc.gd
var fails := 0
func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		printerr("GAGAL: ", what)

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var species := {}
	for i in 300:
		var a := NpcGenerator.generate(i)
		species[a.species] = true
		check(a == NpcGenerator.generate(i), "tidak deterministik %d" % i)
		check(a.age >= 21, "usia %d" % i)
		for p in a.parts:
			check(NpcGenerator.catalog().items[p[0]].layers.any(func(l): return l.has(a.sex)), "lapisan %s %s" % [p[0], a.sex])
		if i < 40:
			var img := NpcGenerator.build_sheet(a).get_image()
			for row in 4:
				for col in 9:
					check(not img.get_region(Rect2i(col * 64, row * 64, 64, 64)).is_invisible(), "frame kosong %d %d %d" % [i, row, col])
	check(species.size() == 4, "spesies")
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	var path := "user://crew.json"
	DirAccess.remove_absolute(path)
	root.add_child(main)
	await process_frame
	var crew: Node = main.get_children().filter(func(n): return n.has_method("recruit"))[0]
	for i in 4:
		crew.call_visitor()
		check(crew.recruit(), "rekrut %d" % i)
	crew.call_visitor()
	check(not is_instance_valid(crew.visitor), "batas kru")
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	check(saved.crew.size() == 4 and int(saved.next_seed) == 1005, "simpan")
	var n: Npc = main.get_node("ShipInterior").get_children().filter(func(c): return c is Npc)[0]
	crew.talk(n)
	crew.talk(n)
	check(int(n.data.bond) == 1, "keakraban sekali per hari")
	crew.next_day()
	crew.talk(n)
	check(int(n.data.bond) == 2, "keakraban hari baru")
	main.queue_free()
	await process_frame
	var again: Node = load("res://scenes/Main.tscn").instantiate()
	root.add_child(again)
	await process_frame
	check(again.get_node("ShipInterior").get_children().filter(func(c): return c is Npc).size() == 4, "muat kru")
	DirAccess.remove_absolute(path)
	print("HASIL gagal=", fails)
	quit(1 if fails else 0)
