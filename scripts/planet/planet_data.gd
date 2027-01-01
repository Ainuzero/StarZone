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
const RAWA := 9
## Urutan tumpuk lapisan medan (indeks = jenis ubin).
const RANK := [0, 1, 2, 3, 4, 7, 8, 5, 1, 6]
## sea: batas laut. colors: warna per jenis ubin. names: nama sub-bioma.
const PRESET := {
	"hutan": {"sea": -0.08, "names": ["Laut Dalam", "Sungai & Danau", "Pantai Kristal", "Padang Rumput", "Hutan Kabut", "Dataran Tinggi", "Tebing Batu", "Rimba Lebat", "Jembatan", "Rawa"]},
	"gurun": {"sea": -0.34, "names": ["Jurang Garam", "Oasis", "Dataran Garam", "Gurun Pasir", "Semak Kering", "Bukit Merah", "Tebing Merah", "Sabana", "Jembatan", "Lumpur"]},
	"es": {"sea": -0.16, "names": ["Laut Beku", "Sungai Lelehan", "Es Tipis", "Hamparan Salju", "Rimba Beku", "Punggung Es", "Tebing Es", "Hutan Salju", "Jembatan", "Lumpur Beku"]},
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
	# Sungai mengikuti garis nol noise, dengan jembatan papan tiap 26 ubin.
	if biome != "gurun" and e < 0.22 and absf(_river.get_noise_3dv(p)) < 0.022:
		# Jembatan selalu melintang: arah alur dibaca dari kemiringan noise sungai.
		var ex := _river.get_noise_3dv(direction(tx + 2, ty) * (W / TAU)) - _river.get_noise_3dv(direction(tx - 2, ty) * (W / TAU))
		var ey := _river.get_noise_3dv(direction(tx, ty + 2) * (W / TAU)) - _river.get_noise_3dv(direction(tx, ty - 2) * (W / TAU))
		var across := tx if absf(ey) > absf(ex) else ty
		return JEMBATAN if posmod(across, 26) < 2 else AIR
	if biome == "hutan" and wet > 0.16 and e < sea + 0.11: return RAWA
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
		AIR: [[0.05, "decal", ["teratai", "teratai_2", "gelagah_2"]], [0.016, "decal", ["perahu"]]],
		PANTAI: [[0.04, "deco", ["palem_pantai", "kayu_apung", "jangkar"]], [0.02, "deco", ["dermaga"]], [0.05, "rock", ["batu_pantai", "batu_pantai_2"]], [0.22, "decal", ["bintang_laut", "kerang", "kerang_2", "kepiting", "kepiting_2", "rumput_laut", "camar"]], [0.06, "crystal", []]],
		TANAH: [[0.06, "deco", ["pohon_bulat", "pohon_bulat_2"]], [0.05, "deco", ["semak_bulat", "semak_lebar", "kayu"]], [0.016, "deco", ["jerami", "pagar", "plang", "papan"]], [0.05, "rock", ["batu_1", "batu_kecil"]], [0.09, "plant", []], [0.04, "crystal", []], [0.3, "decal", ["bunga", "bunga_2", "bunga_3", "bunga_biru", "bunga_kecil", "rumput_1", "rumput_2"]]],
		SUBUR: [[0.3, "deco", ["cemara", "cemara_2", "pohon_bulat", "pohon_bulat_2", "@1"]], [0.14, "deco", ["semak_1", "semak_2", "semak_3", "semak_lebar"]], [0.12, "plant", []], [0.2, "decal", ["rumput_1", "rumput_2", "bunga_kecil"]]],
		RIMBA: [[0.2, "deco", ["pohon_raksasa", "palem", "pohon_raksasa"]], [0.24, "deco", ["semak_rimba", "tunggul", "tunggul_2"]], [0.4, "decal", ["pakis", "pakis_2", "jamur", "serasah", "genangan", "sulur"]]],
		RAWA: [[0.18, "deco", ["bakau", "bakau_mati"]], [0.1, "deco", ["tunggul_rawa", "tunggul_rawa_2", "kayu_rawa", "tongkat"]], [0.44, "decal", ["gelagah_rawa", "ilalang", "lumpur", "lumpur_2", "teratai_rawa", "katak", "jamur_coklat"]]],
		TINGGI: [[0.24, "rock", ["batu_1", "batu_2", "batu_3", "batu_4", "batu_tumpuk", "batu_lumut"]], [0.14, "crystal", []], [0.1, "deco", ["cemara", "cemara_2"]], [0.02, "deco", ["rel"]]],
	},
	"gurun": {
		SUBUR: [[0.2, "deco", ["pohon_mati", "kaktus", "kaktus_2", "kaktus_3"]], [0.14, "plant", []], [0.2, "decal", ["tulang", "tengkorak", "retak"]]],
		RIMBA: [[0.2, "deco", ["@0", "@1", "kaktus"]], [0.22, "plant", []], [0.02, "deco", ["oasis"]]],
		TANAH: [[0.09, "deco", ["kaktus", "kaktus_2", "kaktus_3", "kaktus_bulat"]], [0.06, "rock", ["batu_gurun"]], [0.05, "crystal", []], [0.16, "decal", ["kerikil", "retak", "tulang"]], [0.012, "deco", ["pilar", "pilar_roboh", "rel", "tangga"]]],
		TINGGI: [[0.28, "rock", ["batu_gurun", "batu_gurun_2"]], [0.15, "crystal", []], [0.02, "deco", ["rel", "tangga"]]],
		PANTAI: [[0.14, "crystal", []], [0.1, "decal", ["retak", "tengkorak"]]],
	},
	"es": {
		SUBUR: [[0.34, "deco", ["cemara_salju", "@0", "@1"]], [0.12, "plant", []]],
		RIMBA: [[0.44, "deco", ["cemara_salju", "cemara_salju", "@2"]], [0.08, "deco", ["kayu"]]],
		TANAH: [[0.1, "plant", []], [0.07, "rock", []], [0.05, "crystal", []], [0.05, "deco", ["cemara_salju"]], [0.08, "decal", ["kerikil"]]],
		TINGGI: [[0.26, "rock", []], [0.18, "crystal", []], [0.02, "deco", ["tangga"]]],
		PANTAI: [[0.24, "crystal", []]],
	},
}

