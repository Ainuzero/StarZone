extends RefCounted
## Semesta acak tapi tetap: supergugus > gugus galaksi > bintang > planet. Benih disimpan di save.
const BIOMES := ["hutan", "gurun", "es"]
const RANGES := [[5, 5], [15, 30], [10, 25], [3, 7]]
const SUPER := ["Super Gugus Virgo", "Super Gugus Hydra", "Super Gugus Perseus", "Super Gugus Coma", "Super Gugus Shapley"]
const HOME_NAMES := ["Super Gugus Virgo", "Bima Sakti", "Matahari"]
const SYL := ["ae", "ka", "ro", "ne", "va", "lo", "ri", "se", "ta", "mu", "xi", "or", "an", "el", "dra", "zen", "phi", "nu"]
const ROMAN := ["I", "II", "III", "IV", "V", "VI", "VII"]

static func world_seed() -> int:
	if int(GameState.data.get("useed", 0)) == 0:
		GameState.data["useed"] = randi_range(1, 999999)
		GameState.save_game()
	return int(GameState.data.useed)

static func current() -> Array:
	var loc: Array = GameState.data.get("loc", [0, 0, 0])
	return loc.map(func(v): return int(v))

static func _rng(key: String) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = hash("%d/%s" % [world_seed(), key])
	return r

static func _name(r: RandomNumberGenerator) -> String:
	var s := ""
	for i in r.randi_range(2, 3):
		s += SYL[r.randi() % SYL.size()]
	return s.capitalize()

static func _key(path: Array) -> String:
	return ",".join(path.map(func(v): return str(int(v))))

## Isi dari satu tingkat. path [] = semua supergugus, [a,b,c] = planet di bintang c.
static func children(path: Array) -> Array:
	var level := path.size()
	var r := _rng(_key(path))
	var count := r.randi_range(RANGES[level][0], RANGES[level][1])
	var out := []
	var parent := title(path)
	for i in count:
		var child := path.duplicate()
		child.append(i)
		var c := _rng("n" + _key(child))
		var item := {"path": child, "seed": int(c.randi() % 900000) + 100, "name": "", "biome": ""}
		var home: bool = i == 0 and path.all(func(v): return int(v) == 0)
		match level:
			0: item.name = SUPER[i]
			1: item.name = HOME_NAMES[1] if home else "Gugus " + _name(c)
			2: item.name = HOME_NAMES[2] if home else _name(c) + "-%d" % c.randi_range(2, 99)
			3:
				item.name = "%s %s" % [parent, ROMAN[i]]
				item.biome = BIOMES[item.seed % 3]
		out.append(item)
	return out

static func title(path: Array) -> String:
	if path.is_empty():
		return "Semesta"
	return children(path.slice(0, path.size() - 1))[int(path[-1])].name
