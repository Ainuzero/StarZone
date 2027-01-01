extends SceneTree
## godot --headless --path . -s tests/test_v14.gd
var fails := 0
func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		printerr("GAGAL: ", what)

func _init() -> void:
	_run.call_deferred()

## Jalan kaki petak demi petak dari pod: pusat tiap pemukiman harus bisa dicapai.
func reachable(d: Object, D: GDScript, goal: Vector2i) -> bool:
	var seen := {d.origin: true}
	var queue: Array[Vector2i] = [d.origin]
	var head := 0
	while head < queue.size() and head < 200000:
		var p: Vector2i = queue[head]
		head += 1
		if absi(p.x - goal.x) <= 2 and absi(p.y - goal.y) <= 2:
			return true
		for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = p + o
			if not seen.has(n) and (n - d.origin).length() < 260.0 and D.passable(d.tile(n.x, n.y)):
				seen[n] = true
				queue.append(n)
	return false

func _run() -> void:
	var gs: Node = root.get_node("GameState")
	for f in ["user://save.json", "user://crew.json", "user://layout_v3.json"]:
		DirAccess.remove_absolute(f)
	gs.load_game()
	var D: GDScript = load("res://scripts/planet/planet_data.gd")
	var L: GDScript = load("res://scripts/planet/settlement_layout.gd")
	for type in L.HALF:
		for item in L.items(type, L.HALF[type]):
			check(ResourceLoader.exists("res://assets/env/kota/%s.png" % item[0]), "gambar " + item[0])
	for biome in ["hutan", "gurun", "es"]:
		for id in [1, 42, 1200]:
			var d: Object = D.new(5, id, biome)
			check(d.settlements.size() == 3, "tiga pemukiman %s %d" % [biome, id])
			check(d.settlements == D.new(5, id, biome).settlements, "lokasi tetap")
			for i in d.settlements.size():
				var s: Dictionary = d.settlements[i]
				var offset: Vector2 = d.offset(s.center)
				for j in i:
					var gap: Vector2 = (offset - d.offset(d.settlements[j].center)).abs() - Vector2(s.half + d.settlements[j].half)
					check(maxf(gap.x, gap.y) > 0.0, "tidak bertumpuk %s %d" % [biome, id])
				var goal: Vector2i = d.origin + Vector2i(offset)
				check(reachable(d, D, goal), "bisa dicapai dari pod: %s %d %s" % [biome, id, s.type])
		check(D.new(5, 42, biome).settlements[0].center != D.new(5, 43, biome).settlements[0].center, "acak per planet")

	var M: GDScript = load("res://scripts/planet/modular.gd")
	for n in M.PIECES:
		check(M.texture(n).get_width() > 8, "potongan " + n)
	gs.data.planet = 1200
	var p: Node = load("res://scenes/Planet.tscn").instantiate()
	root.add_child(p)
	for i in 5:
		await process_frame
	for i in p.data.settlements.size():
		var s: Dictionary = p.data.settlements[i]
		p.player.position = p.town_position(i)
		for f in 40:
			await process_frame
		check(p.towns.has(i), "muncul " + s.type)
		var town: Node = p.towns[i]
		var want: int = L.people(s.type, s.half).size()
		check(town.people.size() == want, "warga %s: %d/%d" % [s.type, town.people.size(), want])
		var stuck := 0
		for n in town.people:
			if not p.is_walkable(n.position + Vector2(0, 14)):
				stuck += 1
				printerr("  terjepit di ", s.type, " ", (n.position - town.center) / 32.0)
		check(stuck == 0, "warga tidak terjepit " + s.type)
		check(p.is_walkable(p.town_position(i)), "alun-alun bisa diinjak " + s.type)
		town.people[0].interact(p.player)
		check(p.dialog.is_open(), "warga bisa diajak bicara")
		p.dialog._choose(Callable())
	check(p.towns.size() <= 2, "pemukiman jauh dibuang")
	p.target = -1
	p.open_directions()
	check(p.dialog.is_open(), "menu arah")
	p.queue_free()
	for f in ["user://save.json", "user://crew.json", "user://layout_v3.json"]:
		DirAccess.remove_absolute(f)
	print("HASIL gagal=", fails)
	quit(1 if fails else 0)
