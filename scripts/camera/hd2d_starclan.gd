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

const COL_METAL_DARK := Color(0.32, 0.37, 0.44)
const COL_METAL_MID := Color(0.42, 0.47, 0.54)
const COL_HULL_CORE := Color(0.82, 0.85, 0.89)  ## putih-abu armor Apollo agar sudut tidak hitam bolong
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


static func _oct_ring(x: float, y0: float, y1: float, z_half: float, by: float, bz: float, yc: float, taper: float) -> Array[Vector3]:
	var dy0: float = (y0 - yc) * taper
	var dy1: float = (y1 - yc) * taper
	var zh: float = z_half * taper
	var bt_y: float = by * taper
	var bt_z: float = bz * taper
	return [
		Vector3(x, yc + dy1, -zh + bt_z),      # 0: top-port
		Vector3(x, yc + dy1, zh - bt_z),       # 1: top-stbd
		Vector3(x, yc + dy1 - bt_y, zh),       # 2: stbd-top
		Vector3(x, yc + dy0 + bt_y, zh),       # 3: stbd-bot
		Vector3(x, yc + dy0, zh - bt_z),       # 4: bot-stbd
		Vector3(x, yc + dy0, -zh + bt_z),      # 5: bot-port
		Vector3(x, yc + dy0 + bt_y, -zh),      # 6: port-bot
		Vector3(x, yc + dy1 - bt_y, -zh),      # 7: port-top
	]


