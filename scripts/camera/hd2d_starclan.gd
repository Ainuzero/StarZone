extends RefCounted
## Kulit luar Apollo (StarClan) — versi bersih & presisi.
## Perbaikan utama dibanding versi sebelumnya:
## 1) Menghapus quad sayap `wing_le`/`wing_te` yang salah sudut (penyebab segitiga putih di belakang sayap).
## 2) Memastikan orientasi UV sayap kiri (port) & kanan (stbd) sesuai bounding-box alpha asli PNG.
## 3) Mengganti quad `thruster_side.png` (yang berisi 3 nosel bertumpuk vertikal dan sempat melar jadi 6 duri)
##    dengan 3 nosel roket 3D metallic bergaya Apollo + ring tembaga + pendaran biru rapi.
## 4) Menutup sekat depan/belakang badan dengan warna abu-baja retro-NASA yang bersih (tanpa potongan UV acak).
## 5) Mengangkat atap kulit sedikit di atas bidang lantai & menonaktifkan shading agar warna tetap tajam/netral.

const U := 32.0
const CX := 1345.5    ## pusat denah (x)
const CY := 552.0     ## pusat denah (z)
const OX := 0.35      ## pusat lokal x (buntut -6.25 .. kepala 6.95)
const SX := 148.0     ## piksel denah per satuan x (seragam dengan SZ)
const SZ := 148.0     ## piksel denah per satuan z (kx = kz = 4.625)
const YK := 3.05      ## tinggi proporsional retro-NASA (sleek 3D, hindari double-box)
const Y_LIFT := 0.05  ## angkat tipis agar bebas z-fighting terhadap bidang dasar
const DIR := "res://assets/art/ships/apollo_starclan_exterior/parts"

const COL_METAL_DARK := Color(0.24, 0.28, 0.34)
const COL_METAL_MID := Color(0.42, 0.47, 0.54)
const COL_HULL_CORE := Color(0.20, 0.24, 0.30)
const COL_NOZZLE_INNER := Color(0.08, 0.11, 0.17)
const COL_COPPER := Color(0.76, 0.46, 0.26)
const COL_GLOW := Color(0.32, 0.72, 1.0, 0.85)


static func _w(p: Vector3) -> Vector3:
	return Vector3((CX + (p.x - OX) * SX) / U, p.y * YK + Y_LIFT, (CY + p.z * SZ) / U)


static func _mat_tex(tex_name: String, cut := 0.45, priority := 4) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	var path := "%s/%s.png" % [DIR, tex_name]
	if ResourceLoader.exists(path):
		m.albedo_texture = load(path)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = cut
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	return m


static func _mat_col(color: Color, priority := 3) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


static func _quad(
	parent: Node3D,
	node_name: String,
	mat: Material,
	p0: Vector3,
	p1: Vector3,
	p2: Vector3,
	p3: Vector3,
	uv0 := Vector2(0, 0),
	uv1 := Vector2(1, 0),
	uv2 := Vector2(1, 1),
	uv3 := Vector2(0, 1)
) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts: Array[Vector3] = [_w(p0), _w(p1), _w(p2), _w(p3)]
	var n: Vector3 = (pts[2] - pts[0]).cross(pts[1] - pts[0]).normalized()
	var uvs := [uv0, uv1, uv2, uv3]
	for idx in [0, 1, 2, 0, 2, 3]:
		st.set_normal(n)
		st.set_uv(uvs[idx])
		st.add_vertex(pts[idx])
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = st.commit()
	mi.material_override = mat
	parent.add_child(mi)
	return mi


static func _quad_tex(
	parent: Node3D,
	node_name: String,
	tex_name: String,
	p0: Vector3,
	p1: Vector3,
	p2: Vector3,
	p3: Vector3,
	cut := 0.45,
	priority := 4
) -> MeshInstance3D:
	return _quad(parent, node_name, _mat_tex(tex_name, cut, priority), p0, p1, p2, p3)


static func _group(root: Node3D, node_name: String) -> Node3D:
	var n := Node3D.new()
	n.name = node_name
	root.add_child(n)
	return n


