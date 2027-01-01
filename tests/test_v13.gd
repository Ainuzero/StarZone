extends SceneTree
## godot --headless --path . -s tests/test_v13.gd
var fails := 0
func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		printerr("GAGAL: ", what)

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	var D: GDScript = load("res://scripts/planet/planet_data.gd")
	for name in ["tambang", "rel_gerobak", "dermaga", "perahu", "peti", "riak", "ikan", "capung"]:
		check(ResourceLoader.exists("res://assets/env/extra/%s.png" % name), "gambar " + name)
	for biome in ["hutan", "gurun", "es"]:
		var d: Object = D.new(5, 42, biome)
		check(d.road.size() > 100, "jalan kuno " + biome)
		check(d.ruins().size() == 8, "reruntuhan tetap 8 " + biome)
		var near: Vector2i = d.origin / D.CHUNK
		var cells := 0
		for y in range(near.y - 3, near.y + 4):
			for x in range(near.x - 3, near.x + 4):
				cells += d.chunk(x, y).roads.size() / 2
		check(cells > 20, "sel jalan %s: %d" % [biome, cells])
		for p in d.road:
			if d.on_road(p.x, p.y) and not D.passable(d.tile(p.x, p.y)):
				check(false, "jalan di air " + biome)
				break
	var found := {}
	var h: Object = D.new(5, 42, "hutan")
	for y in range(-40, 40):
		for x in range(0, 256, 2):
			for prop in h.chunk(x, y).props:
				found[prop.name] = true
	check(found.has("dermaga") and found.has("perahu"), "dermaga muncul")
	check(found.has("tambang") and found.has("rel_gerobak"), "tambang muncul")
	print("HASIL gagal=", fails)
	quit(1 if fails else 0)
