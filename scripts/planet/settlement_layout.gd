extends RefCounted
## Tata letak pemukiman. Koordinat = ubin dari pusat, titik = kaki benda (y positif ke selatan).
## Jalan batu: salib di tengah (lebar 2) sampai keempat sisi, jadi bangunan ditaruh di empat kuadran.
const HALF := {"desa": Vector2i(15, 12), "kota": Vector2i(22, 17), "kerajaan": Vector2i(25, 20)}

static func _v(x: float, y: float) -> Vector2:
	return Vector2(x, y)

static func items(type: String, half: Vector2i) -> Array:
	var out := []
	var add := func(art: String, x: float, y: float, kind: String): out.append([art, Vector2(x, y), kind])
	match type:
		"desa":
			add.call("rumah_kayu", -8, -3, "bangunan")
			add.call("rumah_jerami", 8, -3, "bangunan")
			add.call("rumah_jerami_2", -8, 8, "bangunan")
			add.call("rumah_kayu", 8, 9, "bangunan")
			add.call("sumur", 3, -2, "benda")
			add.call("gerobak_jerami", -4, 3, "benda")
			add.call("gerobak_dorong", 4, 4, "benda")
			add.call("penunjuk", 2.2, 10, "benda")
			for p in [[-12, -2], [-11.2, -1.6], [12, 9], [4.5, -6]]:
				add.call("tong", p[0], p[1], "benda")
			add.call("peti_kayu", -3.5, 7, "benda")
			add.call("kotak_jerami", 12.5, -2, "benda")
			for x in [-11, -7, 7, 11]:
				add.call("pagar_kayu", x, 11.5, "benda")
			for p in [[-13, -7], [13, -7], [-13, 4], [13, 3]]:
				add.call("pohon_taman", p[0], p[1], "benda")
		"kota":
			add.call("akademi", -11.5, -6, "bangunan")
			add.call("rumah_batu", 7, -8, "bangunan")
			add.call("rumah_merah_2", 16.5, -8, "bangunan")
			add.call("rumah_batu", -17, 9, "bangunan")
			add.call("rumah_jerami", -9, 9, "bangunan")
			add.call("rumah_merah", -17, 15.5, "bangunan")
			add.call("air_mancur", 4.5, -1.8, "benda")
			add.call("kios", 5, 4.5, "benda")
			add.call("kios_makan", 9, 4.5, "benda")
			add.call("kios", 13, 4.5, "benda")
			add.call("meja", -6, -2.5, "benda")
			add.call("kursi", -7.5, -2.5, "hias")
			add.call("rak_buku", -18, -4.5, "benda")
			add.call("globe", -5, -4.5, "benda")
			# taman di kuadran tenggara
			add.call("panggung", 16, 11, "benda")
			for x in [6, 11]:
				add.call("bangku", x, 9, "benda")
				add.call("lampu_taman", x + 2, 9, "benda")
			for p in [[5, 14], [9, 15], [19, 15], [20, 8]]:
				add.call("pohon_taman" if int(p[0]) % 2 else "pohon_tinggi", p[0], p[1], "benda")
			for i in 12:
				add.call("petak_bunga_%d" % (i % 3), 6.0 + (i % 6) * 1.4, 11.0 + (i / 6) * 1.4, "dekal")
			for p in [[-2, -6], [2, -6], [-2, 7], [2, 7], [-2, 13], [2, 13]]:
				add.call("lampu", p[0], p[1], "benda")
		"kerajaan":
			add.call("istana", -12.5, -7, "bangunan")
			add.call("air_mancur", -6, -2, "benda")
			add.call("rumah_batu", 11, -10, "bangunan")
			add.call("rumah_batu", 19, -10, "bangunan")
			add.call("rumah_merah", -18, 9, "bangunan")
			add.call("rumah_jerami", -11, 9, "bangunan")
			add.call("rumah_merah_2", 11, 10, "bangunan")
			add.call("rumah_jerami_2", 18, 10, "bangunan")
			add.call("kios", 6, -2.5, "benda")
			add.call("kios_makan", 10, -2.5, "benda")
			add.call("panggung", 16, -2.5, "benda")
			for x in [-3, 3]:
				for y in [-14, -9, -4, 7, 13]:
					add.call("lampu_taman", x, y, "benda")
				add.call("panji", x * 1.2, -11, "hias")
			for p in [[-21, -2.5], [-16, -2.5], [21, -2.5], [-19, 16], [-7, 16], [7, 16], [19, 16]]:
				add.call("pohon_tinggi", p[0], p[1], "benda")
			for x in [-9.5, -6.5]:
				add.call("langkan", x, 1.5, "benda")
			_walls(out, half)
			# panji di kedua sisi tiap gerbang
			for sy in [-half.y, half.y]:
				for gx in [-5.2, 5.2]:
					add.call("panji", gx, sy + 1.2, "hias")
	return out

## Tembok keliling dengan gerbang selebar 6 ubin di tengah tiap sisi.
static func _walls(out: Array, half: Vector2i) -> void:
	for side_y in [-half.y, half.y]:
		var x := -half.x + 2.5
		while x <= half.x - 2.5:
			if absf(x) > 5.4:
				out.append(["tembok", Vector2(x, side_y), "tembok"])
			x += 5.0
		for x2 in [-4.0, 4.0]:
			out.append(["pilar_tembok", Vector2(x2, side_y + 0.1), "tembok"])
	for side_x in [-half.x, half.x]:
		var y := float(-half.y) + 1.0
		while y <= half.y:
			if absf(y) > 3.6:
				out.append(["pilar_tembok", Vector2(side_x, y), "tembok_tegak"])
			y += 1.5

static func people(type: String, _half: Vector2i) -> Array:
	match type:
		"desa":
			return [_v(-2, -4), _v(4, 1), _v(-6, 1.5), _v(1, 6), _v(8, 1.5), _v(-1, -8)]
		"kota":
			return [_v(-3, -3), _v(3, 2), _v(7, 6), _v(11, 6), _v(-8, -3), _v(-10, 1), _v(1, -10), _v(-1, 11), _v(10, 1), _v(14, 13)]
	return [_v(-2.5, 18), _v(2.5, 18), _v(-2.5, -17), _v(2.5, -17), _v(-22, 2.5), _v(22, 2.5),
		_v(-6, 1), _v(8, 0), _v(-1, -6), _v(1, 5), _v(-14, -6), _v(14, 2)]
