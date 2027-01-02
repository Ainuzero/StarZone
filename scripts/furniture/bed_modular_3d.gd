class_name BedModular3D
extends Node3D
## Kasur 3D Modular 360° (6 Sisi Ortografis per Bed) untuk Godot 4
## Bisa diputar 0° / 90° / 180° / 270° bebas saat Edit Pesawat maupun di rumah planet!
## Setiap jenis bed memiliki:
## - top.png        (permukaan atas kasur, mendatar rotasi X = -90°)
## - front.png      (footboard depan, sisi +Z)
## - side.png       (profil samping kanan +X & kiri -X dengan flip_h)
## - head_front.png (sandaran kepala sisi dalam menghadap kasur)
## - head_back.png  (sandaran kepala sisi belakang — terlihat rapi saat diputar 180°!)
## - blanket.png    (layer selimut overlay saat karakter tidur)

enum BedType {
	SPACESHIP,
	MEDIEVAL,
	MODERN_AMERICAN,
	POOR,
	LUXURY,
	JAPANESE,
	INDONESIAN,
	FUTURISTIC,
	UNIQUE,
	ALIEN,
}

const BED_DATA := {
	BedType.SPACESHIP: {"id": "bed_spaceship", "recovery": 1.15, "glow": Color(1.0, 0.62, 0.20), "energy": 0.45, "base_h": 0.46, "head_h": 0.90},
	BedType.MEDIEVAL: {"id": "bed_medieval", "recovery": 0.90, "glow": Color.BLACK, "energy": 0.0, "base_h": 0.44, "head_h": 0.92},
	BedType.MODERN_AMERICAN: {"id": "bed_modern_american", "recovery": 1.20, "glow": Color.BLACK, "energy": 0.0, "base_h": 0.48, "head_h": 1.02},
	BedType.POOR: {"id": "bed_poor", "recovery": 0.70, "glow": Color.BLACK, "energy": 0.0, "base_h": 0.36, "head_h": 0.78},
	BedType.LUXURY: {"id": "bed_luxury", "recovery": 1.45, "glow": Color.BLACK, "energy": 0.0, "base_h": 0.52, "head_h": 1.08},
	BedType.JAPANESE: {"id": "bed_japanese", "recovery": 1.10, "glow": Color.BLACK, "energy": 0.0, "base_h": 0.24, "head_h": 0.74},
	BedType.INDONESIAN: {"id": "bed_indonesian", "recovery": 1.25, "glow": Color.BLACK, "energy": 0.0, "base_h": 0.48, "head_h": 1.04},
	BedType.FUTURISTIC: {"id": "bed_futuristic", "recovery": 1.50, "glow": Color(0.25, 0.92, 1.0), "energy": 0.65, "base_h": 0.42, "head_h": 0.86},
	BedType.UNIQUE: {"id": "bed_unique", "recovery": 1.35, "glow": Color.BLACK, "energy": 0.0, "base_h": 0.52, "head_h": 1.00},
	BedType.ALIEN: {"id": "bed_alien", "recovery": 1.60, "glow": Color(0.22, 1.0, 0.78), "energy": 0.80, "base_h": 0.48, "head_h": 1.02},
}

@export var bed_type: BedType = BedType.SPACESHIP:
	set(value):
		bed_type = value
		if is_inside_tree():
			_rebuild_bed()

@export var pack_dir: String = "res://assets/furniture/bed_3d_pack/"
@export var use_pixel_variant: bool = true
@export var hd2d_enabled: bool = true
@export var bed_width: float = 1.08
@export var bed_length: float = 1.52

var _container: Node3D
var _blanket_plane: Sprite3D
var _led_light: OmniLight3D


func _ready() -> void:
	_rebuild_bed()


func _make_face_node(node_name: String, tex: Texture2D, em_tex: Texture2D, target_w: float, target_h: float, glow_energy: float) -> Sprite3D:
	var sp := Sprite3D.new()
	sp.name = node_name
	sp.texture = tex
	sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS
	sp.double_sided = false # Sisi depan & belakang headboard pakai node terpisah agar rapi 360°!
	sp.shaded = hd2d_enabled
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if hd2d_enabled else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	if tex:
		var sx: float = target_w / max(float(tex.get_width()), 1.0)
		var sy: float = target_h / max(float(tex.get_height()), 1.0)
		sp.pixel_size = (sx + sy) * 0.5
		sp.scale = Vector3(sx / sp.pixel_size, sy / sp.pixel_size, 1.0)

	if hd2d_enabled and em_tex and glow_energy > 0.0:
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = tex
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		mat.alpha_scissor_threshold = 0.5
		mat.cull_mode = BaseMaterial3D.CULL_BACK
		mat.emission_enabled = true
		mat.emission_texture = em_tex
		mat.emission_energy_multiplier = 2.0
		sp.material_override = mat

	_container.add_child(sp)
	return sp


func _load_optional(path: String) -> Texture2D:
	return load(path) if ResourceLoader.exists(path) else null


