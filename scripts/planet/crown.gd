extends RefCounted
## Melengkapi pohon yang tajuknya terpotong rata: kubah daun disusun dari daunnya sendiri.
static var _cache := {}

static func fixed(path: String) -> Texture2D:
	if not _cache.has(path):
		_cache[path] = _build(load(path))
	return _cache[path]

static func _build(texture: Texture2D) -> Texture2D:
	var img: Image = texture.get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	img = img.get_region(img.get_used_rect())
	var w := img.get_width()
	var h := img.get_height()
	var x0 := w
	var x1 := -1
	for x in w:
		for y in mini(3, h):
			if img.get_pixel(x, y).a > 0.5:
				x0 = mini(x0, x)
				x1 = maxi(x1, x)
	if x1 - x0 < w * 0.45:
		return texture  # puncaknya sudah bulat
	var dh := roundi(w * 0.28)
	var radius := maxf(5.0, roundf(w * 0.11))
	var out := Image.create_empty(w, h + dh, false, Image.FORMAT_RGBA8)
	out.blit_rect(img, Rect2i(0, 0, w, h), Vector2i(0, dh))
	var band := maxi(10, h / 6)
	var cx := (x0 + x1) * 0.5
	var rx := (x1 - x0) * 0.5
	var r := RandomNumberGenerator.new()
	r.seed = 7
	for layer in [[1.0, 9], [0.55, 9], [0.1, 11]]:
		for i in int(layer[1]):
			var f := -1.0 + 2.0 * i / (float(layer[1]) - 1.0)
			var px := cx + rx * f * (1.0 - radius * 0.5 / rx)
			var py := dh + 2.0 - (dh - radius) * sqrt(maxf(0.0, 1.0 - f * f)) * float(layer[0])
			var size := radius * r.randf_range(0.85, 1.15)
			var shift := Vector2i(r.randi() % w, r.randi() % band)
			for y in range(maxi(0, int(py - size)), mini(h + dh, int(py + size) + 1)):
				for x in range(maxi(0, int(px - size)), mini(w, int(px + size) + 1)):
					if Vector2(x - px, y - py).length() > size:
						continue
					for k in 6:
						var c := img.get_pixel((x + shift.x + k * 7) % w, (y + shift.y + k * 3) % band)
						if c.a > 0.5 and c.g > c.r:
							out.set_pixel(x, y, c)
							break
	var ring: Array[Vector2i] = []
	for y in mini(dh + 4, h + dh):
		for x in w:
			if out.get_pixel(x, y).a > 0.5:
				continue
			for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q: Vector2i = Vector2i(x, y) + o
				if q.x >= 0 and q.y >= 0 and q.x < w and q.y < h + dh and out.get_pixel(q.x, q.y).a > 0.5:
					ring.append(Vector2i(x, y))
					break
	for p in ring:
		out.set_pixelv(p, Color("#101e12"))
	# Alas terang bergaris di bawah akar diganti bayangan.
	for y in range(int((h + dh) * 0.7), h + dh):
		for x in w:
			var c := out.get_pixel(x, y)
			if c.a > 0.5 and c.v > 0.5 and c.s < 0.25:
				out.set_pixel(x, y, Color(0.08, 0.12, 0.06, 0.35))
	return ImageTexture.create_from_image(out)
