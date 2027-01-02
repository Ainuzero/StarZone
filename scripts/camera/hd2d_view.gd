extends Node
## Tampilan HD-2D: tanah = viewport dunia 2D, sprite = papan tegak, rumah = bangunan 3D.
const U := 32.0
const PITCH := 32.0
const DIST := 21.0
const EDGE := 11.2      ## ubin di utara pemain tempat tanah berakhir dan langit mulai
const GROUND_PX := 2048
const PULL_MAX := 14.0   ## kamera ikut menjauh sampai bola planet menutup layar
const ART := "res://assets/env/rumah/%s.png"
const BedRig := preload("res://scripts/camera/hd2d_bed.gd")
## Gambar ranjang rumah -> model BedModular3D (1 = medieval, 4 = luxury).
const HOUSE_BEDS := {"res://assets/medieval_housing/parts/bed.png": 1, "res://assets/env/rumah/kasur.png": 4}
const STYLE := {"cottage": ["batu", "plester", "genteng_merah"], "cottage_wood": ["kayu", "kayu", "jerami"],
	"town": ["batu", "batu", "genteng_batu"], "town_red": ["batu", "plester", "genteng_merah"], "merchant": ["batu", "kayu", "genteng_merah"]}
const GROUND := """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D tex : source_color, filter_linear;
uniform float edge;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec4 c = texture(tex, UV);
	if (c.a < 0.5 || wp.z < edge + sin(wp.x * 0.9) * 0.25) { discard; }
	ALBEDO = c.rgb;
}
"""
const POST := """
shader_type canvas_item;
uniform vec4 room;
uniform float inside;
void fragment() {
	vec2 unit = TEXTURE_PIXEL_SIZE / (TEXTURE_PIXEL_SIZE.y * 720.0);
	vec2 d = max(max(room.xy - UV, UV - room.zw), vec2(0.0));
	float outside = smoothstep(0.0, 0.05, length(d)) * inside;
	float tilt = smoothstep(0.14, 0.44, abs(UV.y - 0.6)) * (1.0 - inside);
	float blur = mix(tilt * 5.0, 9.0, outside);
	vec3 base = texture(TEXTURE, UV).rgb;
	vec3 soft = vec3(0.0);
	vec3 bloom = vec3(0.0);
	for (int i = 0; i < 20; i++) {
		float r = sqrt((float(i) + 0.5) / 20.0);
		float a = float(i) * 2.39996;
		vec2 o = vec2(cos(a), sin(a)) * r * unit;
		soft += texture(TEXTURE, UV + o * blur).rgb;
		bloom += max(texture(TEXTURE, UV + o * 18.0).rgb - vec3(0.62), vec3(0.0));
	}
	soft /= 20.0;
	vec3 sharp = base + (base - (texture(TEXTURE, UV + vec2(unit.x, 0.0)).rgb + texture(TEXTURE, UV - vec2(unit.x, 0.0)).rgb
		+ texture(TEXTURE, UV + vec2(0.0, unit.y)).rgb + texture(TEXTURE, UV - vec2(0.0, unit.y)).rgb) * 0.25) * 0.45;
	vec3 c = mix(sharp, soft, clamp(blur, 0.0, 1.0)) + bloom / 20.0 * 1.6;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, 1.18);
	c *= mix(vec3(0.91, 0.90, 1.12), vec3(1.12, 1.03, 0.87), smoothstep(0.12, 0.65, l));
	c = (c - 0.45) * 1.08 + 0.45;
	c *= 1.0 - smoothstep(0.38, 0.85, distance(UV, vec2(0.5))) * 0.5;
	c = mix(c, c * vec3(1.16, 1.05, 0.90), inside * (1.0 - outside));
	c = mix(c, c * vec3(0.22, 0.21, 0.34), outside);
	COLOR = vec4(c, 1.0);
}
"""

var surface: Node
var on := true
var _ground := SubViewport.new()
var _view := SubViewport.new()
var _screen := CanvasLayer.new()
var _plane := MeshInstance3D.new()
var _ground_mat := ShaderMaterial.new()
var _post := ShaderMaterial.new()
var _cam := Camera3D.new()
var _far := Node3D.new()
var _root := Node3D.new()
var _interior := Node3D.new()
var _mirrors := {}
var _houses := {}
var _skip := {}          ## sprite 2D yang diganti bentuk 3D
var _inside: Node = null
var _inside_key := ""
var _blend := 0.0
var _glow_tex: GradientTexture2D

