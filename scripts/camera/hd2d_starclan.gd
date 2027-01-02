extends RefCounted
## Kulit luar Apollo (StarClan) — Poly Apply.
## Setiap bagian dibangun sebagai mesh poligon berindeks (ArrayMesh via SurfaceTool):
##   - prisma segi-8 untuk Body, Head, Tail dengan sisi datar dan bevel 45 derajat
##   - sisi diekspor per material, normal dihitung per sisi dan dibalik ke arah luar
##   - UV per sisi (tidak berbagi seam), cap depan/belakang berparameter planar
##   - kerah transisi (collar) di sambungan badan-kepala dan badan-buntut
##   - sayap sebagai slab tipis: permukaan atas, bawah, dan keliling (wing_edge)
##   - pelat belakang (thruster_back) di belakang 3 nosel
## Semua aset diambil dari DIR. Nama node Body/Head/Tail/Wings/Nozzles dipertahankan.

const U := 32.0
const CX := 1240.0  ## pusat footprint interior (x 218..2262)
const CY := 552.0  ## pusat footprint interior (y 170..934)
const OX := 0.35
const SX := 155.0  ## 2044 px / 13.2 satuan panjang
const SZ := 139.0  ## 764 px / 5.5 satuan lebar badan
const YK := 3.05
const Y_LIFT := 0.05
const USE_V2 := true  ## true = Apollo Paper-Craft V2 (spaceship_skin_v2); false = V1 kit
const ApolloV2 := preload("res://spaceship_skin_v2/scripts/ApolloPaperCraftV2.gd")
const LEGACY_FUSELAGE := false  ## true = pakai badan/kepala/buntut lama (poly)
const DIR := "res://assets/art/ships/apollo_starclan_exterior/parts"

const COL_METAL_DARK := Color(0.32, 0.37, 0.44)
const COL_METAL_MID := Color(0.42, 0.47, 0.54)
const COL_HULL_CORE := Color(0.82, 0.85, 0.89)
const COL_NOZZLE_INNER := Color(0.08, 0.11, 0.17)
const COL_COPPER := Color(0.76, 0.46, 0.26)
const COL_GLOW := Color(0.32, 0.72, 1.0, 0.85)

static func _w(p: Vector3) -> Vector3:
	return Vector3((CX + (p.x - OX) * SX) / U, p.y * YK + Y_LIFT, (CY + p.z * SZ) / U)

static func _mat_tex(tex_name: String, cut := 0.45) -> StandardMaterial3D:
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

