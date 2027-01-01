extends RefCounted
## Data planet deterministik: noise 3D pada arah bola, jadi tersambung 360 derajat tanpa garis sambung.
## Peta jalan memakai bujur (x, berulang) dan lintang (y, dibatasi tudung es di kutub).
const TILE := 32
const CHUNK := 16
const W := 4096   # ubin keliling khatulistiwa (256 petak)
const H := 2048   # ubin kutub ke kutub
const LIMIT := 870  # batas lintang yang bisa dijalani (+/- ubin)
const LAUT_DALAM := 0
const AIR := 1
const PANTAI := 2
const TANAH := 3
const SUBUR := 4
const TINGGI := 5
const TEBING := 6
const RIMBA := 7
const JEMBATAN := 8
const TYPES := 9
## sea: batas laut. colors: warna per jenis ubin. names: nama sub-bioma.
const PRESET := {
	"hutan": {"sea": -0.08, "names": ["Laut Dalam", "Sungai & Danau", "Pantai Kristal", "Padang Rumput", "Hutan Kabut", "Dataran Tinggi", "Tebing Batu", "Rimba Lebat", "Jembatan"]},
	"gurun": {"sea": -0.34, "names": ["Jurang Garam", "Oasis", "Dataran Garam", "Gurun Pasir", "Semak Kering", "Bukit Merah", "Tebing Merah", "Sabana", "Jembatan"]},
	"es": {"sea": -0.16, "names": ["Laut Beku", "Sungai Lelehan", "Es Tipis", "Hamparan Salju", "Rimba Beku", "Punggung Es", "Tebing Es", "Hutan Salju", "Jembatan"]},
}

var seed: int
var biome: String
var origin := Vector2i.ZERO  ## ubin tempat pod mendarat
var _height := FastNoiseLite.new()
var _wet := FastNoiseLite.new()
var _river := FastNoiseLite.new()
var _colors: Array

static func seed_for(system_seed: int, planet_id: int) -> int:
	return hash("%d:%d" % [system_seed, planet_id]) & 0x7fffffff

func _init(system_seed: int, planet_id: int, biome_name: String) -> void:
	seed = seed_for(system_seed, planet_id)
	biome = biome_name if PRESET.has(biome_name) else "hutan"
	for n in [[_height, 0, 1.0 / 190.0, 5], [_wet, 77, 1.0 / 110.0, 3], [_river, 191, 1.0 / 150.0, 2]]:
		n[0].seed = seed + n[1]
		n[0].noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		n[0].frequency = n[2]
		n[0].fractal_octaves = n[3]
	_colors = JSON.parse_string(FileAccess.get_file_as_string("res://assets/env/pack/colors.json"))[biome]
	for tx in range(0, W, 24):
		var e := elevation(tx, 0)
		if e > PRESET[biome].sea + 0.14 and e < 0.3:
			origin = Vector2i(tx, 0)
			break

## Arah pada bola satuan untuk sebuah ubin.
static func direction(tx: float, ty: float) -> Vector3:
	var lon := tx / W * TAU
	var lat := clampf(ty / H * PI, -PI * 0.5, PI * 0.5)
	return Vector3(cos(lat) * cos(lon), sin(lat), cos(lat) * sin(lon))

func elevation(tx: float, ty: float) -> float:
	return _height.get_noise_3dv(direction(tx, ty) * (W / TAU))

func tile(tx: int, ty: int) -> int:
	tx = posmod(tx, W)
	if absi(ty) > LIMIT:
		return TEBING
	# Landasan pod selalu tanah datar.
	var dx := posmod(tx - origin.x + W / 2, W) - W / 2
	if dx * dx + (ty - origin.y) * (ty - origin.y) < 100:
		return TANAH
	var p := direction(tx, ty) * (W / TAU)
	var e := _height.get_noise_3dv(p)
	var sea: float = PRESET[biome].sea
	if e < sea - 0.14: return LAUT_DALAM
	if e < sea: return AIR
	if e < sea + 0.035: return PANTAI
	if e > 0.46: return TEBING
	if e > 0.28: return TINGGI
	var wet := _wet.get_noise_3dv(p)
	# Sungai mengikuti garis nol noise; jembatan papan melintang tiap 28 ubin.
	if biome != "gurun" and e < 0.22 and absf(_river.get_noise_3dv(p)) < 0.022:
		return JEMBATAN if posmod(tx, 28) < 3 or posmod(ty, 28) < 3 else AIR
	if wet > 0.34: return RIMBA
	return SUBUR if wet > 0.12 else TANAH

static func passable(t: int) -> bool:
	return t != LAUT_DALAM and t != AIR and t != TEBING

func color(t: int) -> Color:
	return Color(_colors[t])

func area_name(tx: int, ty: int) -> String:
	return PRESET[biome].names[tile(tx, ty)]

