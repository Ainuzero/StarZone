extends SceneTree
## godot --headless --path . -s tests/test_v03.gd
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
	var look: GDScript = load("res://scripts/player/look.gd")
	for acc in ["", "kacamata", "visor", "topi", "bandana", "headphone", "syal"]:
		for style in ["asli", "kustom"]:
			var k: Dictionary = look.current()
			k.acc = acc
			k.style = style
			var img: Image = look.sheet(false, k).get_image()
			check(img.get_size() == Vector2i(576, 512), "ukuran lembar %s %s" % [style, acc])
			for row in 8:
				check(not img.get_region(Rect2i(0, row * 64, 64, 64)).is_invisible(), "frame kosong %s %s %d" % [style, acc, row])
	var pod: GDScript = load("res://scripts/pod/pod.gd")
	for slot in pod.PARTS:
		for part in pod.PARTS[slot]:
			var cfg: Dictionary = pod.current()
			cfg[slot] = part
			var built: Dictionary = pod.build(cfg)
			check(built.rect.size.x > 0 and built.node.get_child_count() >= 3, "pod %s %s" % [slot, part])
			built.node.free()
	var main: Node = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var cam: ZoomCamera = main.player.camera
	cam.set_zoom_target(0.0)
	check(is_equal_approx(cam.target_zoom, cam.min_zoom()), "batas zoom out")
	cam.set_zoom_target(99.0)
	check(is_equal_approx(cam.target_zoom, 2.25), "batas zoom in")
	check(cam.min_zoom() < cam.fit_zoom(), "kulit kapal bisa terlihat")
	main._on_spot("Wardrobe")
	await process_frame
	check(get_first_node_in_group("modal") != null, "lemari terbuka")
	var panel: Node = main.get_children().filter(func(n): return n.has_method("changed"))[0]
	panel._step("hair", ["hair_messy1", "hair_long"], 1)
	panel._save()
	await process_frame
	check(gs.data.look.style == "kustom" and gs.data.look.hair == "hair_long", "lemari tersimpan")
	main.open_pod_builder()
	await process_frame
	panel = main.get_children().filter(func(n): return n.has_method("refresh"))[0]
	panel._step("nose", pod.PARTS.nose, 1)
	panel._save()
	check(gs.data.pod.nose == "nose_kargo", "pod tersimpan")
	main.queue_free()
	await process_frame
	gs.data.planet = 11
	var p: Node = load("res://scenes/Planet.tscn").instantiate()
	root.add_child(p)
	await process_frame
	check(p.is_walkable(p.player.position + Vector2(0, 14)), "titik muncul di planet bebas")
	p.queue_free()
	for f in ["user://save.json", "user://crew.json"]:
		DirAccess.remove_absolute(f)
	print("HASIL gagal=", fails)
	quit(1 if fails else 0)