static func _add_core(parent: Node3D, node_name: String, p_min: Vector3, p_max: Vector3, mat: Material) -> void:
	var a := _w(p_min)
	var b := _w(p_max)
	var bm := BoxMesh.new()
	bm.size = Vector3(absf(b.x - a.x), absf(b.y - a.y), absf(b.z - a.z))
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = bm
	mi.position = (a + b) * 0.5
	mi.material_override = mat
	parent.add_child(mi)


static func _add_apollo_nozzle(parent: Node3D, idx: int, tz: float) -> void:
	var holder := _group(parent, "nozzle_%d" % idx)
	holder.position = _w(Vector3(-6.26, 1.15, tz))
	# Skala 1:1 karena YK sudah seragam dengan SX/SZ (tail_back tinggi 8.60 satuan dunia)
	holder.scale = Vector3.ONE
	var mat_bell := _mat_col(COL_METAL_DARK, 3)
	var mat_rim := _mat_col(COL_METAL_MID, 3)
	var mat_inner := _mat_col(COL_NOZZLE_INNER, 4)
	var mat_copper := _mat_col(COL_COPPER, 4)

	# Pangkal / housing mesin (menempel rapat ke tail_back)
	var mount := CylinderMesh.new()
	mount.top_radius = 0.28 * 3.8
	mount.bottom_radius = 0.31 * 3.8
	mount.height = 1.65
	mount.radial_segments = 10
	var m_mi := MeshInstance3D.new()
	m_mi.mesh = mount
	m_mi.material_override = mat_rim
	m_mi.rotation_degrees = Vector3(0, 0, -90)
	m_mi.position = Vector3(-0.75, 0, 0)
	holder.add_child(m_mi)

	# Pipa / ring aksen tembaga di leher nosel
	var ring := CylinderMesh.new()
	ring.top_radius = 0.32 * 3.8
	ring.bottom_radius = 0.32 * 3.8
	ring.height = 0.38
	ring.radial_segments = 10
	var r_mi := MeshInstance3D.new()
	r_mi.mesh = ring
	r_mi.material_override = mat_copper
	r_mi.rotation_degrees = Vector3(0, 0, -90)
	r_mi.position = Vector3(-1.35, 0, 0)
	holder.add_child(r_mi)

	# Corong bell utama (melebar ke belakang -X)
	var bell := CylinderMesh.new()
	bell.top_radius = 0.26 * 3.8
	bell.bottom_radius = 0.44 * 3.8
	bell.height = 3.1
	bell.radial_segments = 10
	var b_mi := MeshInstance3D.new()
	b_mi.mesh = bell
	b_mi.material_override = mat_bell
	b_mi.rotation_degrees = Vector3(0, 0, -90)
	b_mi.position = Vector3(-3.0, 0, 0)
	holder.add_child(b_mi)

	# Ring bibir ujung nosel
	var lip := CylinderMesh.new()
	lip.top_radius = 0.45 * 3.8
	lip.bottom_radius = 0.45 * 3.8
	lip.height = 0.32
	lip.radial_segments = 10
	var l_mi := MeshInstance3D.new()
	l_mi.mesh = lip
	l_mi.material_override = mat_rim
	l_mi.rotation_degrees = Vector3(0, 0, -90)
	l_mi.position = Vector3(-4.48, 0, 0)
	holder.add_child(l_mi)

	# Bagian dalam corong gelap (biar kelihatan berongga, bukan silinder padat)
	var core := CylinderMesh.new()
	core.top_radius = 0.35 * 3.8
	core.bottom_radius = 0.35 * 3.8
	core.height = 0.14
	core.radial_segments = 10
	var c_mi := MeshInstance3D.new()
	c_mi.mesh = core
	c_mi.material_override = mat_inner
	c_mi.rotation_degrees = Vector3(0, 0, -90)
	c_mi.position = Vector3(-4.62, 0, 0)
	holder.add_child(c_mi)

	# Pendaran biru lembut di mulut nosel (tegak keluar -X + silang horizontal)
	var glow := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(2.6, 2.6)
	glow.mesh = qm
	glow.position = Vector3(-5.0, 0, 0)
	glow.rotation_degrees = Vector3(0, 90, 0)
	var gm := StandardMaterial3D.new()
	var glow_path := "%s/engine_glow.png" % DIR
	if ResourceLoader.exists(glow_path):
		gm.albedo_texture = load(glow_path)
	gm.albedo_color = COL_GLOW
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	glow.material_override = gm
	holder.add_child(glow)
	var glow_h := MeshInstance3D.new()
	glow_h.mesh = qm
	glow_h.position = Vector3(-5.0, 0, 0)
	glow_h.rotation_degrees = Vector3(-90, 0, 0)
	glow_h.material_override = gm
	holder.add_child(glow_h)