## Benda per jenis ubin: [peluang, jenis, [nama aset]]. Jenis "decal" tidak menghalangi dan di bawah kaki.
const SCATTER := {
	"hutan": {
		SUBUR: [[0.34, "deco", ["cemara", "@0", "@1", "@2", "cemara"]], [0.14, "deco", ["semak_1", "gelagah"]], [0.16, "plant", []]],
		RIMBA: [[0.24, "deco", ["pohon_raksasa", "palem"]], [0.26, "deco", ["semak_rimba", "tunggul"]], [0.3, "decal", ["pakis", "pakis_2", "jamur", "serasah", "genangan"]]],
		TANAH: [[0.12, "plant", []], [0.08, "rock", ["batu_1", "batu_2", "batu_3"]], [0.05, "crystal", []], [0.05, "deco", ["kayu", "papan", "batu_tumpuk"]], [0.01, "deco", ["peti"]]],
		TINGGI: [[0.3, "rock", ["batu_1", "batu_2", "batu_tumpuk"]], [0.15, "crystal", []], [0.12, "deco", ["cemara"]]],
		PANTAI: [[0.2, "crystal", []], [0.15, "decal", ["teratai", "kerikil"]]],
	},
	"gurun": {
		SUBUR: [[0.2, "deco", ["pohon_mati", "kaktus", "kaktus_2", "@0"]], [0.18, "plant", []], [0.2, "decal", ["tulang", "retak"]]],
		RIMBA: [[0.2, "deco", ["@0", "@1", "kaktus"]], [0.25, "plant", []], [0.02, "deco", ["oasis"]]],
		TANAH: [[0.1, "deco", ["kaktus", "kaktus_2", "kaktus_bulat"]], [0.07, "rock", ["batu_gurun"]], [0.05, "crystal", []], [0.14, "decal", ["kerikil", "retak", "tulang"]], [0.012, "deco", ["pilar", "pilar_roboh"]]],
		TINGGI: [[0.3, "rock", ["batu_gurun", "batu_gurun_2"]], [0.16, "crystal", []]],
		PANTAI: [[0.18, "crystal", []], [0.1, "decal", ["retak", "tulang"]]],
	},
	"es": {
		SUBUR: [[0.4, "deco", ["cemara_salju", "@0", "@1"]], [0.14, "plant", []]],
		RIMBA: [[0.5, "deco", ["cemara_salju", "cemara_salju", "@2"]], [0.1, "deco", ["kayu"]]],
		TANAH: [[0.1, "plant", []], [0.07, "rock", []], [0.05, "crystal", []], [0.06, "deco", ["cemara_salju"]], [0.1, "decal", ["kerikil"]]],
		TINGGI: [[0.28, "rock", []], [0.2, "crystal", []]],
		PANTAI: [[0.28, "crystal", []]],
	},
}
const GRASSY := [TANAH, SUBUR, RIMBA]

## Isi satu petak; selalu sama untuk planet dan petak yang sama.
## tiles = jenis ubin; edges = lapisan tepi (-1 = tidak ada), dikodekan baris * 16 + tetangga.
func chunk(cx: int, cy: int) -> Dictionary:
	cx = posmod(cx, W / CHUNK)
	var wide := CHUNK + 2
	var all := PackedByteArray()
	all.resize(wide * wide)
	for y in wide:
		for x in wide:
			all[y * wide + x] = tile(cx * CHUNK + x - 1, cy * CHUNK + y - 1)
	var tiles := PackedByteArray()
	tiles.resize(CHUNK * CHUNK)
	var edges := PackedInt32Array()
	edges.resize(CHUNK * CHUNK)
	for y in CHUNK:
		for x in CHUNK:
			var i := (y + 1) * wide + x + 1
			var t := all[i]
			tiles[y * CHUNK + x] = t
			var near := [all[i - wide], all[i + 1], all[i + wide], all[i - 1]]  # atas, kanan, bawah, kiri
			var mask := 0
			for bit in 4:
				var n: int = near[bit]
				if (t == AIR and n != AIR and n != LAUT_DALAM and n != JEMBATAN) or (t == TEBING and n != TEBING) or (t == PANTAI and n in GRASSY):
					mask |= 1 << bit
			var row := 0 if t == AIR else (1 if t == TEBING else 2)
			edges[y * CHUNK + x] = row * 16 + mask if mask else -1
	var r := RandomNumberGenerator.new()
	r.seed = hash("%d:%d:%d" % [seed, cx, cy])
	var props := []
	var used: Array[Vector2i] = []
	for i in 22:
		var at := Vector2i(r.randi_range(0, CHUNK - 1), r.randi_range(1, CHUNK - 1))
		var roll := r.randf()
		var variant := r.randi()
		var t := tiles[at.y * CHUNK + at.x]
		var dx := posmod(cx * CHUNK + at.x - origin.x + W / 2, W) - W / 2
		if used.any(func(u): return (u - at).length_squared() < 6) or Vector2(dx, cy * CHUNK + at.y - origin.y).length() < 7.0:
			continue
		for rule in SCATTER[biome].get(int(t), []):
			roll -= rule[0]
			if roll < 0.0:
				var names: Array = rule[2]
				used.append(at)
				props.append({"id": "%d:%d:%d" % [cx, cy, i], "kind": rule[1], "at": at,
					"name": names[variant % names.size()] if names else ""})
				break
	return {"tiles": tiles, "edges": edges, "props": props}

## Delapan reruntuhan di daratan sekitar lokasi pendaratan (ubin).
func ruins() -> Array[Vector2i]:
	var r := RandomNumberGenerator.new()
	r.seed = seed + 5
	var out: Array[Vector2i] = []
	for attempt in 600:
		if out.size() >= 8:
			break
		var p := origin + Vector2i(Vector2.from_angle(r.randf() * TAU) * r.randf_range(30.0, 90.0 + 45.0 * out.size()))
		if passable(tile(p.x, p.y)):
			out.append(Vector2i(posmod(p.x, W), p.y))
	return out
