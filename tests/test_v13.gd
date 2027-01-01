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
	var gs: Node = root.get_node("GameState")
	for f in ["user://save.json", "user://crew.json", "user://layout_v3.json"]:
		DirAccess.remove_absolute(f)
	gs.load_game()
	var D: GDScript = load("res://scripts/planet/planet_data.gd")
	# Benda baru dari lembar sumber: sulur, dermaga, rel, perahu, tangga, gua.
	var props: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/env/pack/props.json"))
	for n in ["sulur", "dermaga", "rel", "perahu", "tangga", "gua"]:
		check(ResourceLoader.exists("res://assets/env/pack/%s.png" % n), "aset " + n)
		check(props.has(n), "daftar " + n)
	check(ResourceLoader.exists("res://assets/shaders/water.gdshader"), "shader air")
	for biome in ["hutan", "gurun", "es"]:
		var a: Object = D.new(5, 42, biome)
		var b: Object = D.new(5, 42, biome)
		var ca: Array = a.caves()
		check(ca == b.caves(), "gua deterministik " + biome)
		check(ca.size() <= 2, "jumlah gua %s: %d" % [biome, ca.size()])
		for p in ca:
			check(a.tile(p.x, p.y) == D.TEBING, "gua di tebing " + biome)
			check(D.passable(a.tile(p.x, p.y + 1)), "kaki gua bisa dicapai " + biome)
	# Satu sungai di hutan masih punya perahu/sulur/dermaga di aturan sebaran.
	for t in [D.AIR, D.PANTAI, D.RIMBA, D.TINGGI]:
		var rule_names: Array = []
		for rule in D.SCATTER["hutan"].get(t, []):
			rule_names.append_array(rule[2])
		if t == D.AIR: check("perahu" in rule_names, "perahu di air")
		if t == D.PANTAI: check("dermaga" in rule_names, "dermaga di pantai")
		if t == D.RIMBA: check("sulur" in rule_names, "sulur di rimba")
		if t == D.TINGGI: check("rel" in rule_names, "rel di dataran tinggi")
	# Satu gunung di atlas jembatan sudah memakai papan kayu asli (bukan warna rata).
	var img: Image = load("res://assets/env/pack/terrain_hutan.png").get_image()
	check(img != null and img.get_pixel(10, 20) != img.get_pixel(10, 10) or img.get_pixel(16, 16) != img.get_pixel(2, 2), "papan jembatan bertekstur")
	# Muat permukaan planet: gua terpasang tanpa error.
	gs.data.planet = 1203
	var p: Node = load("res://scenes/Planet.tscn").instantiate()
	var landed := [false]
	p.pod_landing_finished.connect(func(): landed[0] = true)
	root.add_child(p)
	for i in 400:
		await process_frame
		if landed[0]:
			break
	check(landed[0], "pendaratan selesai")
	check(p.caves.size() == p.data.caves().size(), "gua terpasang: %d" % p.caves.size())
	var before: int = int(gs.data.crystal)
	if p.caves.size() > 0:
		p.explore_cave(0)
		check(int(gs.data.crystal) == before + 3, "hadiah gua")
		p.explore_cave(0)
		check(int(gs.data.crystal) == before + 3, "gua hanya sekali")
	p.queue_free()
	for f in ["user://save.json", "user://crew.json", "user://layout_v3.json"]:
		DirAccess.remove_absolute(f)
	print("HASIL gagal=", fails)
	quit(1 if fails else 0)
