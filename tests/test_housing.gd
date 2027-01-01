extends SceneTree
## godot --headless --path . -s tests/test_housing.gd
var fails := 0
func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		printerr("GAGAL: ", what)

func _init() -> void:
	_run.call_deferred()

## Bisa berjalan kaki dari `from` ke dekat `to` (titik kaki).
func reach(h: Node, from: Vector2, to: Vector2) -> bool:
	var seen := {Vector2i.ZERO: true}
	var queue: Array[Vector2i] = [Vector2i.ZERO]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_back()
		if (from + Vector2(c) * 4.0).distance_to(to) <= 18.0:
			return true
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var q: Vector2i = c + d
			var at: Vector2 = from + Vector2(q) * 4.0
			if not seen.has(q) and absf(at.x - h.at.x) < 160 and absf(at.y - h.at.y) < 180 and not h.blocked(at):
				seen[q] = true
				queue.append(q)
	return false

func _run() -> void:
	for f in ["user://save.json", "user://crew.json", "user://layout_v3.json"]:
		DirAccess.remove_absolute(f)
	var gs: Node = root.get_node("GameState")
	gs.load_game()
	gs.data.planet = 1200
	var p: Node = load("res://scenes/Planet.tscn").instantiate()
	root.add_child(p)
	for i in 5:
		await process_frame
	var tested := {}
	for i in p.data.settlements.size():
		p.player.position = p.town_position(i)
		for f in 40:
			await process_frame
		for h in p.towns[i].houses.filter(func(x): return x.has_method("blocked")):
			check(p.is_walkable(h.at + Vector2(0, 14)), "depan pintu %s bebas" % h.key)
			check(not p.is_walkable(h.at + Vector2(0, -20)), "tembus dinding " + h.key)
			if tested.has(h.key):
				continue
			tested[h.key] = true
			p.player.position = h.at
			await h.enter(p.player)
			check(h.state == h.State.INTERIOR, "masuk " + h.key)
			await create_timer(0.4).timeout
			check(h.exterior.modulate.a < 0.1, "atap tersembunyi " + h.key)
			var floors: Array = h.info.floors
			for n in floors.size():
				var start: Vector2 = p.player.position + Vector2(0, 14)
				check(not h.blocked(start), "%s lantai %d titik datang bebas" % [h.key, n])
				if floors[n].up != null:
					var up: Vector2 = h.at + Vector2(floors[n].up[0], floors[n].up[1])
					check(reach(h, start, up), "%s tangga naik lantai %d terjangkau" % [h.key, n])
					h.change_floor(1, p.player)
					check(h.floor_index == n + 1, "naik " + h.key)
			while h.floor_index > 0:
				var down: Array = h.info.floors[h.floor_index].down
				check(reach(h, p.player.position + Vector2(0, 14), h.at + Vector2(down[0], down[1])), "tangga turun " + h.key)
				h.change_floor(-1, p.player)
			check(reach(h, p.player.position + Vector2(0, 14), h.at + Vector2(0, -14)), "pintu keluar " + h.key)
			await h.leave(p.player)
			check(h.state == h.State.EXTERIOR and p.player.position.is_equal_approx(h.at), "keluar di pintu yang sama " + h.key)
			await create_timer(0.4).timeout
			check(h.exterior.modulate.a > 0.9, "atap kembali " + h.key)
	check(tested.size() >= 4, "jenis rumah teruji %d" % tested.size())
	print("jenis teruji: ", tested.keys())
	p.queue_free()
	for f in ["user://save.json", "user://crew.json", "user://layout_v3.json"]:
		DirAccess.remove_absolute(f)
	print("HASIL gagal=", fails)
	quit(1 if fails else 0)