## Bangun seluruh kulit luar Apollo. Mengembalikan Node3D induk; visibility diatur pemanggil.
static func build(root: Node3D) -> Node3D:
	var shell := _group(root, "StarClanShell")
	var mat_bulk := _mat_col(COL_METAL_DARK, 3)
	var mat_core := _mat_col(COL_HULL_CORE, 2)

	# 1. BADAN UTAMA
	var body := _group(shell, "Body")
	var xb0 := -4.2; var xb1 := 3.2; var yb0 := 0.0; var yb1 := 2.38; var zb := 2.75
	_add_core(body, "body_core", Vector3(xb0 + 0.04, yb0 + 0.03, -zb + 0.04), Vector3(xb1 - 0.04, yb1 - 0.03, zb - 0.04), mat_core)
	_quad_tex(body, "body_top", "body_top", Vector3(xb0, yb1, -zb), Vector3(xb1, yb1, -zb), Vector3(xb1, yb1, zb), Vector3(xb0, yb1, zb), 0.22, 5)
	_quad_tex(body, "body_bottom", "body_bottom", Vector3(xb0, yb0, zb), Vector3(xb1, yb0, zb), Vector3(xb1, yb0, -zb), Vector3(xb0, yb0, -zb), 0.22, 3)
	_quad_tex(body, "body_left", "body_left", Vector3(xb0, yb1, zb), Vector3(xb1, yb1, zb), Vector3(xb1, yb0, zb), Vector3(xb0, yb0, zb), 0.22, 4)
	_quad_tex(body, "body_right", "body_right_aligned", Vector3(xb1, yb1, -zb), Vector3(xb0, yb1, -zb), Vector3(xb0, yb0, -zb), Vector3(xb1, yb0, -zb), 0.22, 4)
	# Sekat depan & belakang warna baja solid agar tidak ada tekstur UV melar
	_quad(body, "bulk_f", mat_bulk, Vector3(xb1, yb1, -zb), Vector3(xb1, yb1, zb), Vector3(xb1, yb0, zb), Vector3(xb1, yb0, -zb))
	_quad(body, "bulk_r", mat_bulk, Vector3(xb0, yb1, zb), Vector3(xb0, yb1, -zb), Vector3(xb0, yb0, -zb), Vector3(xb0, yb0, zb))

	# 2. KEPALA / KOKPIT
	var head := _group(shell, "Head")
	var xh0 := 3.2; var xh1 := 6.95; var yh0 := 0.22; var yh1 := 2.02; var zh := 2.05
	_add_core(head, "head_core", Vector3(xh0 - 0.06, yh0 + 0.03, -zh + 0.05), Vector3(xh1 - 0.06, yh1 - 0.03, zh - 0.05), mat_core)
	_quad_tex(head, "head_top", "head_top", Vector3(xh0, yh1, -zh), Vector3(xh1, yh1, -zh), Vector3(xh1, yh1, zh), Vector3(xh0, yh1, zh), 0.22, 5)
	_quad_tex(head, "head_bottom", "head_bottom", Vector3(xh0, yh0, zh), Vector3(xh1, yh0, zh), Vector3(xh1, yh0, -zh), Vector3(xh0, yh0, -zh), 0.22, 3)
	_quad_tex(head, "head_left", "head_left", Vector3(xh0, yh1, zh), Vector3(xh1, yh1, zh), Vector3(xh1, yh0, zh), Vector3(xh0, yh0, zh), 0.22, 4)
	_quad_tex(head, "head_right", "head_right_aligned", Vector3(xh1, yh1, -zh), Vector3(xh0, yh1, -zh), Vector3(xh0, yh0, -zh), Vector3(xh1, yh0, -zh), 0.22, 4)
	_quad_tex(head, "head_front", "head_front", Vector3(xh1, yh1, -zh * 0.96), Vector3(xh1, yh1, zh * 0.96), Vector3(xh1, yh0, zh * 0.96), Vector3(xh1, yh0, -zh * 0.96), 0.22, 4)

	# 3. BUNTUT / RUANG MESIN
	var tail := _group(shell, "Tail")
	var xt0 := -6.25; var xt1 := -4.2; var yt0 := 0.22; var yt1 := 2.08; var zt := 1.92
	_add_core(tail, "tail_core", Vector3(xt0 + 0.04, yt0 + 0.03, -zt + 0.05), Vector3(xt1 + 0.06, yt1 - 0.03, zt - 0.05), mat_core)
	_quad_tex(tail, "tail_top", "tail_top", Vector3(xt0, yt1, -zt), Vector3(xt1, yt1, -zt), Vector3(xt1, yt1, zt), Vector3(xt0, yt1, zt), 0.22, 5)
	_quad_tex(tail, "tail_bottom", "tail_bottom", Vector3(xt0, yt0, zt), Vector3(xt1, yt0, zt), Vector3(xt1, yt0, -zt), Vector3(xt0, yt0, -zt), 0.22, 3)
	_quad_tex(tail, "tail_left", "tail_left", Vector3(xt0, yt1, zt), Vector3(xt1, yt1, zt), Vector3(xt1, yt0, zt), Vector3(xt0, yt0, zt), 0.22, 4)
	_quad_tex(tail, "tail_right", "tail_right_aligned", Vector3(xt1, yt1, -zt), Vector3(xt0, yt1, -zt), Vector3(xt0, yt0, -zt), Vector3(xt1, yt0, -zt), 0.22, 4)
	_quad_tex(tail, "tail_back", "tail_back", Vector3(xt0, yt1, zt), Vector3(xt0, yt1, -zt), Vector3(xt0, yt0, -zt), Vector3(xt0, yt0, zt), 0.22, 4)

	# 4. SAYAP (tanpa slab segitiga wing_edge yang sebelumnya salah posisi!)
	# Verifikasi orientasi alpha PNG asli (621x307):
	# - wing_stbd_top: pangkal lebar di v=0 (atas), ujung runcing di v=1 (bawah)
	# - wing_port_top: ujung runcing di v=0 (atas), pangkal lebar di v=1 (bawah)
	var wings := _group(shell, "Wings")
	var w_yt := 1.12; var w_yb := 1.02; var w_x0 := -4.05; var w_x1 := 0.05
	var zr := 2.68; var zt_tip := 5.18
	# Starboard (+Z, sisi bawah layar)
	_quad_tex(wings, "wing_stbd_top", "wing_stbd_top",
		Vector3(w_x0, w_yt, zr), Vector3(w_x1, w_yt, zr),
		Vector3(w_x1, w_yt, zt_tip), Vector3(w_x0, w_yt, zt_tip), 0.40, 5)
	_quad_tex(wings, "wing_stbd_bottom", "wing_stbd_top",
		Vector3(w_x0, w_yb, zt_tip), Vector3(w_x1, w_yb, zt_tip),
		Vector3(w_x1, w_yb, zr), Vector3(w_x0, w_yb, zr), 0.40, 3)
	# Port (-Z, sisi atas layar)
	_quad_tex(wings, "wing_port_top", "wing_port_top",
		Vector3(w_x0, w_yt, -zt_tip), Vector3(w_x1, w_yt, -zt_tip),
		Vector3(w_x1, w_yt, -zr), Vector3(w_x0, w_yt, -zr), 0.40, 5)
	_quad_tex(wings, "wing_port_bottom", "wing_port_top",
		Vector3(w_x0, w_yb, -zr), Vector3(w_x1, w_yb, -zr),
		Vector3(w_x1, w_yb, -zt_tip), Vector3(w_x0, w_yb, -zt_tip), 0.40, 3)

	# 5. TIGA NOSEL BELAKANG (3D metallic Apollo + ring tembaga + pendaran biru)
	var thr := _group(shell, "Thrusters")
	var tz_list := [-1.02, 0.0, 1.02]
	for i in tz_list.size():
		_add_apollo_nozzle(thr, i, tz_list[i])

	return shell