static func _mat_col(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

static func _group(root: Node3D, node_name: String) -> Node3D:
	var n := Node3D.new()
	n.name = node_name
	root.add_child(n)
	return n

## 8 titik cincin oktagonal pada x. Urutan: 0 atas-kiri, 1 atas-kanan, 2 kanan-atas,
## 3 kanan-bawah, 4 bawah-kanan, 5 bawah-kiri, 6 kiri-bawah, 7 kiri-atas.
## Sisi i dibentuk oleh titik i dan i+1.
static func _ring(x: float, y0: float, y1: float, z: float, by: float, bz: float) -> Array:
	var yc: float = (y0 + y1) * 0.5
	var t: float = y1 - yc
	var b: float = y0 - yc
	return [
		Vector3(x, yc + t, -z + bz),
		Vector3(x, yc + t, z - bz),
		Vector3(x, yc + t - by, z),
		Vector3(x, yc + b + by, z),
		Vector3(x, yc + b, z - bz),
		Vector3(x, yc + b, -z + bz),
		Vector3(x, yc + b + by, -z),
		Vector3(x, yc + t - by, -z),
	]

## Sisi datar-bevel pada prisma. Indeks sisi: 0 atas, 2 kanan, 4 bawah, 6 kiri.
const _SIDE_KEYS := ["top", "bev", "stbd", "bev", "bot", "bev", "port", "bev"]

static func _quad_face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, mat: Material, mirror := false) -> Dictionary:
	var uv: Array = [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	if mirror:
		uv = [Vector2(1, 0), Vector2(0, 0), Vector2(0, 1), Vector2(1, 1)]
	return {"p": [a, b, c, d], "uv": uv, "k": mat}

## Penutup planar: UV diproyeksikan dari posisi titik pada bidang cincin.
static func _cap_face(ring: Array, mat: Material) -> Dictionary:
	var yc: float = (ring[0].y + ring[4].y) * 0.5
	var zmax: float = absf(ring[0].z)
	var ymax: float = absf(ring[0].y - yc)
	var uv: Array = []
	for p: Vector3 in ring:
		uv.append(Vector2(0.5 + p.z / (2.0 * zmax), 0.5 + (p.y - yc) / (2.0 * ymax)))
	return {"p": ring.duplicate(), "uv": uv, "k": mat}

## Prisma antara dua cincin. mats: top, bot, stbd, port, bev, cap0, cap1.
static func _prism_faces(faces: Array, r0: Array, r1: Array, mats: Dictionary) -> void:
	for i in 8:
		var ni: int = (i + 1) % 8
		var key: String = _SIDE_KEYS[i]
		faces.append(_quad_face(r0[i], r1[i], r1[ni], r0[ni], mats[key]))
	faces.append(_cap_face(r0, mats["cap0"]))
	faces.append(_cap_face(r1, mats["cap1"]))

## Sambungan (collar) antara dua cincin tanpa penutup.
static func _frustum_faces(faces: Array, ra: Array, rb: Array, mat: Material) -> void:
	for i in 8:
		var ni: int = (i + 1) % 8
		faces.append(_quad_face(ra[i], rb[i], rb[ni], ra[ni], mat))

## Mengubah daftar sisi menjadi mesh berindeks. Winding dan normal ditentukan dari
## arah keluar terhadap pusat bagian, lalu seluruh sisi disatukan per material.
static func _poly_mesh(parent: Node3D, node_name: String, faces: Array, center: Vector3) -> Node3D:
	var grp := _group(parent, node_name)
	var groups: Dictionary = {}
	for f: Dictionary in faces:
		if not groups.has(f["k"]):
			groups[f["k"]] = []
		groups[f["k"]].append(f)
	var c: Vector3 = _w(center)
	var part := 0
	for mat: Material in groups:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for f: Dictionary in groups[mat]:
			var pts: Array[Vector3] = []
			for q: Vector3 in f["p"]:
				pts.append(_w(q))
			var cen := Vector3.ZERO
			for q: Vector3 in pts:
				cen += q
			cen /= float(pts.size())
			var n: Vector3 = (pts[1] - pts[0]).cross(pts[2] - pts[0]).normalized()
			var flip: bool = n.dot(cen - c) < 0.0
			if flip:
				n = -n
			var uvs: Array = f["uv"]
			for i in range(1, pts.size() - 1):
				var order: Array = [0, i, i + 1] if not flip else [0, i + 1, i]
				for idx in order:
					st.set_normal(n)
					st.set_uv(uvs[idx])
					st.add_vertex(pts[idx])
		st.index()
		var mi := MeshInstance3D.new()
		mi.name = "%s_%d" % [node_name, part]
		mi.mesh = st.commit()
		mi.material_override = mat
		grp.add_child(mi)
		part += 1
	return grp

static func _add_apollo_nozzle(parent: Node3D, idx: int, tz: float) -> void:
	var holder := _group(parent, "nozzle_%d" % idx)
	holder.position = _w(Vector3(-6.26, 1.15, tz))
	# Skala 1:1 karena YK sudah seragam dengan SX/SZ (tail_back tinggi 8.60 satuan dunia)
	holder.scale = Vector3.ONE
	var mat_bell := _mat_col(COL_METAL_DARK)
	var mat_rim := _mat_col(COL_METAL_MID)
	var mat_inner := _mat_col(COL_NOZZLE_INNER)
	var mat_copper := _mat_col(COL_COPPER)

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
	if USE_V2:
		# V2 membangun fuselage dan sayap sendiri; nosel tetap dari kode ini.
		ApolloV2.build(shell)
		var nz_v2 := _group(shell, "Nozzles")
		for i in range(3):
			_add_apollo_nozzle(nz_v2, i, -1.15 + float(i) * 1.15)
		return shell
	var mat_core := _mat_col(COL_HULL_CORE)
	var mat_bev := _mat_tex("hull_bevel_strip", 0.1)
	var mat_bulk := _mat_tex("bulkhead_armor_plate", 0.1)
	var mat_cockpit := _mat_tex("cockpit_oct_front", 0.45)
	var mat_back := _mat_tex("thruster_back", 0.3)

	# KULIT FUSELAGE: dibangkitkan dari outline interior (spaceship_skin, PaperCraftHull.gd).
	# Sisi, atap, dan bawah memakai perimeter yang sama dengan denah interior.
	if not LEGACY_FUSELAGE:
		var skin = load("res://spaceship_skin/godot/PaperCraftHull.gd").new()
		skin.name = "ExteriorSkinBuilder"
		skin.layout_file = "res://spaceship_skin/config/ship_footprint.json"
		shell.add_child(skin)
		skin.rebuild_hull()
	else:
		# 1. BADAN — prisma segi-8, sisi atas/bawah/kiri/kanan dari potongan asli
		var body := _group(shell, "Body")
		var xb0 := -4.2; var xb1 := 3.2; var yb0 := 0.0; var yb1 := 2.38; var zb := 2.75
		var bb_y := 0.28; var bb_z := 0.30
		var body_mats := {
			"top": _mat_tex("body_top", 0.22), "bot": _mat_tex("body_bottom", 0.22),
			"stbd": _mat_tex("body_left", 0.22), "port": _mat_tex("body_right_aligned", 0.22),
			"bev": mat_bev, "cap0": mat_bulk, "cap1": mat_bulk,
		}
		var faces: Array = []
		_prism_faces(faces,
			_ring(xb0 + 0.02, yb0 + 0.02, yb1 - 0.02, zb - 0.02, bb_y, bb_z),
			_ring(xb1 - 0.02, yb0 + 0.02, yb1 - 0.02, zb - 0.02, bb_y, bb_z),
			body_mats)
		_poly_mesh(body, "body_oct", faces, Vector3((xb0 + xb1) * 0.5, (yb0 + yb1) * 0.5, 0.0))

		# 2. KEPALA — prisma meruncing + hidung kokpit
		var head := _group(shell, "Head")
		var xh0 := 3.2; var xh1 := 6.95; var yh0 := 0.22; var yh1 := 2.02; var zh := 2.05
		var hb_y := 0.36; var hb_z := 0.40; var tap := 0.78; var slope := 0.55
		var hyc: float = (yh0 + yh1) * 0.5
		var hx_top: float = xh1 - slope
		var hy_top: float = hyc + (yh1 - hyc) * tap
		var hy_bot: float = hyc + (yh0 - hyc) * tap
		var head_mats := {
			"top": _mat_tex("head_top", 0.22), "bot": _mat_tex("head_bottom", 0.22),
			"stbd": _mat_tex("head_left", 0.22), "port": _mat_tex("head_right_aligned", 0.22),
			"bev": mat_bev, "cap0": mat_core, "cap1": mat_core,
		}
		faces = []
		var r_head0: Array = _ring(xh0 - 0.06, yh0 + 0.02, yh1 - 0.02, zh - 0.02, hb_y, hb_z)
		var r_head1: Array = _ring(hx_top, hy_bot, hy_top, zh * tap, hb_y * tap, hb_z * tap)
		_prism_faces(faces, r_head0, r_head1, head_mats)
		_poly_mesh(head, "head_oct", faces, Vector3((xh0 + hx_top) * 0.5, hyc, 0.0))
		# Moncong: prisma segi-8 dari cincin kepala ke bidang depan, sisi memakai pelat lembar,
		# penutup depan memakai cockpit_oct_front (bingkai oktagonal asli).
		var nose_faces: Array = []
		var nose_mats := {
			"top": _mat_tex("hull_side_strip", 0.1), "bot": _mat_tex("hull_side_strip", 0.1),
			"stbd": _mat_tex("hull_side_strip", 0.1), "port": _mat_tex("hull_side_strip", 0.1),
			"bev": mat_bev, "cap0": mat_core, "cap1": mat_cockpit,
		}
		var nyc: float = hyc
		var r_nose: Array = _ring(xh1, nyc - (nyc - hy_bot) * 0.92, nyc + (hy_top - nyc) * 0.92, zh * tap * 0.92, hb_y * 0.92, hb_z * 0.92)
		_prism_faces(nose_faces, r_head1, r_nose, nose_mats)
		_poly_mesh(head, "cockpit_nose", nose_faces, Vector3((hx_top + xh1) * 0.5, hyc, 0.0))

		# 3. BUNTUT — prisma segi-8 dengan penutup belakang tail_back
		var tail := _group(shell, "Tail")
		var xt0 := -6.25; var xt1 := -4.2; var yt0 := 0.22; var yt1 := 2.08; var zt := 1.92
		var tb_y := 0.24; var tb_z := 0.28
		var tail_mats := {
			"top": _mat_tex("tail_top", 0.22), "bot": _mat_tex("tail_bottom", 0.22),
			"stbd": _mat_tex("tail_left", 0.22), "port": _mat_tex("tail_right_aligned", 0.22),
			"bev": mat_bev, "cap0": _mat_tex("tail_back", 0.22), "cap1": mat_core,
		}
		faces = []
		_prism_faces(faces,
			_ring(xt0 + 0.02, yt0 + 0.02, yt1 - 0.02, zt - 0.02, tb_y, tb_z),
			_ring(xt1 + 0.06, yt0 + 0.02, yt1 - 0.02, zt - 0.02, tb_y, tb_z),
			tail_mats)
		_poly_mesh(tail, "tail_oct", faces, Vector3((xt0 + xt1) * 0.5, (yt0 + yt1) * 0.5, 0.0))

		# 4. KERAH TRANSISI — menutup celah di sambungan badan-kepala dan badan-buntut
		var collars := _group(shell, "Collars")
		var cf: Array = []
		var mat_patch := _mat_tex("hull_patch_panel", 0.1)
		_frustum_faces(cf,
			_ring(3.18, 0.04, 2.34, zb - 0.05, 0.28, 0.30),
			_ring(3.26, 0.20, 2.04, zh - 0.05, 0.30, 0.30), mat_bulk)
		_poly_mesh(collars, "collar_head", cf, Vector3(3.22, 1.2, 0.0))
		cf = []
		_frustum_faces(cf,
			_ring(-4.24, 0.04, 2.34, zb - 0.05, 0.28, 0.30),
			_ring(-4.12, 0.20, 2.06, zt - 0.01, 0.24, 0.28), mat_patch)
		_poly_mesh(collars, "collar_tail", cf, Vector3(-4.18, 1.2, 0.0))

	# 5. SAYAP — slab tipis: permukaan atas, bawah, dan keliling (wing_edge)
	var wings := _group(shell, "Wings")
	var w_yt := 1.12; var w_yb := 1.02; var w_x0 := -4.05; var w_x1 := 0.05
	var zr := 2.68; var zt_tip := 5.18
	for side in [1.0, -1.0]:
		var tag: String = "stbd" if side > 0.0 else "port"
		var z_in: float = zr * side
		var z_out: float = zt_tip * side
		var top_pts: Array[Vector3] = [Vector3(w_x0, w_yt, z_in), Vector3(w_x1, w_yt, z_in), Vector3(w_x1, w_yt, z_out), Vector3(w_x0, w_yt, z_out)]
		var bot_pts: Array[Vector3] = [Vector3(w_x0, w_yb, z_in), Vector3(w_x1, w_yb, z_in), Vector3(w_x1, w_yb, z_out), Vector3(w_x0, w_yb, z_out)]
		var sf: Array = []
		var mat_wt := _mat_tex("wing_%s_top" % tag, 0.40)
		var mat_wb := _mat_tex("wing_%s_bottom" % tag, 0.40)
		var mat_we := _mat_tex("wing_edge", 0.40)
		var mir: bool = side < 0.0
		sf.append(_quad_face(top_pts[0], top_pts[1], top_pts[2], top_pts[3], mat_wt, mir))
		sf.append(_quad_face(bot_pts[3], bot_pts[2], bot_pts[1], bot_pts[0], mat_wb, mir))
		for i in 4:
			var ni: int = (i + 1) % 4
			sf.append(_quad_face(top_pts[i], top_pts[ni], bot_pts[ni], bot_pts[i], mat_we, mir))
		_poly_mesh(wings, "wing_%s" % tag, sf, Vector3((w_x0 + w_x1) * 0.5, (w_yt + w_yb) * 0.5, (z_in + z_out) * 0.5))

	if LEGACY_FUSELAGE:
		# 6. PELAT BELAKANG — di belakang 3 nosel, menempel pada tail_back
		var backing := _group(shell, "Backing")
		var bf: Array = [_cap_face(_ring(-6.24, 0.38, 2.0, 1.55, 0.20, 0.20), mat_back)]
		_poly_mesh(backing, "thruster_plate", bf, Vector3(-4.0, 1.2, 0.0))

	# 7. TIGA NOSEL ROKET (tidak berubah)
	var nozzles := _group(shell, "Nozzles")
	for i in range(3):
		var tz: float = -1.15 + float(i) * 1.15
		_add_apollo_nozzle(nozzles, i, tz)

	return shell
