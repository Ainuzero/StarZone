extends RefCounted
## Kulit luar kapal dari kepingan sisi (teknik rakit faceted). Dibangun sekali sebagai
## MeshInstance3D per bagian, memakai vertex bersama sehingga tanpa celah.
## Koordinat lokal mengikuti apollo_faceted_modular_3d.gd lalu diskalakan ke denah
## (piksel apollo01_shell) agar panjang, lebar, dan tempat pas dengan lambung 2D.
const CX := 1345.5   ## pusat denah lambung (x)
const CY := 552.0    ## pusat denah lambung (z)
const CENTER_X := 0.475
const S := 173.0     ## piksel denah per satuan lokal (panjang kapal = 2347 px)
const YK := 0.72     ## skala tinggi (satuan dunia per satuan lokal)
const U := 32.0
## Gambar kulit asli (apollo01_exterior.png) dipasang di posisi dan skala sprite lambung 2D.
const TEX_W := 2316.0
const TEX_H := 1346.0
const HULL_X := 1286.5
const HULL_Y := 552.5
const HULL_SCALE := 1.0672
static var _tex: Texture2D
static var _tex_mat: StandardMaterial3D

static func _uv(p: Vector3) -> Vector2:
	var px := p.x * U
	var pz := p.z * U
	return Vector2((px - HULL_X) / (TEX_W * HULL_SCALE) + 0.5, (pz - HULL_Y) / (TEX_H * HULL_SCALE) + 0.5)

static func _p(x: float, y: float, z: float) -> Vector3:
	return Vector3((CX + (x - CENTER_X) * S) / U, y * YK, (CY + z * S) / U)

