extends RefCounted
## Kulit luar Apollo dari kepingan tekstur asli (paket StarClan). Setiap kepingan adalah
## quad dengan UV penuh dari potongan ortografis. Koordinat lokal dari skrip asli
## (apollo_starclan_shell_3d.gd) dipetakan ke denah lambung yang ada.
const U := 32.0
const CX := 1345.5    ## pusat denah (x)
const CY := 552.0     ## pusat denah (z)
const OX := 0.35      ## pusat lokal x (buntut -6.25 .. kepala 6.95)
const SX := 178.0     ## piksel denah per satuan x (panjang ~2350 px)
const SZ := 138.0     ## piksel denah per satuan z (sayap ke z 5.2 tetap di dalam denah)
const YK := 0.62      ## tinggi dunia per satuan y; atap badan = 2.38 * YK
const DIR := "res://assets/art/ships/apollo_starclan_exterior/parts"
const GLOW_Y := 1.05

static func _w(p: Vector3) -> Vector3:
	return Vector3((CX + (p.x - OX) * SX) / U, p.y * YK, (CY + p.z * SZ) / U)

static func _mat(tex_name: String, cut := 0.45) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var path := "%s/%s.png" % [DIR, tex_name]
	if ResourceLoader.exists(path):
		m.albedo_texture = load(path)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = cut
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

static func _quad(parent: Node3D, node_name: String, tex_name: String, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, uv_min := Vector2(0, 0), uv_max := Vector2(1, 1), cut := 0.45) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts: Array[Vector3] = [_w(p0), _w(p1), _w(p2), _w(p3)]
	var n: Vector3 = (pts[2] - pts[0]).cross(pts[1] - pts[0]).normalized()
	var uvs := [Vector2(uv_min.x, uv_min.y), Vector2(uv_max.x, uv_min.y), Vector2(uv_max.x, uv_max.y), Vector2(uv_min.x, uv_max.y)]
	for idx in [0, 1, 2, 0, 2, 3]:
		st.set_normal(n)
		st.set_uv(uvs[idx])
		st.add_vertex(pts[idx])
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = st.commit()
	mi.material_override = _mat(tex_name, cut)
	parent.add_child(mi)

static func _group(root: Node3D, node_name: String) -> Node3D:
	var n := Node3D.new()
	n.name = node_name
	root.add_child(n)
	return n

