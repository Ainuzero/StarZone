extends Node2D

const Dialog := preload("res://scripts/ui/dialog.gd")
const Wardrobe := preload("res://scripts/ui/wardrobe.gd")
const PodBuilder := preload("res://scripts/ui/pod_builder.gd")
const PlanetGen := preload("res://scripts/planet/planet_gen.gd")
const GalaxyMap := preload("res://scripts/ui/galaxy_map.gd")
const Flight := preload("res://scripts/ui/flight.gd")

@onready var player: StarZonePlayer = $ShipInterior/Player
@onready var hud: StarZoneMobileHUD = $MobileHUD

var crew: Node
var dialog: CanvasLayer

func _ready() -> void:
	crew = preload("res://scripts/npc/crew_system.gd").new()
	crew.setup($ShipInterior)
	add_child(crew)
	dialog = Dialog.new()
	dialog.player = player
	add_child(dialog)
	$ShipInterior.spot_used.connect(_on_spot)
	var editor: CanvasLayer = preload("res://scripts/ui/ship_editor.gd").new()
	editor.ship = $ShipInterior
	editor.player = player
	editor.hidden_ui = [hud, crew]
	add_child(editor)
	hud.bind(player)
	hud.attack_pressed.connect(dialog.bag)
	if GameState.data.eva:
		player.set_eva(true)
	if GameState.data.from_planet:
		player.position = $ShipInterior.free_spot(Vector2(1666, 640))
		player.camera.snap()
		GameState.data.from_planet = false
	GameState.data.o2 = 100.0
	GameState.save_game()

func _process(_delta: float) -> void:
	hud.set_status(GameState.data.energy, GameState.data.o2, "Apollo 01 · Hari %d" % int(crew.state.day))

func _on_spot(spot: String) -> void:
	var d: Dictionary = GameState.data
	match spot:
		"Cockpit Console":
			show_scan()
		"Star Map":
			show_scan()
		"Main Hatch":
			dialog.open("Pintu Pesawat", "Pendaratan pesawat utama belum tersedia. Gunakan pad deploy.")
		"Ryu Bed":
			dialog.open("Kamar Ryu", "Tidur sampai besok?", [["Tidur", sleep]])
		"Crew Bed":
			dialog.open("Kamar Kru", "Istirahat sebentar?", [["Tidur", sleep]])
		"EVA Locker":
			d.eva = not d.eva
			player.set_eva(d.eva)
			GameState.save_game()
			dialog.open("Lemari EVA", "Baju astronot dipakai." if d.eva else "Kembali ke seragam kasual.")
		"Wardrobe":
			open_wardrobe()
		"Reactor":
			dialog.open("Reaktor", "Reaktor stabil. Tiga pendorong siap.")
		"Airlock Door":
			show_airlock()
		"Workshop":
			dialog.open("Workshop", "3 kristal = 1 sel energi. Kristalmu: %d." % int(d.crystal), [["Rakit sel energi", func():
				dialog.open("Workshop", "Sel energi jadi." if GameState.craft_cell() else "Kristal kurang.")]])
		"Hydro Rack":
			use_garden()
		"Meeting Table":
			dialog.open("Ruang Rapat", "Peta misi siap ditinjau.")
		"Deploy Pad":
			show_airlock()
		"Body-Scan Pod":
			dialog.open("Ruang Medis", "Pemindaian tubuh selesai. Kondisi stabil.")
		"Pantry":
			dialog.open("Pantry", "Makanan tersisa: %d." % int(d.food), [["Makan", func():
				dialog.open("Pantry", "Energi bertambah." if GameState.eat() else "Makanan habis.")]])

func open_wardrobe() -> void:
	var w := Wardrobe.new()
	add_child(w)
	w.saved.connect(func(config: Dictionary):
		GameState.data.look = config
		GameState.save_game()
		player.set_eva(GameState.data.eva))
	w.start(player)

func open_pod_builder() -> void:
	var b := PodBuilder.new()
	add_child(b)
	b.saved.connect(func(config: Dictionary):
		GameState.data.pod = config
		GameState.save_game())
	b.start(player)

func sleep() -> void:
	crew.next_day()
	GameState.new_day()

func show_scan() -> void:
	var map := GalaxyMap.new()
	map.player = player
	map.travel.connect(fly)
	add_child(map)

func fly(dest: Dictionary) -> void:
	var f := Flight.new()
	f.dest = dest
	f.player = player
	f.finished.connect(arrive.bind(dest))
	add_child(f)

func arrive(dest: Dictionary) -> void:
	GameState.data["loc"] = dest.path.slice(0, 3)
	GameState.data["planet_name"] = dest.name
	GameState.data.planet = dest.seed
	GameState.data.mined = []
	GameState.save_game()
	dialog.open("Auto-Pilot", "Tiba di atmosfer %s. Pakai baju EVA, lalu ke Airlock." % dest.name)

func set_course(planet_seed: int) -> void:
	GameState.data["planet_name"] = ""
	GameState.data.planet = planet_seed
	GameState.save_game()
	var p := PlanetGen.make(planet_seed)
	dialog.open("Auto-Pilot", "Tiba di orbit %s. Pakai baju EVA, lalu ke Airlock." % p.name)

func show_airlock() -> void:
	var d: Dictionary = GameState.data
	if int(d.planet) == 0:
		dialog.open("Airlock", "Belum ada tujuan. Pindai planet di Kokpit.", [["Rakit pod", open_pod_builder]])
	elif not d.eva:
		dialog.open("Airlock", "Pakai baju EVA dulu (Lemari baju EVA di Pantry).", [["Rakit pod", open_pod_builder]])
	else:
		var p := PlanetGen.make(int(d.planet))
		if str(d.get("planet_name", "")) != "":
			p.name = d.planet_name
		dialog.open("Airlock", "Turun ke %s?" % p.name, [["Mendarat", func():
			get_tree().change_scene_to_file.call_deferred("res://scenes/Planet.tscn")], ["Rakit pod", open_pod_builder]])

func use_garden() -> void:
	var d: Dictionary = GameState.data
	var today := int(crew.state.day)
	if int(d.planted_day) == 0:
		d.planted_day = today
		dialog.open("Rak Hidroponik", "Bibit ditanam. Panen besok.")
	elif today > int(d.planted_day):
		d.planted_day = 0
		d.food = int(d.food) + 3
		dialog.open("Rak Hidroponik", "Panen! Makanan +3.")
	else:
		dialog.open("Rak Hidroponik", "Tanaman masih tumbuh.")
	GameState.save_game()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE or event.keycode == KEY_BACK:
			get_viewport().set_input_as_handled()
			get_tree().quit()