## Isi satu petak; selalu sama untuk planet dan petak yang sama.
## cells = triple (indeks sel, peringkat lapisan, mask sudut) untuk kisi tampilan yang bergeser setengah ubin.
func chunk(cx: int, cy: int) -> Dictionary:
	cx = posmod(cx, W / CHUNK)
	var wide := CHUNK + 1
	var all := PackedByteArray()
	all.resize(wide * wide)
	for y in wide:
		for x in wide:
			all[y * wide + x] = tile(cx * CHUNK + x - 1, cy * CHUNK + y - 1)
	var tiles := PackedByteArray()
	tiles.resize(CHUNK * CHUNK)
	var cells := PackedInt32Array()
	for y in CHUNK:
		for x in CHUNK:
			tiles[y * CHUNK + x] = all[(y + 1) * wide + x + 1]
			# sudut: kiri-atas, kanan-atas, kiri-bawah, kanan-bawah
			var corner := [RANK[all[y * wide + x]], RANK[all[y * wide + x + 1]],
				RANK[all[(y + 1) * wide + x]], RANK[all[(y + 1) * wide + x + 1]]]
			var ranks := corner.duplicate()
			ranks.sort()
			var previous := -1
			for rank in ranks:
				if rank == previous:
					continue
				var mask := 15
				if previous >= 0:
					mask = 0
					for i in 4:
						if corner[i] >= rank:
							mask |= 1 << i
				# Daratan berumput yang langsung berbatasan air memakai varian bantaran (kode 9..12).
				var code: int = rank + 6 if previous >= 0 and previous <= 1 and rank >= 3 and rank <= 6 else rank
				cells.append_array([y * CHUNK + x, code, mask])
				previous = rank
	var r := RandomNumberGenerator.new()
	r.seed = hash("%d:%d:%d" % [seed, cx, cy])
	var props := []
	var used: Array[Vector2i] = []
	for i in 30:
		var at := Vector2i(r.randi_range(0, CHUNK - 1), r.randi_range(0, CHUNK - 1))
		var roll := r.randf()
		var variant := r.randi()
		var jitter := Vector2(r.randi_range(-9, 9), r.randi_range(-7, 7))
		var flip := r.randf() < 0.5
		var t := tiles[at.y * CHUNK + at.x]
		var dx := posmod(cx * CHUNK + at.x - origin.x + W / 2, W) - W / 2
		if used.any(func(u): return (u - at).length_squared() < 5) or Vector2(dx, cy * CHUNK + at.y - origin.y).length() < 7.0:
			continue
		for rule in SCATTER[biome].get(int(t), []):
			roll -= rule[0]
			if roll < 0.0:
				var names: Array = rule[2]
				used.append(at)
				props.append({"id": "%d:%d:%d" % [cx, cy, i], "kind": rule[1], "at": at, "jitter": jitter,
					"flip": flip, "name": names[variant % names.size()] if names else ""})
				break
	return {"tiles": tiles, "cells": cells, "props": props}

## Dua gua di kaki tebing dekat lokasi pendaratan: ubin tebing yang sisi bawahnya daratan.
func caves() -> Array[Vector2i]:
	var r := RandomNumberGenerator.new()
	r.seed = seed + 9
	var out: Array[Vector2i] = []
	for attempt in 800:
		if out.size() >= 2:
			break
		var p := origin + Vector2i(Vector2.from_angle(r.randf() * TAU) * r.randf_range(22.0, 85.0))
		if absi(p.y + 1) > LIMIT - 4 or tile(p.x, p.y) != TEBING or not passable(tile(p.x, p.y + 1)):
			continue
		p.x = posmod(p.x, W)
		if out.any(func(q): return absi(q.x - p.x) < 8 and absi(q.y - p.y) < 8):
			continue
		out.append(p)
	return out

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
