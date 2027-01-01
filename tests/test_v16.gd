extends SceneTree
## godot --headless --path . -s tests/test_v16.gd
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
	var crown: GDScript = load("res://scripts/planet/crown.gd")
	var path := "res://assets/env/pack/bakau.png"
	check(crown.fixed(path).get_height() >= (load(path) as Texture2D).get_image().get_used_rect().size.y, "tajuk bakau")
	gs.data.planet = 1200
	var p: Node = load("res://scenes/Planet.tscn").instantiate()
	root.add_child(p)
	for i in 5:
		await process_frame
	var total := 0
	for i in p.data.settlements.size():
		p.player.position = p.town_position(i)
		for f in 40:
			await process_frame
		var town: Node = p.towns[i]
		for h in town.houses.filter(func(x): return not x.has_method("blocked")):  # akademi, istana
			total += 1
			for y in range(16, -56, -4):  # dari luar, lewat pintu, sampai dalam
				if not p.is_walkable(h.at + Vector2(0, y)):
					check(false, "jalur pintu %s y=%d" % [h.art, y])
					break
			check(not p.is_walkable(h.at + Vector2(-50, -4)), "dinding depan " + h.art)
		total += town.houses.filter(func(x): return x.has_method("blocked")).size()
	check(total >= 10, "jumlah rumah %d" % total)
	p.queue_free()
	for f in ["user://save.json", "user://crew.json", "user://layout_v3.json"]:
		DirAccess.remove_absolute(f)
	print("HASIL gagal=", fails)
	quit(1 if fails else 0)
