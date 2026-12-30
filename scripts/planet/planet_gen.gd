extends RefCounted
## Planet deterministik dari seed.
const BIOMES := ["hutan", "gurun", "es"]
const A := ["Aethel", "Kharos", "Nereia", "Valkyra", "Orun", "Seraph", "Talos", "Ilmar"]
const B := ["Prime", "II", "IV", "VII", "Minor", "Nova"]

static func make(planet_seed: int) -> Dictionary:
	var r := RandomNumberGenerator.new()
	r.seed = planet_seed
	return {"seed": planet_seed, "name": "%s %s" % [A[planet_seed % A.size()], B[r.randi() % B.size()]],
		"biome": BIOMES[planet_seed % 3]}
