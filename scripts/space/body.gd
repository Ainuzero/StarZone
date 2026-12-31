extends RefCounted
## Benda langit: memakai gambar assets/space bila ada, selain itu digambar shader.
const SHADER := preload("res://assets/shaders/space_body.gdshader")
const PLANET := {"hutan": ["#2b6fae", "#6aa84f"], "gurun": ["#c9803f", "#f0c272"], "es": ["#7fb6d6", "#eef7fb"]}

static func make(kind: int, seed: int, size: float, biome := "") -> Control:
	var path := ""
	if kind == 3:
		path = "res://assets/space/globe_%s.png" % biome
	elif kind == 2 and seed % 4 == 0:
		path = "res://assets/space/sun.png"
	var node: Control
	if path != "" and ResourceLoader.exists(path):
		var t := TextureRect.new()
		t.texture = load(path)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		node = t
	else:
		var rect := ColorRect.new()
		var m := ShaderMaterial.new()
		m.shader = SHADER
		var hue := fmod(seed * 0.137, 1.0)
		var a := Color.from_hsv(hue, 0.55, 1.0)
		var b := Color.from_hsv(fmod(hue + 0.18, 1.0), 0.45, 1.0)
		if kind == 2:
			a = [Color("#ff9d3c"), Color("#ffd166"), Color("#8ec5ff"), Color("#ff6f61")][seed % 4]
			b = a.lightened(0.55)
		elif kind == 3:
			a = Color(PLANET[biome][0])
			b = Color(PLANET[biome][1])
		m.set_shader_parameter("kind", kind)
		m.set_shader_parameter("tint", a)
		m.set_shader_parameter("tint2", b)
		m.set_shader_parameter("seed", float(seed % 97))
		rect.material = m
		node = rect
	node.size = Vector2(size, size)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node