static func _mat(c: Color, glass := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.55
	m.metallic = 0.15 if not glass else 0.4
	m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	# Sedikit cahaya sendiri supaya sisi kapal tetap terbaca saat malam.
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 0.22
	return m

static func _panel(parent: Node3D, node_name: String, mat: Material, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := (c - a).cross(b - a).normalized()
	# Bagian atas (menghadap ke atas) dan bukan kaca memakai gambar kulit asli.
	var textured := n.y > 0.6 and mat != _glass_mat and _tex_mat != null
	if textured:
		mat = _tex_mat
	for v in [a, b, c, a, c, d]:
		st.set_normal(n)
		if textured:
			st.set_uv(_uv(v))
		st.add_vertex(v)
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = st.commit()
	mi.material_override = mat
	parent.add_child(mi)

## Kepingan lokal: [nama, warna, [4 titik]] dengan titik (x, y, z) lokal. Kelompok memakai warna sama.
static var _glass_mat: StandardMaterial3D

static func build(root: Node3D) -> Node3D:
	if _tex == null:
		_tex = load("res://assets/ship/apollo01_exterior.png")
	_tex_mat = StandardMaterial3D.new()
	_tex_mat.albedo_texture = _tex
	_tex_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_tex_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_tex_mat.roughness = 0.5
	_tex_mat.emission_enabled = true
	_tex_mat.emission_texture = _tex
	_tex_mat.emission_energy_multiplier = 0.12
	var hull := Node3D.new()
	hull.name = "FacetedHull"
	root.add_child(hull)
	var body := Color(0.86, 0.88, 0.93)
	var head := Color(0.9, 0.91, 0.95)
	var dark := Color(0.32, 0.36, 0.44)
	var accent := Color(0.95, 0.5, 0.2)
	var glass := Color(0.2, 0.36, 0.52)
	var XB0 := -4.2; var XB1 := 3.2; var YB_BOT := 0.2; var YB_MID := 2.02; var YB_TOP := 2.58
	var ZB_IN := 2.02; var ZB_OUT := 2.68
	var XN0 := 3.2; var XN1 := 5.55; var XC := 6.75; var XF := 7.25
	var YN_BOT := 0.42; var YN_MID := 1.62; var YN_TOP := 1.98; var YC := 1.24; var YBUMP := 0.78
	var ZN_IN := 1.24; var ZN_OUT := 1.72; var ZC_IN := 0.86; var ZC_OUT := 1.32; var ZF := 0.72
	var m_body := _mat(body)
	var m_head := _mat(head)
	var m_glass := _mat(glass, true)
	_glass_mat = m_glass
	var m_dark := _mat(dark)
	var m_accent := _mat(accent)
	var pn := func(nm, m, a, b, c, d): _panel(hull, nm, m, _p(a[0], a[1], a[2]), _p(b[0], b[1], b[2]), _p(c[0], c[1], c[2]), _p(d[0], d[1], d[2]))
	# Badan
	pn.call("body_top", m_body, [XB0, YB_TOP, -ZB_IN], [XB1, YB_TOP, -ZB_IN], [XB1, YB_TOP, ZB_IN], [XB0, YB_TOP, ZB_IN])
	pn.call("body_bev_s", m_body, [XB0, YB_TOP, ZB_IN], [XB1, YB_TOP, ZB_IN], [XB1, YB_MID, ZB_OUT], [XB0, YB_MID, ZB_OUT])
	pn.call("body_bev_p", m_body, [XB1, YB_TOP, -ZB_IN], [XB0, YB_TOP, -ZB_IN], [XB0, YB_MID, -ZB_OUT], [XB1, YB_MID, -ZB_OUT])
	pn.call("body_side_s", m_body, [XB0, YB_MID, ZB_OUT], [XB1, YB_MID, ZB_OUT], [XB1, YB_BOT, ZB_OUT], [XB0, YB_BOT, ZB_OUT])
	pn.call("body_side_p", m_body, [XB1, YB_MID, -ZB_OUT], [XB0, YB_MID, -ZB_OUT], [XB0, YB_BOT, -ZB_OUT], [XB1, YB_BOT, -ZB_OUT])
	pn.call("body_belly", m_dark, [XB0, YB_BOT, ZB_OUT], [XB1, YB_BOT, ZB_OUT], [XB1, YB_BOT, -ZB_OUT], [XB0, YB_BOT, -ZB_OUT])
	pn.call("body_bulkhead_f", m_dark, [XB1, YB_MID, -ZB_OUT], [XB1, YB_MID, ZB_OUT], [XB1, YB_BOT, ZB_OUT], [XB1, YB_BOT, -ZB_OUT])
	pn.call("body_bulkhead_f_top", m_body, [XB1, YB_TOP, -ZB_IN], [XB1, YB_TOP, ZB_IN], [XB1, YB_MID, ZB_OUT], [XB1, YB_MID, -ZB_OUT])
	pn.call("body_bulkhead_r", m_dark, [XB0, YB_MID, ZB_OUT], [XB0, YB_MID, -ZB_OUT], [XB0, YB_BOT, -ZB_OUT], [XB0, YB_BOT, ZB_OUT])
	pn.call("body_bulkhead_r_top", m_body, [XB0, YB_TOP, ZB_IN], [XB0, YB_TOP, -ZB_IN], [XB0, YB_MID, -ZB_OUT], [XB0, YB_MID, ZB_OUT])
	# Garis strip balap di sisi badan
	for sgn in [1.0, -1.0]:
		var z: float = ZB_OUT * 0.999 * sgn
		pn.call("stripe_%s" % sgn, m_accent, [XB0, 1.18, z], [XB1, 1.18, z], [XB1, 1.06, z], [XB0, 1.06, z])
	# Kepala / kokpit
	pn.call("neck_top", m_head, [XN0, YN_TOP, -ZN_IN], [XN1, YN_TOP, -ZN_IN], [XN1, YN_TOP, ZN_IN], [XN0, YN_TOP, ZN_IN])
	pn.call("neck_bev_s", m_head, [XN0, YN_TOP, ZN_IN], [XN1, YN_TOP, ZN_IN], [XN1, YN_MID, ZN_OUT], [XN0, YN_MID, ZN_OUT])
	pn.call("neck_bev_p", m_head, [XN1, YN_TOP, -ZN_IN], [XN0, YN_TOP, -ZN_IN], [XN0, YN_MID, -ZN_OUT], [XN1, YN_MID, -ZN_OUT])
	pn.call("neck_side_s", m_head, [XN0, YN_MID, ZN_OUT], [XN1, YN_MID, ZN_OUT], [XN1, YN_BOT, ZN_OUT], [XN0, YN_BOT, ZN_OUT])
	pn.call("neck_side_p", m_head, [XN1, YN_MID, -ZN_OUT], [XN0, YN_MID, -ZN_OUT], [XN0, YN_BOT, -ZN_OUT], [XN1, YN_BOT, -ZN_OUT])
	pn.call("canopy_front", m_glass, [XN1, YN_TOP, -ZN_IN], [XN1, YN_TOP, ZN_IN], [XC, YC, ZC_IN], [XC, YC, -ZC_IN])
	pn.call("canopy_s", m_glass, [XN1, YN_TOP, ZN_IN], [XN1, YN_MID, ZN_OUT], [XC, YC, ZC_OUT], [XC, YC, ZC_IN])
	pn.call("canopy_p", m_glass, [XN1, YN_MID, -ZN_OUT], [XN1, YN_TOP, -ZN_IN], [XC, YC, -ZC_IN], [XC, YC, -ZC_OUT])
	pn.call("cheek_s", m_head, [XN1, YN_MID, ZN_OUT], [XC, YC, ZC_OUT], [XC, YN_BOT + 0.14, ZC_OUT * 0.92], [XN1, YN_BOT, ZN_OUT])
	pn.call("cheek_p", m_head, [XC, YC, -ZC_OUT], [XN1, YN_MID, -ZN_OUT], [XN1, YN_BOT, -ZN_OUT], [XC, YN_BOT + 0.14, -ZC_OUT * 0.92])
	pn.call("nose_top", m_accent, [XC, YC, -ZC_IN], [XC, YC, ZC_IN], [XF, YC - 0.1, ZF], [XF, YC - 0.1, -ZF])
	pn.call("nose_bumper", m_accent, [XF, YC - 0.1, -ZF], [XF, YC - 0.1, ZF], [XF, YBUMP, ZF], [XF, YBUMP, -ZF])
	pn.call("nose_chin", m_head, [XF, YBUMP, ZF], [XF, YBUMP, -ZF], [XC, YN_BOT + 0.14, -ZC_OUT * 0.92], [XC, YN_BOT + 0.14, ZC_OUT * 0.92])
	pn.call("neck_belly", m_dark, [XN0, YN_BOT, ZN_OUT], [XN1, YN_BOT, ZN_OUT], [XN1, YN_BOT, -ZN_OUT], [XN0, YN_BOT, -ZN_OUT])
	# Buntut
	var xt0 := -6.3; var xt1 := -4.2; var yb := 0.36; var ym := 1.66; var yt := 2.02; var zi := 1.32; var zo := 1.82
	pn.call("tail_top", m_body, [xt0, yt, -zi], [xt1, yt, -zi], [xt1, yt, zi], [xt0, yt, zi])
	pn.call("tail_bev_s", m_body, [xt0, yt, zi], [xt1, yt, zi], [xt1, ym, zo], [xt0, ym, zo])
	pn.call("tail_bev_p", m_body, [xt1, yt, -zi], [xt0, yt, -zi], [xt0, ym, -zo], [xt1, ym, -zo])
	pn.call("tail_side_s", m_body, [xt0, ym, zo], [xt1, ym, zo], [xt1, yb, zo], [xt0, yb, zo])
	pn.call("tail_side_p", m_body, [xt1, ym, -zo], [xt0, ym, -zo], [xt0, yb, -zo], [xt1, yb, -zo])
	pn.call("tail_rear", m_dark, [xt0, ym, zo], [xt0, ym, -zo], [xt0, yb, -zo], [xt0, yb, zo])
	pn.call("tail_belly", m_dark, [xt0, yb, zo], [xt1, yb, zo], [xt1, yb, -zo], [xt0, yb, -zo])
	# Tiga pendorong
	for tz in [-1.05, 0.0, 1.05]:
		var c := CylinderMesh.new()
		c.top_radius = 0.3
		c.bottom_radius = 0.42
		c.height = 4.2
		c.radial_segments = 8
		var n := MeshInstance3D.new()
		n.mesh = c
		n.material_override = m_dark
		n.rotation_degrees = Vector3(0, 0, 90)
		n.position = _p(-7.065, 1.02, tz)
		hull.add_child(n)
	# Sayap dan senjata
	for sgn in [1.0, -1.0]:
		var zr: float = 2.66 * sgn; var zt: float = 5.1 * sgn
		pn.call("wing_top_%s" % sgn, m_body, [-3.65, 1.18, zr], [0.35, 1.18, zr], [-1.65, 1.08, zt], [-3.25, 1.08, zt])
		pn.call("wing_bot_%s" % sgn, m_dark, [-3.65, 0.88, zr], [-3.25, 0.94, zt], [-1.65, 0.94, zt], [0.35, 0.88, zr])
		pn.call("wing_le_%s" % sgn, m_accent, [0.35, 1.18, zr], [-1.65, 1.08, zt], [-1.65, 0.94, zt], [0.35, 0.88, zr])
		pn.call("wing_te_%s" % sgn, m_dark, [-3.25, 1.08, zt], [-3.65, 1.18, zr], [-3.65, 0.88, zr], [-3.25, 0.94, zt])
		pn.call("wing_tip_%s" % sgn, m_dark, [-1.65, 1.08, zt], [-3.25, 1.08, zt], [-3.25, 0.94, zt], [-1.65, 0.94, zt])
		var zw: float = 3.65 * sgn
		pn.call("pylon_%s" % sgn, m_dark, [-1.1, 0.94, zw], [0.2, 0.94, zw], [0.2, 0.56, zw], [-1.1, 0.56, zw])
	return hull