func _rebuild_bed() -> void:
	if _container:
		_container.queue_free()
	_container = Node3D.new()
	_container.name = "BedRig"
	add_child(_container)

	var info: Dictionary = BED_DATA[bed_type]
	var folder: String = pack_dir + info["id"] + "/"
	var suf := "_px.png" if use_pixel_variant else ".png"

	var base_h: float = info["base_h"]
	var head_h: float = info["head_h"]
	var glow_energy: float = info["energy"]
	var hw := bed_width * 0.5
	var hl := bed_length * 0.5
	var hh := base_h * 0.5

	var tex_top := _load_optional(folder + "top" + suf)
	var tex_front := _load_optional(folder + "front" + suf)
	var tex_side := _load_optional(folder + "side" + suf)
	var tex_hb_f := _load_optional(folder + "head_front" + suf)
	var tex_hb_b := _load_optional(folder + "head_back" + suf)
	var tex_bl := _load_optional(folder + "blanket" + suf)

	var em_top := _load_optional(folder + "top_emissive.png")
	var em_front := _load_optional(folder + "front_emissive.png")
	var em_side := _load_optional(folder + "side_emissive.png")
	var em_hb_f := _load_optional(folder + "head_front_emissive.png")
	var em_hb_b := _load_optional(folder + "head_back_emissive.png")

	# 1. TOP MATTRESS (menghadap ke atas +Y)
	if tex_top:
		var top_sp := _make_face_node("TopMattress", tex_top, em_top, bed_width, bed_length, glow_energy)
		top_sp.double_sided = true
		top_sp.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		top_sp.position = Vector3(0.0, base_h, 0.0)

	# 2. FRONT FOOTBOARD (sisi +Z)
	if tex_front:
		var fr_sp := _make_face_node("FrontFootboard", tex_front, em_front, bed_width, base_h, glow_energy)
		fr_sp.double_sided = true
		fr_sp.position = Vector3(0.0, hh, hl)

	# 3. SIDE KANAN (+X) & KIRI (-X, mirror horizontal)
	if tex_side:
		var sr_sp := _make_face_node("SideRight", tex_side, em_side, bed_length, base_h, glow_energy)
		sr_sp.double_sided = true
		sr_sp.rotation_degrees = Vector3(0.0, 90.0, 0.0)
		sr_sp.position = Vector3(hw, hh, 0.0)

		var sl_sp := _make_face_node("SideLeft", tex_side, em_side, bed_length, base_h, glow_energy)
		sl_sp.double_sided = true
		sl_sp.flip_h = true
		sl_sp.rotation_degrees = Vector3(0.0, -90.0, 0.0)
		sl_sp.position = Vector3(-hw, hh, 0.0)

	# 4. HEADBOARD DEPAN (menghadap +Z ke arah kasur) & HEADBOARD BELAKANG (menghadap -Z saat diputar 180°)
	if tex_hb_f:
		var hbf := _make_face_node("HeadboardFront", tex_hb_f, em_hb_f, bed_width * 1.03, head_h, glow_energy)
		hbf.position = Vector3(0.0, head_h * 0.5, -hl + 0.004)
	if tex_hb_b:
		var hbb := _make_face_node("HeadboardBack", tex_hb_b, em_hb_b, bed_width * 1.03, head_h, glow_energy)
		hbb.rotation_degrees = Vector3(0.0, 180.0, 0.0)
		hbb.position = Vector3(0.0, head_h * 0.5, -hl - 0.004)

	# 5. BLANKET OVERLAY (muncul saat karakter tidur di bawah selimut)
	if tex_bl:
		_blanket_plane = _make_face_node("BlanketOverlay", tex_bl, null, bed_width * 0.94, bed_length * 0.65, 0.0)
		_blanket_plane.double_sided = true
		_blanket_plane.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		_blanket_plane.position = Vector3(0.0, base_h + 0.045, hl * 0.25)
		_blanket_plane.visible = false

	# 6. Cahaya ambient lokal khusus bed bercahaya (Spaceship / Futuristic / Alien)
	if hd2d_enabled and glow_energy > 0.0:
		_led_light = OmniLight3D.new()
		_led_light.light_color = info["glow"]
		_led_light.light_energy = glow_energy
		_led_light.omni_range = 1.8
		_led_light.position = Vector3(0.0, head_h * 0.72, -hl + 0.22)
		_container.add_child(_led_light)


## Putar kasur rapi 90° per klik di menu Edit Pesawat
func rotate_90_cw() -> void:
	rotation_degrees.y = fmod(rotation_degrees.y - 90.0, 360.0)


func set_sleeping_state(is_sleeping: bool) -> void:
	if _blanket_plane:
		_blanket_plane.visible = is_sleeping


func set_bed_by_id(id: String) -> void:
	for k in BED_DATA.keys():
		if BED_DATA[k]["id"] == id:
			bed_type = k
			return


func get_recovery_multiplier() -> float:
	return float(BED_DATA[bed_type]["recovery"])