## Bangun seluruh kulit. Mengembalikan Node3D induk; visibility diatur pemanggil.
static func build(root: Node3D) -> Node3D:
	var shell := _group(root, "StarClanShell")
	# BADAN
	var body := _group(shell, "Body")
	var xb0 := -4.2; var xb1 := 3.2; var yb0 := 0.0; var yb1 := 2.38; var zb := 2.75
	_quad(body, "body_top", "body_top", Vector3(xb0, yb1, -zb), Vector3(xb1, yb1, -zb), Vector3(xb1, yb1, zb), Vector3(xb0, yb1, zb))
	_quad(body, "body_bottom", "body_bottom", Vector3(xb0, yb0, zb), Vector3(xb1, yb0, zb), Vector3(xb1, yb0, -zb), Vector3(xb0, yb0, -zb))
	_quad(body, "body_left", "body_left", Vector3(xb0, yb1, zb), Vector3(xb1, yb1, zb), Vector3(xb1, yb0, zb), Vector3(xb0, yb0, zb))
	_quad(body, "body_right", "body_right_aligned", Vector3(xb1, yb1, -zb), Vector3(xb0, yb1, -zb), Vector3(xb0, yb0, -zb), Vector3(xb1, yb0, -zb))
	_quad(body, "bulk_f", "body_left", Vector3(xb1, yb1, -zb), Vector3(xb1, yb1, zb), Vector3(xb1, yb0, zb), Vector3(xb1, yb0, -zb), Vector2(0.72, 0.0), Vector2(0.98, 1.0))
	_quad(body, "bulk_r", "body_left", Vector3(xb0, yb1, zb), Vector3(xb0, yb1, -zb), Vector3(xb0, yb0, -zb), Vector3(xb0, yb0, zb), Vector2(0.02, 0.0), Vector2(0.28, 1.0))
	# KEPALA
	var head := _group(shell, "Head")
	var xh0 := 3.2; var xh1 := 6.95; var yh0 := 0.22; var yh1 := 2.02; var zh := 2.05
	_quad(head, "head_top", "head_top", Vector3(xh0, yh1, -zh), Vector3(xh1, yh1, -zh), Vector3(xh1, yh1, zh), Vector3(xh0, yh1, zh), Vector2.ZERO, Vector2.ONE, 0.35)
	_quad(head, "head_bottom", "head_bottom", Vector3(xh0, yh0, zh), Vector3(xh1, yh0, zh), Vector3(xh1, yh0, -zh), Vector3(xh0, yh0, -zh), Vector2.ZERO, Vector2.ONE, 0.35)
	_quad(head, "head_left", "head_left", Vector3(xh0, yh1, zh), Vector3(xh1, yh1, zh), Vector3(xh1, yh0, zh), Vector3(xh0, yh0, zh), Vector2.ZERO, Vector2.ONE, 0.35)
	_quad(head, "head_right", "head_right_aligned", Vector3(xh1, yh1, -zh), Vector3(xh0, yh1, -zh), Vector3(xh0, yh0, -zh), Vector3(xh1, yh0, -zh), Vector2.ZERO, Vector2.ONE, 0.35)
	_quad(head, "head_front", "head_front", Vector3(xh1 - 0.12, yh1, -zh * 0.96), Vector3(xh1 - 0.12, yh1, zh * 0.96), Vector3(xh1 - 0.12, yh0, zh * 0.96), Vector3(xh1 - 0.12, yh0, -zh * 0.96), Vector2.ZERO, Vector2.ONE, 0.32)
	# BUNTUT
	var tail := _group(shell, "Tail")
	var xt0 := -6.25; var xt1 := -4.2; var yt0 := 0.22; var yt1 := 2.08; var zt := 1.92
	_quad(tail, "tail_top", "tail_top", Vector3(xt0, yt1, -zt), Vector3(xt1, yt1, -zt), Vector3(xt1, yt1, zt), Vector3(xt0, yt1, zt))
	_quad(tail, "tail_bottom", "tail_bottom", Vector3(xt0, yt0, zt), Vector3(xt1, yt0, zt), Vector3(xt1, yt0, -zt), Vector3(xt0, yt0, -zt))
	_quad(tail, "tail_left", "tail_left", Vector3(xt0, yt1, zt), Vector3(xt1, yt1, zt), Vector3(xt1, yt0, zt), Vector3(xt0, yt0, zt))
	_quad(tail, "tail_right", "tail_right_aligned", Vector3(xt1, yt1, -zt), Vector3(xt0, yt1, -zt), Vector3(xt0, yt0, -zt), Vector3(xt1, yt0, -zt))
	_quad(tail, "tail_back", "tail_back", Vector3(xt0, yt1, zt), Vector3(xt0, yt1, -zt), Vector3(xt0, yt0, -zt), Vector3(xt0, yt0, zt))
	# SAYAP (atas, bawah, tepi)
	var wings := _group(shell, "Wings")
	var yt := 1.08; var yb := 0.80
	for s in [1.0, -1.0]:
		var tag := "stbd" if s > 0 else "port"
		var a: float = 2.72 * s; var b: float = 5.20 * s
		var ta := "wing_%s_top" % tag; var ba := "wing_%s_bottom" % tag
		if s > 0:
			_quad(wings, ta, ta, Vector3(-4.2, yt, a), Vector3(-0.1, yt, a), Vector3(-0.1, yt, b), Vector3(-4.2, yt, b), Vector2.ZERO, Vector2.ONE, 0.35)
			_quad(wings, ba, ba, Vector3(-4.2, yb, b), Vector3(-0.1, yb, b), Vector3(-0.1, yb, a), Vector3(-4.2, yb, a), Vector2.ZERO, Vector2.ONE, 0.35)
			_quad(wings, "wing_le_" + tag, "wing_edge", Vector3(-0.1, yt, a), Vector3(-2.15, yt, 5.18), Vector3(-2.15, yb, 5.18), Vector3(-0.1, yb, a))
			_quad(wings, "wing_te_" + tag, "wing_edge", Vector3(-3.55, yt, 5.18), Vector3(-4.2, yt, a), Vector3(-4.2, yb, a), Vector3(-3.55, yb, 5.18))
		else:
			_quad(wings, ta, ta, Vector3(-4.2, yt, b), Vector3(-0.1, yt, b), Vector3(-0.1, yt, a), Vector3(-4.2, yt, a), Vector2.ZERO, Vector2.ONE, 0.35)
			_quad(wings, ba, ba, Vector3(-4.2, yb, a), Vector3(-0.1, yb, a), Vector3(-0.1, yb, b), Vector3(-4.2, yb, b), Vector2.ZERO, Vector2.ONE, 0.35)
			_quad(wings, "wing_le_" + tag, "wing_edge", Vector3(-2.15, yt, -5.18), Vector3(-0.1, yt, a), Vector3(-0.1, yb, a), Vector3(-2.15, yb, -5.18))
			_quad(wings, "wing_te_" + tag, "wing_edge", Vector3(-4.2, yt, a), Vector3(-3.55, yt, -5.18), Vector3(-3.55, yb, -5.18), Vector3(-4.2, yb, a))
	# TIGA THRUSTER + CAHAYA
	var thr := _group(shell, "Thrusters")
	for tz in [-0.98, 0.0, 0.98]:
		var cyl := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.36 * 0.5; cm.bottom_radius = 0.48 * 0.5; cm.height = 1.65 * SX / U * 0.5; cm.radial_segments = 10
		cyl.mesh = cm
		cyl.rotation_degrees = Vector3(0, 0, 90)
		cyl.position = _w(Vector3(-7.025, GLOW_Y, tz))
		cyl.material_override = _mat("thruster_side", 0.5)
		thr.add_child(cyl)
		var glow := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(0.56, 0.56)
		glow.mesh = qm
		glow.position = _w(Vector3(-7.89, GLOW_Y, tz))
		glow.rotation_degrees = Vector3(0, -90, 0)
		var gm := StandardMaterial3D.new()
		gm.albedo_color = Color(0.45, 0.85, 1.0, 0.88)
		gm.emission_enabled = true
		gm.emission = Color(0.35, 0.85, 1.0)
		gm.emission_energy_multiplier = 2.4
		gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		gm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		glow.material_override = gm
		thr.add_child(glow)
	return shell