func _shader(code: String, mat: ShaderMaterial) -> void:
	var s := Shader.new()
	s.code = code
	mat.shader = s

func _ready() -> void:
	_ground.size = Vector2i(GROUND_PX, GROUND_PX)
	_ground.world_2d = surface.get_world_2d()
	_ground.canvas_cull_mask = 1
	_ground.transparent_bg = true
	add_child(_ground)
	_view.own_world_3d = true
	add_child(_view)
	_view.add_child(_root)
	_build_env()
	_shader(GROUND, _ground_mat)
	_ground_mat.set_shader_parameter("tex", _ground.get_texture())
	var quad := PlaneMesh.new()
	quad.material = _ground_mat
	_plane.mesh = quad
	_root.add_child(_plane)
	_root.add_child(_interior)
	_cam.fov = 36.0
	_cam.rotation_degrees = Vector3(-PITCH, 0, 0)
	_root.add_child(_cam)
	_screen.layer = 0
	add_child(_screen)
	var rect := TextureRect.new()
	rect.texture = _view.get_texture()
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shader(POST, _post)
	rect.material = _post
	_screen.add_child(rect)
	_build_button()
	_apply(true)

func _build_env() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.11, 0.09, 0.26)
	sky_mat.sky_horizon_color = Color(0.55, 0.36, 0.56)
	sky_mat.ground_horizon_color = Color(0.55, 0.36, 0.56)
	sky_mat.ground_bottom_color = Color(0.30, 0.22, 0.44)
	sky_mat.sky_curve = 0.08
	var sky := Sky.new()
	sky.sky_material = sky_mat
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 25.0
	env.fog_depth_end = 55.0
	env.fog_light_color = Color(0.40, 0.28, 0.50)
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	_root.add_child(we)
	_glow_tex = GradientTexture2D.new()
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(0, 0, 0, 0))
	_glow_tex.gradient = g
	_glow_tex.fill = GradientTexture2D.FILL_RADIAL
	_glow_tex.fill_from = Vector2(0.5, 0.5)
	_glow_tex.fill_to = Vector2(1.0, 0.5)
	_build_backdrop()

## Tiga lapis parallax: pepohonan di tepi tanah, lalu dua lapis bukit.
func _build_backdrop() -> void:
	_root.add_child(_far)
	var biome: String = surface.data.biome
	var names := ["pohon_bulat", "pohon_bulat_2", "cemara"]
	if biome == "gurun":
		names = ["palem", "kaktus", "batu_gurun"]
	elif biome == "es":
		names = ["cemara_salju", "cemara_salju", "batu_lumut"]
	var trees := Node3D.new()
	_far.add_child(trees)
	for i: int in range(-24, 25):
		var k: int = posmod(i, 6)
		var s := _sprite(load("res://assets/env/pack/%s.png" % names[k % 3]))
		s.position = Vector3(i * 1.4, s.texture.get_height() / U * 0.4, -0.4 - (k % 2) * 1.2)
		s.scale = Vector3.ONE * (0.8 + (k % 3) * 0.12)
		s.modulate = Color(0.62, 0.58, 0.80)
		trees.add_child(s)
	for layer: int in 2:
		var hills := Node3D.new()
		_far.add_child(hills)
		var color: Color = Color(0.25, 0.20, 0.42) if layer == 0 else Color(0.38, 0.27, 0.52)
		var z: float = -7.0 - layer * 9.0
		for i: int in range(-9, 10):
			var x: float = i * 8.0 + layer * 4.0
			var top: float = -0.5 + layer * 1.4 + posmod(i, 2) * 1.4
			_face(hills, null, [Vector3(x - 8, -12, z), Vector3(x - 3, top - 1.5, z), Vector3(x, top, z), Vector3(x + 3, top - 1.5, z), Vector3(x + 8, -12, z)], color)

