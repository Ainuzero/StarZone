extends SceneTree
## godot --headless --path . -s tests/test_game.gd
var fails := 0
func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		printerr("GAGAL: ", what)

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var gs: Node = root.get_node("GameState")
	for f in ["user://save.json", "user://crew.json"]:
		DirAccess.remove_absolute(f)
	gs.load_game()
	var gen: GDScript = load("res://scripts/planet/planet_gen.gd")
	check(gen.make(11) == gen.make(11), "planet deterministik")
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var ship: Node = main.get_node("ShipInterior")
	for s in ship.SPOTS:
		var near := false
		for x in range(-56, 57, 8):
			for y in range(-56, 57, 8):
				near = near or (Vector2(x, y).length() <= 56 and ship.is_walkable(s[1] + Vector2(x, y + 14)))
		check(near, "spot terjangkau " + s[2])
	main.set_course(11)
	main._on_spot("EVA Locker")
	check(gs.data.eva and gs.data.planet == 11, "tujuan dan EVA")
	main.queue_free()
	await process_frame
	var p: Node = load("res://scenes/Planet.tscn").instantiate()
	root.add_child(p)
	await process_frame
	var spots: Array = p.world.get_children().filter(func(n): return n is ShipInteractable and n.display_name == "crystal")
	check(spots.size() == 14, "jumlah kristal")
	for i in 3:
		spots[i].used.emit()
	check(gs.data.crystal == 3 and gs.data.energy == 85.0, "tambang")
	check(gs.craft_cell() and gs.data.cell == 1 and gs.data.crystal == 0, "rakit")
	gs.load_game()
	check(int(gs.data.cell) == 1 and gs.data.mined.size() == 3, "simpan/muat")
	gs.new_day()
	check(gs.data.energy == 100.0 and gs.data.mined.is_empty(), "hari baru")
	for f in ["user://save.json", "user://crew.json"]:
		DirAccess.remove_absolute(f)
	print("HASIL gagal=", fails)
	quit(1 if fails else 0)
