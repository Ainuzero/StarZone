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
## sea: batas laut. colors: warna per jenis ubin. names: nama sub-bioma.
const PRESET := {
	"hutan": {"sea": -0.08, "names": ["Laut Dalam", "Danau Purba", "Pantai Kristal", "Padang Rumput", "Hutan Kabut", "Dataran Tinggi", "Tebing Batu"],
		"colors": ["#1d4a73", "#2f7ea8", "#d8c790", "#4f8a52", "#2f6b42", "#86875f", "#6b6660"]},
	"gurun": {"sea": -0.34, "names": ["Jurang Garam", "Oasis", "Dataran Garam", "Gurun Pasir", "Semak Kering", "Bukit Merah", "Tebing Merah"],
		"colors": ["#2b6f7d", "#3f9a9a", "#e8d9b0", "#cc9255", "#a98f4e", "#a8603c", "#7d3f2e"]},
	"es": {"sea": -0.16, "names": ["Laut Beku", "Air Lelehan", "Es Tipis", "Hamparan Salju", "Rimba Beku", "Punggung Es", "Tebing Es"],
		"colors": ["#24406e", "#4d7fb0", "#cfe6f2", "#e9f2fa", "#a9d0d8", "#b4bfd8", "#7d8db4"]},
}

var seed: int
var biome: String
var origin := Vector2i.ZERO  ## ubin tempat pod mendarat
var _height := FastNoiseLite.new()
var _wet := FastNoiseLite.new()

static func seed_for(system_seed: int, planet_id: int) -> int:
	return hash("%d:%d" % [system_seed, planet_id]) & 0x7fffffff

func _init(system_seed: int, planet_id: int, biome_name: String) -> void:
	seed = seed_for(system_seed, planet_id)
	biome = biome_name if PRESET.has(biome_name) else "hutan"
	for n in [[_height, 0, 1.0 / 190.0, 5], [_wet, 77, 1.0 / 110.0, 3]]:
		n[0].seed = seed + n[1]
		n[0].noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		n[0].frequency = n[2]
		n[0].fractal_octaves = n[3]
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
	return SUBUR if _wet.get_noise_3dv(p) > 0.14 else TANAH

static func passable(t: int) -> bool:
	return t != LAUT_DALAM and t != AIR and t != TEBING

func color(t: int) -> Color:
	return Color(PRESET[biome].colors[t])

func area_name(tx: int, ty: int) -> String:
	return PRESET[biome].names[tile(tx, ty)]

## Isi satu petak; selalu sama untuk planet dan petak yang sama.
func chunk(cx: int, cy: int) -> Dictionary:
	cx = posmod(cx, W / CHUNK)
	var tiles := PackedByteArray()
	tiles.resize(CHUNK * CHUNK)
	for y in CHUNK:
		for x in CHUNK:
			tiles[y * CHUNK + x] = tile(cx * CHUNK + x, cy * CHUNK + y)
	var r := RandomNumberGenerator.new()
	r.seed = hash("%d:%d:%d" % [seed, cx, cy])
	var props := []
	var used: Array[Vector2i] = []
	for i in 14:
		var at := Vector2i(r.randi_range(0, CHUNK - 1), r.randi_range(1, CHUNK - 1))
		var roll := r.randf()
		var variant := r.randi() % 4
		var t := tiles[at.y * CHUNK + at.x]
		if not passable(t) or used.any(func(u): return (u - at).length_squared() < 5):
			continue
		var dx := posmod(cx * CHUNK + at.x - origin.x + W / 2, W) - W / 2
		if Vector2(dx, cy * CHUNK + at.y - origin.y).length() < 7.0:
			continue
		var kind := ""
		match t:
			SUBUR: kind = "deco" if roll < 0.55 else ("plant" if roll < 0.75 else "")
			TANAH: kind = "plant" if roll < 0.18 else ("rock" if roll < 0.3 else ("crystal" if roll < 0.36 else ""))
			TINGGI: kind = "rock" if roll < 0.4 else ("crystal" if roll < 0.55 else "")
			PANTAI: kind = "crystal" if roll < 0.3 else ""
		if kind != "":
			used.append(at)
			props.append({"id": "%d:%d:%d" % [cx, cy, i], "kind": kind, "at": at, "variant": variant})
	return {"tiles": tiles, "props": props}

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