func _material(tex: Texture2D, color := Color.WHITE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.albedo_texture = tex
	m.albedo_color = color
	if color.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

func _sprite(tex: Texture2D) -> Sprite3D:
	var s := Sprite3D.new()
	s.texture = tex
	s.pixel_size = 1.0 / U
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	return s

func _mesh(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	return _mesh(parent, b, _material(null, color), pos)

func _glow(parent: Node3D, pos: Vector3, size: float, color: Color, flat := false) -> void:
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	var m := _material(_glow_tex, color)
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	if not flat:
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	var mi := _mesh(parent, q, m, pos)
	if flat:
		mi.rotation_degrees.x = -90

## Bidang bertekstur; UV mengikuti ukuran dunia (1 ubin = 1 ulangan tekstur).
func _face(parent: Node3D, tex: Texture2D, pts: Array, color: Color) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var normal: Vector3 = (pts[1] - pts[0]).cross(pts[2] - pts[0]).normalized().abs()
	for i: int in range(1, pts.size() - 1):
		for j: int in [0, i, i + 1]:
			var v: Vector3 = pts[j]
			var uv := Vector2(v.x, -v.y)
			if normal.x > 0.9:
				uv = Vector2(v.z, -v.y)
			elif normal.y > 0.4:
				uv = Vector2(v.z, v.x * 1.3)
			st.set_uv(uv)
			st.add_vertex(v)
	_mesh(parent, st.commit(), _material(tex, color), Vector3.ZERO)

func _shade(v: float) -> Color:
	return Color(v, v * 0.97, v * 0.98)

## Rumah 3D dari ubin 2D: anak 0 = badan yang selalu ada, anak 1 = depan dan atap.
func _house(at: Vector2, w: float, d: float, wall: float, style: Array, towers: bool) -> Node3D:
	var lower: Texture2D = load(ART % style[0])
	var upper: Texture2D = load(ART % style[1])
	var roof: Texture2D = load(ART % style[2])
	var window: Texture2D = load(ART % "jendela")
	var wood := Color(0.27, 0.16, 0.11)
	var x: float = w * 0.5
	var house := Node3D.new()
	house.position = Vector3(at.x / U, 0, at.y / U)
	_root.add_child(house)
	var back := Node3D.new()
	var front := Node3D.new()
	house.add_child(back)
	house.add_child(front)
	_box(back, Vector3(w + 0.9, 0.01, d + 0.9), Vector3(0, 0.005, -d * 0.5), Color(0, 0, 0, 0.35))
	_face(back, upper, [Vector3(-x, 0, -d), Vector3(x, 0, -d), Vector3(x, wall, -d), Vector3(-x, wall, -d)], _shade(0.6))
	for sx: float in [-x, x]:
		var light: float = 0.82 if sx < 0 else 0.6
		_face(back, lower, [Vector3(sx, 0, 0), Vector3(sx, 0, -d), Vector3(sx, 1.2, -d), Vector3(sx, 1.2, 0)], _shade(light))
		_face(back, upper, [Vector3(sx, 1.2, 0), Vector3(sx, 1.2, -d), Vector3(sx, wall, -d), Vector3(sx, wall, 0)], _shade(light))
		for y: float in [1.2, wall]:
			_box(back, Vector3(0.14, 0.14, d), Vector3(sx, y, -d * 0.5), wood)
		for wz: float in [-d * 0.28, -d * 0.72]:
			var side := _sprite(window)
			side.position = Vector3(sx + signf(sx) * 0.03, wall - 0.65, wz)
			side.rotation_degrees.y = 90
			side.modulate = Color(1.0, 0.86, 0.6)
			back.add_child(side)
	_face(front, lower, [Vector3(-x, 0, 0), Vector3(x, 0, 0), Vector3(x, 1.2, 0), Vector3(-x, 1.2, 0)], _shade(1.0))
	_face(front, upper, [Vector3(-x, 1.2, 0), Vector3(x, 1.2, 0), Vector3(x, wall, 0), Vector3(-x, wall, 0)], _shade(1.0))
	var ridge: float = wall + w * 0.27
	_face(front, upper, [Vector3(-x, wall, 0), Vector3(x, wall, 0), Vector3(0, ridge, 0)], _shade(0.96))
	for px: float in [-x, -x * 0.34, x * 0.34, x]:
		_box(front, Vector3(0.14, wall, 0.1), Vector3(px, wall * 0.5, 0.04), wood)
	for y: float in [1.2, wall]:
		_box(front, Vector3(w + 0.1, 0.16, 0.12), Vector3(0, y, 0.05), wood)
	_box(front, Vector3(0.14, ridge - wall, 0.1), Vector3(0, (wall + ridge) * 0.5, 0.04), wood)
	for sx: float in [-1.0, 1.0]:
		var ex: float = sx * (x + 0.4)
		var ey: float = wall - 0.25
		_face(front, roof, [Vector3(ex, ey, 0.45), Vector3(0, ridge + 0.05, 0.45), Vector3(0, ridge + 0.05, -d - 0.3), Vector3(ex, ey, -d - 0.3)], _shade(1.0 if sx < 0 else 0.7))
		var slope := Vector2(-ex, ridge + 0.05 - ey)
		var barge := _box(front, Vector3(slope.length(), 0.18, 0.14), Vector3(ex * 0.5, (ey + ridge) * 0.5, 0.46), wood)
		barge.rotation.z = slope.angle()
	_box(front, Vector3(0.18, 0.18, d + 0.8), Vector3(0, ridge + 0.08, -d * 0.5 + 0.07), wood)
	_box(front, Vector3(0.55, 1.3, 0.55), Vector3(x * 0.5, ridge - 0.4, -d * 0.7), Color(0.40, 0.34, 0.34))
	var storeys: int = maxi(1, int((wall - 0.8) / 1.2))
	for row: int in storeys:
		for wx: float in [-x * 0.67, x * 0.67]:
			var y: float = 1.75 + row * 1.25 if storeys > 1 else 1.0 + wall * 0.25
			var s := _sprite(window)
			s.position = Vector3(wx, y, 0.12)
			s.modulate = Color(1.0, 0.9, 0.65)
			front.add_child(s)
			_glow(front, Vector3(wx, y, 0.3), 1.7, Color(1.0, 0.62, 0.25, 0.30))
	var door := _sprite(load(ART % "pintu"))
	door.position = Vector3(0, door.texture.get_height() / U * 0.5, 0.14)
	front.add_child(door)
	_glow(front, Vector3(0, 0.04, 0.9), 3.6, Color(1.0, 0.6, 0.25, 0.35), true)
	if towers:
		for sx: float in [-1.0, 1.0]:
			var tall: float = wall + 1.8
			for part: Array in [[0.9, 0.9, tall, lower, tall * 0.5], [0.0, 1.15, 1.8, roof, tall + 0.9]]:
				var c := CylinderMesh.new()
				c.top_radius = part[0]
				c.bottom_radius = part[1]
				c.height = part[2]
				c.radial_segments = 8
				var m := _material(part[3], _shade(0.88))
				m.uv1_scale = Vector3(8, 2 * part[2], 1)
				_mesh(back, c, m, Vector3(sx * (x + 0.6), part[4], -d * 0.6))
	return house

func _build_button() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	var b := Button.new()
	b.text = "2D/HD"
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 12)
	b.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	b.offset_left = -176.0
	b.offset_right = -124.0
	b.offset_top = 56.0
	b.offset_bottom = 96.0
	b.add_to_group("no_pinch")
	b.pressed.connect(func(): _apply(not on))
	layer.add_child(b)

func _apply(value: bool) -> void:
	on = value
	_screen.visible = on
	var bit: int = 2 if on else 1
	surface.world.visibility_layer = bit
	if surface._pod != null:
		surface._pod.visibility_layer = bit
	var mode: int = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	_ground.render_target_update_mode = mode
	_view.render_target_update_mode = mode
	_dim_overlay(not on)

## Lapisan gelap lama menutupi seluruh layar, termasuk isi rumah; diganti efek di shader.
func _dim_overlay(visible_now: bool) -> void:
	var old := get_tree().root.get_node_or_null("HouseDarkVignette")
	if old != null:
		old.visible = visible_now

func _process(delta: float) -> void:
	if not on or surface.player == null:
		return
	_dim_overlay(false)
	# Resolusi asli layar (bukan 640x360), dibatasi tinggi 1080.
	var screen := Vector2(get_window().size)
	var size := Vector2i(screen * minf(1.0, 1080.0 / maxf(screen.y, 1.0)))
	if _view.size != size:
		_view.size = size
	var zoom: float = surface.player.camera.zoom.x
	var pull: float = clampf(ZoomCamera.NORMAL / zoom, 0.6, PULL_MAX)
	var c: Vector2 = surface.player.global_position
	var p: Vector2 = c / U
	var span: float = 1440.0 * maxf(1.0, pull)
	var k: float = GROUND_PX / span
	_ground.canvas_transform = Transform2D(0.0, Vector2(k, k), 0.0, Vector2(GROUND_PX, GROUND_PX) * 0.5 - c * k)
	_plane.position = Vector3(p.x, 0, p.y)
	(_plane.mesh as PlaneMesh).size = Vector2(span, span) / U
	var edge: float = p.y - EDGE * pull
	_ground_mat.set_shader_parameter("edge", edge)
	_far.position = Vector3(p.x, 0, edge)
	_far.get_child(0).position.x = -fposmod(p.x, 8.4)
	_far.get_child(1).position.x = -fposmod(p.x * 0.35, 16.0)
	_far.get_child(2).position.x = -fposmod(p.x * 0.15, 16.0)
	_sync_houses()
	_blend = move_toward(_blend, 1.0 if _inside != null else 0.0, delta * 4.0)
	var target := Vector3(p.x, 0.8, p.y - 2.0)
	if _inside != null:
		target = target.lerp(Vector3(_inside.at.x / U, 1.0, _inside.at.y / U - 2.4), _blend)
		pull *= lerpf(1.0, 0.72, _blend)
	var a: float = deg_to_rad(PITCH)
	_cam.position = target + Vector3(0, sin(a), cos(a)) * DIST * pull
	_focus_room()
	var tint := Color.WHITE
	for child in surface.get_children():
		var m: Variant = child.get("_modulate")
		if m is CanvasModulate:
			tint = m.color
	var seen := {}
	for top in surface.world.get_children():
		_mirror_group(top, tint, seen, edge)
	if surface._pod != null:
		_mirror_group(surface._pod, tint, seen, edge)
	for id in _mirrors.keys():
		if not seen.has(id):
			_mirrors[id].queue_free()
			_mirrors.erase(id)

func _room_size(h: Node) -> Vector3:
	if h.get("exterior") != null:
		return Vector3(264.0 / U, 70.0 / U, 144.0 / U)
	return Vector3(h._w / U, 2.0, h._d / U)

## Beri tahu shader kotak layar milik ruangan: di luarnya gelap dan buram.
func _focus_room() -> void:
	_post.set_shader_parameter("inside", _blend)
	if _inside == null:
		return
	var r: Vector3 = _room_size(_inside)
	var o := Vector3(_inside.at.x / U, 0, _inside.at.y / U)
	var lo := Vector2(1, 1)
	var hi := Vector2(0, 0)
	for sx: float in [-0.5, 0.5]:
		for point: Vector3 in [Vector3(sx * r.x, 0, 0.2), Vector3(sx * r.x, 0, -r.z), Vector3(sx * r.x, r.y * 1.2, -r.z)]:
			var q: Vector2 = _cam.unproject_position(o + point) / Vector2(_view.size)
			lo = lo.min(q)
			hi = hi.max(q)
	_post.set_shader_parameter("room", Vector4(lo.x, lo.y, hi.x, hi.y))

func _sync_houses() -> void:
	var seen := {}
	_skip.clear()
	_inside = null
	for town in surface.towns.values():
		for h in town.houses:
			var medieval: bool = h.get("exterior") != null
			var id: int = h.get_instance_id()
			seen[id] = true
			if medieval:
				_skip[h.exterior.get_instance_id()] = true
				_skip[h._door.get_instance_id()] = true
				if h.state == 2:
					_inside = h
			else:
				_skip[h._door.get_instance_id()] = true
				if h.is_inside:
					_inside = h
			if not _houses.has(id):
				if medieval:
					var floors: int = h.info.floors.size()
					_houses[id] = _house(h.at, 7.5, 4.5, 2.5 + (floors - 1) * 1.25, STYLE[h.key], false)
				else:
					var spec: Array = h.SPECS[h.art]
					var big: bool = h.art == "akademi" or h.art == "istana"
					_houses[id] = _house(h.at, spec[0] / U, spec[1] / U, 3.6 if big else 2.4, [spec[2], spec[3], spec[4]], big)
	for town in surface.towns.values():
		for h in town.houses:
			var node: Node3D = _houses[h.get_instance_id()]
			node.visible = true
			node.get_child(1).visible = true
			if _inside == h:
				node.visible = h.get("exterior") == null
				node.get_child(1).visible = false
			elif _inside != null and h.at.y > _inside.at.y and absf(h.at.x - _inside.at.x) < 280.0:
				node.visible = false
	for id in _houses.keys():
		if not seen.has(id):
			_houses[id].queue_free()
			_houses.erase(id)
	_sync_interior()

## Isi ruangan: dinding belakang ditegakkan, lantai direbahkan, lalu lampu.
func _sync_interior() -> void:
	var bg: Sprite2D = null
	if _inside != null and _inside.get("exterior") != null and not _inside._floor_nodes.is_empty():
		bg = _inside._floor_nodes[0] as Sprite2D
		_skip[bg.get_instance_id()] = true
	var key := ""
	if _inside != null:
		key = "%d:%d" % [_inside.get_instance_id(), bg.get_instance_id() if bg else 0]
	if key == _inside_key:
		return
	_inside_key = key
	for child in _interior.get_children():
		child.queue_free()
	if _inside == null:
		return
	var r: Vector3 = _room_size(_inside)
	var o := Vector3(_inside.at.x / U, 0, _inside.at.y / U)
	if bg != null:
		var ts: Vector2 = bg.texture.get_size()
		var cx: float = (bg.position.x + ts.x * 0.5) / U
		var north: float = o.z - r.z
		var wall := _sprite(bg.texture)
		wall.region_enabled = true
		wall.region_rect = Rect2(0, 0, ts.x, 70)
		wall.scale.y = 1.15
		wall.position = Vector3(cx, 35.0 * 1.15 / U, north)
		_interior.add_child(wall)
		var floor_part := _sprite(bg.texture)
		floor_part.region_enabled = true
		floor_part.region_rect = Rect2(0, 70, ts.x, ts.y - 70)
		floor_part.rotation_degrees.x = -90
		floor_part.position = Vector3(cx, 0.015, north + (ts.y - 70) / U * 0.5)
		_interior.add_child(floor_part)
	for sx: float in [-0.3, 0.3]:
		var lamp: Vector3 = o + Vector3(sx * r.x, 1.9, -r.z + 0.3)
		_box(_interior, Vector3(0.2, 0.28, 0.1), lamp, Color(1.0, 0.93, 0.65))
		_glow(_interior, lamp + Vector3(0, 0, 0.2), 2.6, Color(1.0, 0.66, 0.3, 0.55))
		_glow(_interior, o + Vector3(sx * r.x, 0.05, -r.z * 0.55), 4.6, Color(1.0, 0.7, 0.38, 0.30), true)

func _collect(n: Node, out: Array) -> void:
	if n is CanvasItem and not n.visible:
		return
	if (n is Sprite2D or n is AnimatedSprite2D or n is Label or n is PointLight2D) and not _skip.has(n.get_instance_id()):
		out.append(n)
	for child in n.get_children():
		_collect(child, out)

## Semua sprite dalam satu benda memakai garis kaki yang sama agar urutan lapisannya benar.
func _mirror_group(top: Node, tint: Color, seen: Dictionary, edge: float) -> void:
	var items := []
	_collect(top, items)
	var feet := -INF
	for n in items:
		if n is Sprite2D or n is AnimatedSprite2D:
			var box: Rect2 = n.global_transform * _rect(n)
			feet = maxf(feet, box.end.y)
	var order := 0
	for n in items:
		var id: int = n.get_instance_id()
		seen[id] = true
		if not _mirrors.has(id):
			_mirrors[id] = _make(n)
			_root.add_child(_mirrors[id])
		order += 1
		var m: Node3D = _mirrors[id]
		_update(n, m, feet, order, tint)
		if m.position.z < edge:
			m.visible = false
		elif _inside != null and m.position.z > _inside.at.y / U + 0.4 and absf(m.position.x - _inside.at.x / U) < 5.0:
			m.visible = false

## Sprite datar diganti ranjang 3D di lantai.
func _house_bed(s: Sprite3D, path: String, size: Vector2, center: Vector2, feet: float) -> void:
	var along: float = size.y * 0.9 / U
	if _inside != null:  # sandaran kepala jangan masuk ke dinding belakang
		var wall: float = _inside.at.y / U - _room_size(_inside).z + 0.12
		along = minf(along, maxf(feet / U - wall, 1.2))
	s.texture = null
	s.scale = Vector3.ONE
	s.position = Vector3(center.x / U, 0.02, feet / U - along * 0.5)
	if s.get_child_count() == 0:
		s.add_child(BedRig.make(HOUSE_BEDS[path], size.x / U, along, 0.0))

func _rect(n: Node) -> Rect2:
	if n is Sprite2D:
		return n.get_rect() if n.texture != null else Rect2()
	var t: Texture2D = _frame(n)
	if t == null:
		return Rect2()
	var s: Vector2 = t.get_size()
	return Rect2(n.offset - (s * 0.5 if n.centered else Vector2.ZERO), s)

func _frame(n: AnimatedSprite2D) -> Texture2D:
	if n.sprite_frames == null or not n.sprite_frames.has_animation(n.animation):
		return null
	return n.sprite_frames.get_frame_texture(n.animation, n.frame)

func _make(n: Node) -> Node3D:
	if n is PointLight2D:
		var holder := Node3D.new()
		_glow(holder, Vector3.ZERO, 4.5, Color(1.0, 0.65, 0.3, 0.30))
		_glow(holder, Vector3(0, -1.15, 0), 5.0, Color(1.0, 0.65, 0.3, 0.30), true)
		return holder
	if n is Label:
		var l := Label3D.new()
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.pixel_size = 1.2 / U
		l.font_size = 11
		l.outline_size = 4
		return l
	var s := _sprite(null)
	# Benda besar (air mancur, kios, gerbang) diberi tebal dengan salinan berlapis.
	if n is Sprite2D and n.texture != null and n.z_index >= 0:
		var ts: Vector2 = n.texture.get_size()
		if "/kota/" in n.texture.resource_path and ts.x >= 64.0 and ts.y >= 64.0:
			for i: int in range(1, 13):
				var copy := _sprite(n.texture)
				copy.modulate = Color(0.55, 0.48, 0.55)
				copy.position.z = -i * minf(ts.x * 0.4, 80.0) / U / 12.0
				s.add_child(copy)
	return s

func _update(n: Node, m: Node3D, feet: float, order: int, tint: Color) -> void:
	if n is PointLight2D:
		m.visible = _inside == null
		m.position = Vector3(n.global_position.x / U, 1.2, n.global_position.y / U + 0.6)
		return
	if n is Label:
		var p: Vector2 = n.get_global_rect().get_center()
		m.visible = true
		m.text = n.text
		m.position = Vector3(p.x / U, 0.3, p.y / U)
		return
	var s := m as Sprite3D
	var r: Rect2 = _rect(n)
	if r.size == Vector2.ZERO:
		s.visible = false
		return
	var col: Color = n.self_modulate
	var node: Node = n
	while node is CanvasItem and node != surface.world:
		col *= (node as CanvasItem).modulate
		node = node.get_parent()
	s.visible = col.a > 0.4
	s.modulate = col * tint.lerp(Color.WHITE, 0.4 if _inside == null else 1.0)
	if n is Sprite2D:
		s.texture = n.texture
		s.hframes = n.hframes
		s.vframes = n.vframes
		s.frame = n.frame
		s.region_enabled = n.region_enabled
		s.region_rect = n.region_rect
	else:
		s.texture = _frame(n)
	s.flip_h = n.flip_h
	var scl: Vector2 = n.global_scale.abs()
	var center: Vector2 = n.global_transform * r.get_center()
	var flat: bool = n.z_index < 0
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED if flat else SpriteBase3D.ALPHA_CUT_DISCARD
	if flat:
		s.rotation_degrees = Vector3(-90, 0, 0)
		s.scale = Vector3(scl.x, scl.y, 1)
		s.position = Vector3(center.x / U, 0.02 + order * 0.001, center.y / U)
	else:
		s.scale = Vector3(scl.x, scl.y * 1.15, 1)
		s.position = Vector3(center.x / U, (feet - center.y) * 1.15 / U, feet / U + order * 0.002)
	if n is Sprite2D and n.texture != null and HOUSE_BEDS.has(n.texture.resource_path):
		_house_bed(s, n.texture.resource_path, r.size, center, feet)