## Prisma segi-8 (papercraft chamfered hull): 4 sisi datar + 4 bidang bevel 45 derajat.
## Menghilangkan sudut kotak gelap kaku dan menutup rapat seluruh celah lambung.
static func _add_oct_prism(
	parent: Node3D,
	node_name: String,
	x0: float,
	x1: float,
	y0: float,
	y1: float,
	z_half: float,
	by: float,
	bz: float,
	mat_core: Material,
	mat_bevel: Material,
	front_taper := 1.0
) -> void:
	var grp := _group(parent, node_name)
	var yc: float = (y0 + y1) * 0.5
	var r0 := _oct_ring(x0, y0, y1, z_half, by, bz, yc, 1.0)
	var r1 := _oct_ring(x1, y0, y1, z_half, by, bz, yc, front_taper)
	for i in 8:
		var ni: int = (i + 1) % 8
		var is_bevel: bool = (i % 2 == 1)
		var m: Material = mat_bevel if is_bevel else mat_core
		_quad(grp, "f_%d" % i, m, r0[i], r1[i], r1[ni], r0[ni])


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
	var mat_bulk_tex := _mat_tex("bulkhead_armor_plate", 0.1, 3)
	var mat_bevel := _mat_tex("hull_bevel_strip", 0.1, 3)
	var mat_core := _mat_col(COL_HULL_CORE, 2)

	# 1. BADAN UTAMA (segi-8 papercraft dengan bevel 45 derajat)
	var body := _group(shell, "Body")
	var xb0 := -4.2; var xb1 := 3.2; var yb0 := 0.0; var yb1 := 2.38; var zb := 2.75
	var b_by := 0.28; var b_bz := 0.30
	_add_oct_prism(body, "body_oct", xb0 + 0.02, xb1 - 0.02, yb0 + 0.02, yb1 - 0.02, zb - 0.02, b_by, b_bz, mat_core, mat_bevel, 1.0)
	_quad_tex(body, "body_top", "body_top", Vector3(xb0, yb1, -zb + b_bz), Vector3(xb1, yb1, -zb + b_bz), Vector3(xb1, yb1, zb - b_bz), Vector3(xb0, yb1, zb - b_bz), 0.22, 5)
	_quad_tex(body, "body_bottom", "body_bottom", Vector3(xb0, yb0, zb - b_bz), Vector3(xb1, yb0, zb - b_bz), Vector3(xb1, yb0, -zb + b_bz), Vector3(xb0, yb0, -zb + b_bz), 0.22, 3)
	_quad_tex(body, "body_left", "body_left", Vector3(xb0, yb1 - b_by, zb), Vector3(xb1, yb1 - b_by, zb), Vector3(xb1, yb0 + b_by, zb), Vector3(xb0, yb0 + b_by, zb), 0.22, 4)
	_quad_tex(body, "body_right", "body_right_aligned", Vector3(xb1, yb1 - b_by, -zb), Vector3(xb0, yb1 - b_by, -zb), Vector3(xb0, yb0 + b_by, -zb), Vector3(xb1, yb0 + b_by, -zb), 0.22, 4)
	# Sekat depan & belakang dengan pelat bulkhead retro-NASA
	_quad(body, "bulk_f", mat_bulk_tex, Vector3(xb1, yb1 - 0.04, -zb + 0.08), Vector3(xb1, yb1 - 0.04, zb - 0.08), Vector3(xb1, yb0 + 0.04, zb - 0.08), Vector3(xb1, yb0 + 0.04, -zb + 0.08))
	_quad(body, "bulk_r", mat_bulk_tex, Vector3(xb0, yb1 - 0.04, zb - 0.08), Vector3(xb0, yb1 - 0.04, -zb + 0.08), Vector3(xb0, yb0 + 0.04, -zb + 0.08), Vector3(xb0, yb0 + 0.04, zb - 0.08))

	# 2. KEPALA / KOKPIT (segi-8 meruncing + kaca depan miring papercraft)
	var head := _group(shell, "Head")
	var xh0 := 3.2; var xh1 := 6.95; var yh0 := 0.22; var yh1 := 2.02; var zh := 2.05
	var h_by := 0.36; var h_bz := 0.40; var h_tap := 0.78
	var h_slope := 0.55
	var h_yc := (yh0 + yh1) * 0.5
	var h_xtop := xh1 - h_slope
	var h_ytop := h_yc + (yh1 - h_yc) * h_tap
	var h_ybot := h_yc + (yh0 - h_yc) * h_tap
	_add_oct_prism(head, "head_oct", xh0 - 0.06, h_xtop, yh0 + 0.02, yh1 - 0.02, zh - 0.02, h_by, h_bz, mat_core, mat_bevel, h_tap)
	_quad_tex(head, "head_top", "head_top", Vector3(xh0, yh1, -zh + h_bz), Vector3(h_xtop, h_ytop, (-zh + h_bz) * h_tap), Vector3(h_xtop, h_ytop, (zh - h_bz) * h_tap), Vector3(xh0, yh1, zh - h_bz), 0.22, 5)
	_quad_tex(head, "head_bottom", "head_bottom", Vector3(xh0, yh0, zh - h_bz), Vector3(xh1, h_ybot, (zh - h_bz) * h_tap), Vector3(xh1, h_ybot, (-zh + h_bz) * h_tap), Vector3(xh0, yh0, -zh + h_bz), 0.22, 3)
	_quad_tex(head, "head_left", "head_left", Vector3(xh0, yh1 - h_by, zh), Vector3(h_xtop, h_yc + (yh1 - h_by - h_yc) * h_tap, zh * h_tap), Vector3(xh1, h_yc + (yh0 + h_by - h_yc) * h_tap, zh * h_tap), Vector3(xh0, yh0 + h_by, zh), 0.22, 4)
	_quad_tex(head, "head_right", "head_right_aligned", Vector3(h_xtop, h_yc + (yh1 - h_by - h_yc) * h_tap, -zh * h_tap), Vector3(xh0, yh1 - h_by, -zh), Vector3(xh0, yh0 + h_by, -zh), Vector3(xh1, h_yc + (yh0 + h_by - h_yc) * h_tap, -zh * h_tap), 0.22, 4)
	_quad_tex(head, "head_front", "cockpit_oct_front", Vector3(h_xtop + 0.02, h_ytop, -zh * h_tap), Vector3(h_xtop + 0.02, h_ytop, zh * h_tap), Vector3(xh1 + 0.02, h_ybot, zh * h_tap), Vector3(xh1 + 0.02, h_ybot, -zh * h_tap), 0.45, 4)

	# 3. BUNTUT / RUANG MESIN (segi-8 papercraft)
	var tail := _group(shell, "Tail")
	var xt0 := -6.25; var xt1 := -4.2; var yt0 := 0.22; var yt1 := 2.08; var zt := 1.92
	var t_by := 0.24; var t_bz := 0.28
	_add_oct_prism(tail, "tail_oct", xt0 + 0.02, xt1 + 0.06, yt0 + 0.02, yt1 - 0.02, zt - 0.02, t_by, t_bz, mat_core, mat_bevel, 1.0)
	_quad_tex(tail, "tail_top", "tail_top", Vector3(xt0, yt1, -zt + t_bz), Vector3(xt1, yt1, -zt + t_bz), Vector3(xt1, yt1, zt - t_bz), Vector3(xt0, yt1, zt - t_bz), 0.22, 5)
	_quad_tex(tail, "tail_bottom", "tail_bottom", Vector3(xt0, yt0, zt - t_bz), Vector3(xt1, yt0, zt - t_bz), Vector3(xt1, yt0, -zt + t_bz), Vector3(xt0, yt0, -zt + t_bz), 0.22, 3)
	_quad_tex(tail, "tail_left", "tail_left", Vector3(xt0, yt1 - t_by, zt), Vector3(xt1, yt1 - t_by, zt), Vector3(xt1, yt0 + t_by, zt), Vector3(xt0, yt0 + t_by, zt), 0.22, 4)
	_quad_tex(tail, "tail_right", "tail_right_aligned", Vector3(xt1, yt1 - t_by, -zt), Vector3(xt0, yt1 - t_by, -zt), Vector3(xt0, yt0 + t_by, -zt), Vector3(xt1, yt0 + t_by, -zt), 0.22, 4)
	_quad_tex(tail, "tail_back", "tail_back", Vector3(xt0, yt1 - 0.04, zt - 0.06), Vector3(xt0, yt1 - 0.04, -zt + 0.06), Vector3(xt0, yt0 + 0.04, -zt + 0.06), Vector3(xt0, yt0 + 0.04, zt - 0.06), 0.22, 4)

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

	# 5. 3 NOSEL ROKET 3D METALLIC DI BUNTUT (menggantikan thruster_side.png)
	var nozzles := _group(shell, "Nozzles")
	for i in range(3):
		var tz := (-1.15 + float(i) * 1.15)
		_add_apollo_nozzle(nozzles, i, tz)

	return shell
