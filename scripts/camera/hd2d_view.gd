extends Node
## Cermin 3D dari dunia 2D: tanah = tekstur viewport, sprite = papan tegak, rumah = bidang 3D.
const U := 32.0          ## piksel per satuan 3D (1 ubin)
const PITCH := 35.0
const DIST := 21.0
const GROUND_PX := 1024
const POST := """
shader_type canvas_item;
void fragment() {
	float blur = smoothstep(0.16, 0.5, abs(UV.y - 0.56)) * 2.2;
	vec2 px = TEXTURE_PIXEL_SIZE * blur;
	vec3 c = texture(TEXTURE, UV).rgb * 2.0;
	for (int i = 0; i < 8; i++) {
		float a = float(i) * 0.785398;
		c += texture(TEXTURE, UV + vec2(cos(a), sin(a)) * px).rgb;
	}
	c /= 10.0;
	c = mix(c, c * vec3(1.10, 1.0, 0.90), 0.6);
	c = (c - 0.5) * 1.08 + 0.5;
	c *= 1.0 - smoothstep(0.35, 0.85, distance(UV, vec2(0.5))) * 0.55;
	COLOR = vec4(c, 1.0);
}
"""

var surface: Node
var on := true
var _ground := SubViewport.new()
var _view := SubViewport.new()
var _screen := CanvasLayer.new()
var _plane := MeshInstance3D.new()
var _cam := Camera3D.new()
var _far := Node3D.new()
var _root := Node3D.new()
var _mirrors := {}
var _houses := {}
var _glow_tex: GradientTexture2D
var _arrow := Label3D.new()

func _ready() -> void:
	_ground.size = Vector2i(GROUND_PX, GROUND_PX)
	_ground.world_2d = surface.get_world_2d()
	_ground.canvas_cull_mask = 1
	_ground.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_ground)
	_view.own_world_3d = true
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_view)
	_view.add_child(_root)
	_build_env()
	var quad := PlaneMesh.new()
	var mat := _material(_ground.get_texture())
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	quad.material = mat
	_plane.mesh = quad
	_root.add_child(_plane)
	_cam.fov = 32.0
	_cam.rotation_degrees = Vector3(-PITCH, 0, 0)
	_root.add_child(_cam)
	_arrow.text = "▲"
	_arrow.modulate = Color(1.0, 0.85, 0.2)
	_arrow.font_size = 64
	_arrow.pixel_size = 0.01
	_root.add_child(_arrow)
	_screen.layer = 0
	add_child(_screen)
	var rect := TextureRect.new()
	rect.texture = _view.get_texture()
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = POST
	var sm := ShaderMaterial.new()
	sm.shader = shader
	rect.material = sm
	_screen.add_child(rect)
	_build_button()
	_apply(true)

func _build_env() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.12, 0.10, 0.28)
	sky_mat.sky_horizon_color = Color(0.52, 0.34, 0.55)
	sky_mat.ground_horizon_color = Color(0.52, 0.34, 0.55)
	sky_mat.ground_bottom_color = Color(0.12, 0.10, 0.22)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 26.0
	env.fog_depth_end = 50.0
	env.fog_light_color = Color(0.40, 0.28, 0.50)
	env.fog_sky_affect = 0.0
	env.glow_enabled = true
	env.glow_intensity = 0.6
	env.glow_bloom = 0.08
	env.glow_hdr_threshold = 0.9
	var we := WorldEnvironment.new()
	we.environment = env
	_root.add_child(we)
	# Parallax: dua lapis bukit jauh.
	_root.add_child(_far)
	for layer in 2:
		var hills := Node3D.new()
		_far.add_child(hills)
		var mat := _material(null)
		mat.albedo_color = Color(0.20, 0.17, 0.36).darkened(layer * 0.25)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(-10, 11):
			var x := i * 7.0 + layer * 3.5
			var h := 5.0 - layer * 1.8 + absi(i * 7 % 4)
			for p in [Vector3(x - 6, -2, 0), Vector3(x, h, 0), Vector3(x + 6, -2, 0)]:
				st.add_vertex(p + Vector3(0, 0, layer * 4.0))
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = mat
		hills.add_child(mi)
	_glow_tex = GradientTexture2D.new()
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(0, 0, 0, 0))
	_glow_tex.gradient = g
	_glow_tex.fill = GradientTexture2D.FILL_RADIAL
	_glow_tex.fill_from = Vector2(0.5, 0.5)
	_glow_tex.fill_to = Vector2(1.0, 0.5)

