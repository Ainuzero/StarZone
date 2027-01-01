extends Node2D
class_name StarZoneHD25D
## Lapisan HD-2.5D untuk permukaan planet: pencahayaan dinamis, kabut,
## partikel, sinar cahaya, vignette, dan deteksi waktu (siang/malam) — semua tetap 2D.

const FOG_COLOR := Color(0.42, 0.56, 0.72, 0.10)
const NIGHT_TINT := Color(0.36, 0.42, 0.62)
const DAY_TINT := Color(0.92, 0.94, 0.98)

var world: Node2D
var camera: Camera2D
var day_time := 0.35      ## 0..1 (0.25 = pagi, 0.5 = siang, 0.85 = malam)
var day_speed := 0.0012   ## kecepatan siklus
var _modulate: CanvasModulate
var _fog_rect: ColorRect
var _rays_rect: ColorRect
var _grade_rect: ColorRect
var _lamp_layer: CanvasLayer
var _particles: CPUParticles2D
var _glow_layer: CanvasLayer
var _t := 0.0

func _ready() -> void:
	z_index = -3
	_modulate = CanvasModulate.new()
	_modulate.color = DAY_TINT
	add_child(_modulate)
	# Kabut atmosfer (lembut, di atas dunia tapi di bawah UI)
	_glow_layer = CanvasLayer.new()
	_glow_layer.layer = 1
	add_child(_glow_layer)
	_fog_rect = ColorRect.new()
	_fog_rect.color = FOG_COLOR
	_fog_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fog_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/hd25d_fog.gdshader")
	_fog_rect.material = mat
	_glow_layer.add_child(_fog_rect)
	# Sinar cahaya di atas kabut.
	_rays_rect = ColorRect.new()
	_rays_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rays_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rays_mat := ShaderMaterial.new()
	rays_mat.shader = load("res://assets/shaders/hd25d_rays.gdshader")
	_rays_rect.material = rays_mat
	_glow_layer.add_child(_rays_rect)
	# Vignette dan senja ungu di atas sinar.
	_grade_rect = ColorRect.new()
	_grade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_grade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var grade_mat := ShaderMaterial.new()
	grade_mat.shader = load("res://assets/shaders/hd25d_grade.gdshader")
	_grade_rect.material = grade_mat
	_glow_layer.add_child(_grade_rect)
	_build_particles()

func _build_particles() -> void:
	_particles = CPUParticles2D.new()
	_particles.amount = 28
	_particles.lifetime = 9.0
	_particles.preprocess = 3.0
	_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_particles.emission_rect_extents = Vector2(900, 520)
	_particles.gravity = Vector2(6, -3)
	_particles.initial_velocity_min = 4.0
	_particles.initial_velocity_max = 14.0
	_particles.scale_amount_min = 0.3
	_particles.scale_amount_max = 0.8
	_particles.color = Color(1.0, 0.94, 0.72, 0.32)
	_particles.z_index = 50
	_particles.texture = _dot_texture()
	add_child(_particles)

func _dot_texture() -> Texture2D:
	var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	for y in 4:
		for x in 4:
			var d := Vector2(x - 1.5, y - 1.5).length()
			var a := clampf(1.0 - d / 2.0, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _process(delta: float) -> void:
	_t += delta
	day_time = fposmod(day_time + delta * day_speed, 1.0)
	# Kurva pencahayaan: fajar -> siang -> senja -> malam
	var sun := 0.5 + 0.5 * sin((day_time - 0.25) * TAU)
	var night := 1.0 - clampf(sun * 1.2, 0.0, 1.0)
	var tint := NIGHT_TINT.lerp(DAY_TINT, clampf(sun * 1.15, 0.0, 1.0))
	_modulate.color = tint
	# Kabut menebal saat malam
	if _fog_rect and _fog_rect.material is ShaderMaterial:
		(_fog_rect.material as ShaderMaterial).set_shader_parameter("night", night)
	# Sinar cahaya: kuat di siang, redup di malam
	if _rays_rect and _rays_rect.material is ShaderMaterial:
		(_rays_rect.material as ShaderMaterial).set_shader_parameter("strength", 0.04 + 0.16 * clampf(sun, 0.0, 1.0))
	# Vignette selalu ada; senja ungu menguat saat malam
	if _grade_rect and _grade_rect.material is ShaderMaterial:
		var gm := _grade_rect.material as ShaderMaterial
		gm.set_shader_parameter("dusk", night)
		gm.set_shader_parameter("vignette", 0.35 + 0.15 * night)
	# Partikel mengikuti kamera supaya selalu terlihat di sekitar pemain
	if _particles and camera:
		_particles.position = camera.global_position
		_particles.emitting = true
	# Lampu hangat: cari node lampu di dunia bila ada
	_update_warm_lights(sun)

## Lampu hangat (kuning) untuk lampu jalan/obor yang ditandai grup "warm_light".
func _update_warm_lights(sun: float) -> void:
	var strength := lerpf(0.55, 1.0, 1.0 - clampf(sun * 1.2, 0.0, 1.0))
	for n in get_tree().get_nodes_in_group("warm_light"):
		if n is PointLight2D:
			(n as PointLight2D).energy = strength

## Deteksi siang/malam untuk sistem lain.
func is_night() -> bool:
	return day_time > 0.72 or day_time < 0.16
