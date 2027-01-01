extends Node
## Data pemain (energi, O2, tas, tujuan planet), disimpan di user://save.json.
const PATH := "user://save.json"
const DEFAULT := {"energy": 100.0, "o2": 100.0, "food": 2, "crystal": 0, "cell": 0, "eva": false,
	"planet": 0, "planted_day": 0, "mined": [], "from_planet": false, "look": {}, "pod": {}}
var data: Dictionary = DEFAULT.duplicate(true)

func _ready() -> void:
	preload("res://scripts/ui/cozy.gd").apply()
	load_game()

func load_game() -> void:
	data = DEFAULT.duplicate(true)
	if FileAccess.file_exists(PATH):
		var s: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if s is Dictionary:
			data.merge(s, true)

func save_game() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))

func eat() -> bool:
	if int(data.food) <= 0:
		return false
	data.food = int(data.food) - 1
	data.energy = minf(100.0, float(data.energy) + 30.0)
	save_game()
	return true

func use_cell() -> bool:
	if int(data.cell) <= 0:
		return false
	data.cell = int(data.cell) - 1
	data.energy = 100.0
	save_game()
	return true

func craft_cell() -> bool:
	if int(data.crystal) < 3:
		return false
	data.crystal = int(data.crystal) - 3
	data.cell = int(data.cell) + 1
	save_game()
	return true

func new_day() -> void:
	data.energy = 100.0
	data.o2 = 100.0
	data.mined = []
	save_game()