func _material(tex: Texture2D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.albedo_texture = tex
	return m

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
	var bit := 2 if on else 1
	surface.world.visibility_layer = bit
	if surface._pod != null:
		surface._pod.visibility_layer = bit
	var mode := SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	_ground.render_target_update_mode = mode
	_view.render_target_update_mode = mode

func _process(_delta: float) -> void:
	if not on or surface.player == null:
		return
	var size := Vector2i(get_viewport().get_visible_rect().size)
	if _view.size != size:
		_view.size = size
	var zoom: float = surface.player.camera.zoom.x
	var pull := clampf(ZoomCamera.NORMAL / zoom, 0.6, 4.0)
	var c: Vector2 = surface.player.global_position
	var span := 1280.0 * maxf(1.0, pull)
	var k := GROUND_PX / span
	_ground.canvas_transform = Transform2D(0.0, Vector2(k, k), 0.0, Vector2(GROUND_PX, GROUND_PX) * 0.5 - c * k)
	_plane.position = Vector3(c.x / U, 0, c.y / U)
	(_plane.mesh as PlaneMesh).size = Vector2(span, span) / U
	var a := deg_to_rad(PITCH)
	_cam.position = Vector3(c.x / U, 0.8, c.y / U) + Vector3(0, sin(a), cos(a)) * DIST * pull
	_far.position = Vector3(c.x / U, 0, c.y / U - 30.0 * pull)
	_far.get_child(0).position.x = -fposmod(c.x / U * 0.15, 7.0)
	_far.get_child(1).position.x = -fposmod(c.x / U * 0.30, 7.0)
	var dir: Vector2 = surface.guide.direction
	_arrow.visible = dir.length() > 96.0
	var at := (c + dir.normalized() * 42.0) / U
	_arrow.position = Vector3(at.x, 0.08, at.y)
	_arrow.rotation = Vector3(-PI / 2.0, -dir.angle() - PI / 2.0, 0)
	var tint := Color.WHITE
	for child in surface.get_children():
		var m: Variant = child.get("_modulate")
		if m is CanvasModulate:
			tint = m.color
	var seen := {}
	for top in surface.world.get_children():
		_mirror_group(top, tint, seen)
	if surface._pod != null:
		_mirror_group(surface._pod, tint, seen)
	for id in _mirrors.keys():
		if not seen.has(id):
			_mirrors[id].queue_free()
			_mirrors.erase(id)
	_sync_houses(tint)

func _collect(n: Node, out: Array) -> void:
	if n is CanvasItem and not n.visible:
		return
	if n is Sprite2D or n is AnimatedSprite2D or n is Label or n is PointLight2D:
		out.append(n)
	for child in n.get_children():
		_collect(child, out)

## Semua sprite dalam satu benda memakai garis kaki yang sama agar urutan lapisannya benar.
func _mirror_group(top: Node, tint: Color, seen: Dictionary) -> void:
	var items := []
	_collect(top, items)
	var feet := -INF
	for n in items:
		if n is Sprite2D or n is AnimatedSprite2D:
			feet = maxf(feet, (n.global_transform * _rect(n)).end.y)
	var order := 0
	for n in items:
		var id: int = n.get_instance_id()
		seen[id] = true
		if not _mirrors.has(id):
			_mirrors[id] = _make(n)
			_root.add_child(_mirrors[id])
		order += 1
		_update(n, _mirrors[id], feet, order, tint)

func _rect(n: Node) -> Rect2:
	if n is Sprite2D:
		return n.get_rect() if n.texture != null else Rect2()
	var t := _frame(n)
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
		var glow := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(5, 4)
		var m := _material(_glow_tex)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.albedo_color = Color(1.0, 0.65, 0.3, 0.28)
		q.material = m
		glow.mesh = q
		return glow
	if n is Label:
		var l := Label3D.new()
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.pixel_size = 1.2 / U
		l.font_size = 11
		l.outline_size = 4
		return l
	var s := Sprite3D.new()
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	# Bangunan diberi tebal: salinan gelap berlapis ke belakang.
	if n is Sprite2D and n.texture != null and n.z_index >= 0:
		var path: String = n.texture.resource_path
		var ts: Vector2 = n.texture.get_size()
		if ("/house/" in path or "/kota/" in path) and ts.x >= 96.0 and ts.y >= 96.0:
			for i in range(1, 13):
				var copy := Sprite3D.new()
				copy.texture = n.texture
				copy.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
				copy.pixel_size = 1.0 / U
				copy.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
				copy.modulate = Color(0.55, 0.48, 0.55)
				copy.position.z = -i * minf(ts.x * 0.4, 96.0) / U / 12.0
				s.add_child(copy)
	return s

func _update(n: Node, m: Node3D, feet: float, order: int, tint: Color) -> void:
	if n is PointLight2D:
		m.position = Vector3(n.global_position.x / U, 1.2, n.global_position.y / U + 0.6)
		return
	if n is Label:
		var p: Vector2 = n.get_global_rect().get_center()
		m.text = n.text
		m.position = Vector3(p.x / U, 0.3, p.y / U)
		return
	var s := m as Sprite3D
	var r := _rect(n)
	if r.size == Vector2.ZERO:
		s.visible = false
		return
	var col: Color = n.self_modulate
	var p_node: Node = n
	while p_node is CanvasItem and p_node != surface.world:
		col *= (p_node as CanvasItem).modulate
		p_node = p_node.get_parent()
	s.visible = col.a > 0.4
	s.modulate = col * tint.lerp(Color.WHITE, 0.4)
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
	s.pixel_size = 1.0 / U
	if flat:
		s.rotation_degrees = Vector3(-90, 0, 0)
		s.scale = Vector3(scl.x, scl.y, 1)
		s.position = Vector3(center.x / U, 0.02 + order * 0.001, center.y / U)
	else:
		s.scale = Vector3(scl.x, scl.y * 1.15, 1)
		s.position = Vector3(center.x / U, (feet - center.y) * 1.15 / U, feet / U + order * 0.002)

## Rumah modular (akademi, istana, dll.) dibangun sebagai dinding dan atap 3D sungguhan.
func _sync_houses(tint: Color) -> void:
	var seen := {}
	for town in surface.towns.values():
		for h in town.houses:
			if h.get("_front") == null:
				continue
			var id: int = h.get_instance_id()
			seen[id] = true
			if not _houses.has(id):
				_houses[id] = _build_house(h)
			_houses[id].get_child(1).visible = not h.is_inside
	for id in _houses.keys():
		if not seen.has(id):
			_houses[id].queue_free()
			_houses.erase(id)

func _face(parent: Node3D, tex: Texture2D, pts: Array, shade: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var normal: Vector3 = (pts[1] - pts[0]).cross(pts[2] - pts[0]).normalized().abs()
	for i in range(1, pts.size() - 1):
		for j in [0, i, i + 1]:
			var v: Vector3 = pts[j]
			var uv := Vector2(v.x, -v.y)
			if normal.y > 0.5:
				uv = Vector2(v.x, v.z)
			elif normal.x > 0.5:
				uv = Vector2(v.z, -v.y)
			st.set_uv(uv)
			st.add_vertex(v)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var mat := _material(tex)
	mat.albedo_color = Color(shade, shade, shade)
	mi.material_override = mat
	parent.add_child(mi)

func _build_house(h: Node) -> Node3D:
	var spec: Array = h.SPECS[h.art]
	var lower: Texture2D = load(h.ART % spec[2])
	var upper: Texture2D = load(h.ART % spec[3])
	var roof: Texture2D = load(h.ART % spec[4])
	var floor_tex: Texture2D = load(h.ART % "lantai")
	var x: float = spec[0] / U / 2.0
	var d: float = spec[1] / U
	var door: float = h.DOOR / U / 2.0
	var house := Node3D.new()
	house.position = Vector3(h.at.x / U, 0, h.at.y / U)
	_root.add_child(house)
	var back := Node3D.new()  # lantai, dinding belakang dan samping: selalu terlihat
	var front := Node3D.new()  # depan dan atap: disembunyikan saat di dalam
	house.add_child(back)
	house.add_child(front)
	_face(back, floor_tex, [Vector3(-x, 0.03, 0), Vector3(x, 0.03, 0), Vector3(x, 0.03, -d), Vector3(-x, 0.03, -d)], 0.9)
	_face(back, upper, [Vector3(-x, 0, -d), Vector3(x, 0, -d), Vector3(x, 2, -d), Vector3(-x, 2, -d)], 0.7)
	for sx in [-x, x]:
		_face(back, lower, [Vector3(sx, 0, 0), Vector3(sx, 0, -d), Vector3(sx, 1, -d), Vector3(sx, 1, 0)], 0.6)
		_face(back, upper, [Vector3(sx, 1, 0), Vector3(sx, 1, -d), Vector3(sx, 2, -d), Vector3(sx, 2, 0)], 0.6)
	for side in [[-x, -door], [door, x]]:
		_face(front, lower, [Vector3(side[0], 0, 0), Vector3(side[1], 0, 0), Vector3(side[1], 1, 0), Vector3(side[0], 1, 0)], 1.0)
		_face(front, upper, [Vector3(side[0], 1, 0), Vector3(side[1], 1, 0), Vector3(side[1], 2, 0), Vector3(side[0], 2, 0)], 1.0)
	_face(front, upper, [Vector3(-door, 1.45, 0), Vector3(door, 1.45, 0), Vector3(door, 2, 0), Vector3(-door, 2, 0)], 1.0)
	var ridge: float = 2.0 + spec[0] * 0.3 / U
	_face(front, upper, [Vector3(-x, 2, 0), Vector3(x, 2, 0), Vector3(0, ridge, 0)], 0.95)
	for sx in [-1.0, 1.0]:
		_face(front, roof, [Vector3(sx * (x + 0.25), 1.85, 0.25), Vector3(0, ridge + 0.04, 0.25), Vector3(0, ridge + 0.04, -d - 0.25), Vector3(sx * (x + 0.25), 1.85, -d - 0.25)], 1.0 if sx < 0 else 0.72)
	var window: Texture2D = load(h.ART % "jendela")
	for wx in [-x + 1.0, x - 1.0]:
		var w := Sprite3D.new()
		w.texture = window
		w.pixel_size = 1.0 / U
		w.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		w.modulate = Color(1.5, 1.25, 0.9)
		w.position = Vector3(wx, 1.35, 0.02)
		front.add_child(w)
	return house
